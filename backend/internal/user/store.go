package user

import (
	"context"
	"errors"
	"fmt"
	"time"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgxpool"
)

const userColumns = `
	id, org_id, email::text, name, password_hash, role::text, status::text,
	must_change_password, failed_login_attempts, locked_until, last_login_at,
	created_at, updated_at
`

type Store struct {
	pool *pgxpool.Pool
}

func NewStore(pool *pgxpool.Pool) *Store {
	return &Store{pool: pool}
}

func scanUser(row pgx.Row) (User, error) {
	var (
		u      User
		role   string
		status string
	)
	err := row.Scan(
		&u.ID,
		&u.OrgID,
		&u.Email,
		&u.Name,
		&u.PasswordHash,
		&role,
		&status,
		&u.MustChangePassword,
		&u.FailedLoginCount,
		&u.LockedUntil,
		&u.LastLoginAt,
		&u.CreatedAt,
		&u.UpdatedAt,
	)
	u.Role = Role(role)
	u.Status = Status(status)
	return u, err
}

func (s *Store) GetByID(ctx context.Context, id string) (User, error) {
	return scanUser(s.pool.QueryRow(ctx, `SELECT `+userColumns+` FROM users WHERE id = $1`, id))
}

func (s *Store) GetByEmail(ctx context.Context, email string) (User, error) {
	return scanUser(s.pool.QueryRow(ctx, `
		SELECT `+userColumns+` FROM users WHERE email = $1 ORDER BY created_at LIMIT 1
	`, email))
}

func (s *Store) List(ctx context.Context, orgID string) ([]User, error) {
	rows, err := s.pool.Query(ctx, `
		SELECT `+userColumns+` FROM users
		WHERE org_id = $1
		ORDER BY lower(name), email
	`, orgID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	users := make([]User, 0)
	for rows.Next() {
		u, err := scanUser(rows)
		if err != nil {
			return nil, err
		}
		users = append(users, u)
	}

	return users, rows.Err()
}

func (s *Store) Count(ctx context.Context) (int, error) {
	var count int
	err := s.pool.QueryRow(ctx, `SELECT count(*) FROM users`).Scan(&count)
	return count, err
}

func (s *Store) DefaultOrgID(ctx context.Context) (string, error) {
	var id string
	err := s.pool.QueryRow(ctx, `
		SELECT id FROM organizations ORDER BY created_at LIMIT 1
	`).Scan(&id)
	return id, err
}

type CreateInput struct {
	OrgID              string
	Email              string
	Name               string
	PasswordHash       string
	Role               Role
	MustChangePassword bool
}

func (s *Store) Create(ctx context.Context, input CreateInput) (User, error) {
	tx, err := s.pool.Begin(ctx)
	if err != nil {
		return User{}, err
	}
	defer func() { _ = tx.Rollback(ctx) }()

	var (
		u      User
		role   string
		status string
	)
	err = tx.QueryRow(ctx, `
		INSERT INTO users (org_id, email, name, password_hash, role, must_change_password)
		VALUES ($1, $2, $3, $4, $5::user_role, $6)
		RETURNING `+userColumns,
		input.OrgID,
		input.Email,
		input.Name,
		input.PasswordHash,
		string(input.Role),
		input.MustChangePassword,
	).Scan(
		&u.ID,
		&u.OrgID,
		&u.Email,
		&u.Name,
		&u.PasswordHash,
		&role,
		&status,
		&u.MustChangePassword,
		&u.FailedLoginCount,
		&u.LockedUntil,
		&u.LastLoginAt,
		&u.CreatedAt,
		&u.UpdatedAt,
	)
	if err != nil {
		return User{}, err
	}
	u.Role = Role(role)
	u.Status = Status(status)

	if _, err := tx.Exec(ctx, `
		INSERT INTO agent_profiles (user_id) VALUES ($1)
	`, u.ID); err != nil {
		return User{}, fmt.Errorf("buat agent profile: %w", err)
	}

	var workspaceID string
	if err := tx.QueryRow(ctx, `
		INSERT INTO workspaces (org_id, kind, name, slug, owner_id)
		VALUES ($1, 'personal', 'Workspace Pribadi', $2, $3)
		RETURNING id
	`, input.OrgID, "personal-"+u.ID, u.ID).Scan(&workspaceID); err != nil {
		return User{}, fmt.Errorf("buat workspace pribadi: %w", err)
	}

	if _, err := tx.Exec(ctx, `
		INSERT INTO workspace_members (workspace_id, user_id, role)
		VALUES ($1, $2, 'owner')
	`, workspaceID, u.ID); err != nil {
		return User{}, fmt.Errorf("tambah owner workspace: %w", err)
	}

	if err := tx.Commit(ctx); err != nil {
		return User{}, err
	}

	return u, nil
}

type UpdateInput struct {
	Name   *string
	Role   *Role
	Status *Status
}

func (s *Store) Update(ctx context.Context, id string, input UpdateInput) (User, error) {
	current, err := s.GetByID(ctx, id)
	if err != nil {
		return User{}, err
	}

	if input.Name != nil {
		current.Name = *input.Name
	}
	if input.Role != nil {
		current.Role = *input.Role
	}
	if input.Status != nil {
		current.Status = *input.Status
	}

	return scanUser(s.pool.QueryRow(ctx, `
		UPDATE users
		SET name = $2, role = $3::user_role, status = $4::user_status, updated_at = now()
		WHERE id = $1
		RETURNING `+userColumns,
		id,
		current.Name,
		string(current.Role),
		string(current.Status),
	))
}

func (s *Store) RegisterFailedLogin(ctx context.Context, id string) (int, *time.Time, error) {
	var (
		attempts   int
		lockedTill *time.Time
	)
	err := s.pool.QueryRow(ctx, `
		UPDATE users
		SET failed_login_attempts = failed_login_attempts + 1,
		    locked_until = CASE
		        WHEN failed_login_attempts + 1 >= 5 THEN now() + interval '15 minutes'
		        ELSE locked_until
		    END,
		    updated_at = now()
		WHERE id = $1
		RETURNING failed_login_attempts, locked_until
	`, id).Scan(&attempts, &lockedTill)
	return attempts, lockedTill, err
}

func (s *Store) RegisterLoginSuccess(ctx context.Context, id string) error {
	_, err := s.pool.Exec(ctx, `
		UPDATE users
		SET failed_login_attempts = 0, locked_until = NULL, last_login_at = now(), updated_at = now()
		WHERE id = $1
	`, id)
	return err
}

func (s *Store) UpdatePassword(ctx context.Context, id, hash string, mustChange bool) error {
	tag, err := s.pool.Exec(ctx, `
		UPDATE users
		SET password_hash = $2, must_change_password = $3,
		    failed_login_attempts = 0, locked_until = NULL, updated_at = now()
		WHERE id = $1
	`, id, hash, mustChange)
	if err != nil {
		return err
	}
	if tag.RowsAffected() == 0 {
		return pgx.ErrNoRows
	}
	return nil
}

func IsUniqueViolation(err error) bool {
	var pgErr *pgconn.PgError
	return errors.As(err, &pgErr) && pgErr.Code == "23505"
}
