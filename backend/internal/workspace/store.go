package workspace

import (
	"context"
	"fmt"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
)

const workspaceColumns = `
	w.id::text, w.org_id::text, w.kind::text, w.name, w.slug, w.owner_id::text,
	w.instructions_md, wm.role::text,
	(SELECT count(*) FROM workspace_members m WHERE m.workspace_id = w.id),
	w.archived_at, w.created_at, w.updated_at
`

type Store struct {
	pool *pgxpool.Pool
}

func NewStore(pool *pgxpool.Pool) *Store {
	return &Store{pool: pool}
}

func scanWorkspace(row pgx.Row) (Workspace, error) {
	var (
		w    Workspace
		kind string
		role string
	)
	err := row.Scan(
		&w.ID,
		&w.OrgID,
		&kind,
		&w.Name,
		&w.Slug,
		&w.OwnerID,
		&w.Instructions,
		&role,
		&w.MemberCount,
		&w.ArchivedAt,
		&w.CreatedAt,
		&w.UpdatedAt,
	)
	w.Kind = Kind(kind)
	w.Role = Role(role)
	return w, err
}

func (s *Store) ListForUser(ctx context.Context, orgID, userID string) ([]Workspace, error) {
	rows, err := s.pool.Query(ctx, `
		SELECT `+workspaceColumns+`
		FROM workspaces w
		JOIN workspace_members wm ON wm.workspace_id = w.id AND wm.user_id = $2
		WHERE w.org_id = $1 AND w.archived_at IS NULL
		ORDER BY CASE w.kind WHEN 'personal' THEN 0 ELSE 1 END, lower(w.name)
	`, orgID, userID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	workspaces := make([]Workspace, 0)
	for rows.Next() {
		workspace, err := scanWorkspace(rows)
		if err != nil {
			return nil, err
		}
		workspaces = append(workspaces, workspace)
	}

	return workspaces, rows.Err()
}

func (s *Store) GetForUser(ctx context.Context, workspaceID, orgID, userID string) (Workspace, error) {
	return scanWorkspace(s.pool.QueryRow(ctx, `
		SELECT `+workspaceColumns+`
		FROM workspaces w
		JOIN workspace_members wm ON wm.workspace_id = w.id AND wm.user_id = $3
		WHERE w.id = $1 AND w.org_id = $2 AND w.archived_at IS NULL
	`, workspaceID, orgID, userID))
}

type CreateProjectInput struct {
	OrgID   string
	OwnerID string
	Name    string
	Slug    string
}

func (s *Store) CreateProject(ctx context.Context, input CreateProjectInput) (Workspace, error) {
	tx, err := s.pool.Begin(ctx)
	if err != nil {
		return Workspace{}, err
	}
	defer func() { _ = tx.Rollback(ctx) }()

	var (
		w    Workspace
		kind string
	)
	err = tx.QueryRow(ctx, `
		INSERT INTO workspaces (org_id, kind, name, slug, owner_id)
		VALUES ($1, 'project', $2, $3, $4)
		RETURNING id::text, org_id::text, kind::text, name, slug, owner_id::text,
		          instructions_md, archived_at, created_at, updated_at
	`, input.OrgID, input.Name, input.Slug, input.OwnerID).Scan(
		&w.ID,
		&w.OrgID,
		&kind,
		&w.Name,
		&w.Slug,
		&w.OwnerID,
		&w.Instructions,
		&w.ArchivedAt,
		&w.CreatedAt,
		&w.UpdatedAt,
	)
	if err != nil {
		return Workspace{}, err
	}
	w.Kind = Kind(kind)
	w.Role = RoleOwner
	w.MemberCount = 1

	if _, err := tx.Exec(ctx, `
		INSERT INTO workspace_members (workspace_id, user_id, role)
		VALUES ($1, $2, 'owner')
	`, w.ID, input.OwnerID); err != nil {
		return Workspace{}, fmt.Errorf("tambah owner workspace: %w", err)
	}

	if err := tx.Commit(ctx); err != nil {
		return Workspace{}, err
	}

	return w, nil
}

func (s *Store) Update(ctx context.Context, workspaceID string, name, instructions *string) error {
	tag, err := s.pool.Exec(ctx, `
		UPDATE workspaces
		SET name = COALESCE($2, name),
		    instructions_md = COALESCE($3, instructions_md),
		    updated_at = now()
		WHERE id = $1 AND archived_at IS NULL
	`, workspaceID, name, instructions)
	if err != nil {
		return err
	}
	if tag.RowsAffected() == 0 {
		return pgx.ErrNoRows
	}
	return nil
}

func (s *Store) Archive(ctx context.Context, workspaceID string) error {
	tag, err := s.pool.Exec(ctx, `
		UPDATE workspaces
		SET archived_at = now(), updated_at = now()
		WHERE id = $1 AND archived_at IS NULL
	`, workspaceID)
	if err != nil {
		return err
	}
	if tag.RowsAffected() == 0 {
		return pgx.ErrNoRows
	}
	return nil
}

func (s *Store) ListMembers(ctx context.Context, workspaceID string) ([]Member, error) {
	rows, err := s.pool.Query(ctx, `
		SELECT wm.user_id::text, u.name, u.email::text, wm.role::text, wm.created_at
		FROM workspace_members wm
		JOIN users u ON u.id = wm.user_id
		WHERE wm.workspace_id = $1
		ORDER BY CASE wm.role
		           WHEN 'owner' THEN 0
		           WHEN 'admin' THEN 1
		           WHEN 'editor' THEN 2
		           ELSE 3
		         END,
		         lower(u.name)
	`, workspaceID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	members := make([]Member, 0)
	for rows.Next() {
		member, err := scanMember(rows)
		if err != nil {
			return nil, err
		}
		members = append(members, member)
	}

	return members, rows.Err()
}

func (s *Store) GetMember(ctx context.Context, workspaceID, userID string) (Member, error) {
	return scanMember(s.pool.QueryRow(ctx, `
		SELECT wm.user_id::text, u.name, u.email::text, wm.role::text, wm.created_at
		FROM workspace_members wm
		JOIN users u ON u.id = wm.user_id
		WHERE wm.workspace_id = $1 AND wm.user_id = $2
	`, workspaceID, userID))
}

func scanMember(row pgx.Row) (Member, error) {
	var (
		member Member
		role   string
	)
	err := row.Scan(&member.UserID, &member.Name, &member.Email, &role, &member.JoinedAt)
	member.Role = Role(role)
	return member, err
}

func (s *Store) AddMember(ctx context.Context, workspaceID, userID string, role Role) error {
	_, err := s.pool.Exec(ctx, `
		INSERT INTO workspace_members (workspace_id, user_id, role)
		VALUES ($1, $2, $3::workspace_role)
	`, workspaceID, userID, string(role))
	return err
}

func (s *Store) UpdateMemberRole(ctx context.Context, workspaceID, userID string, role Role) (bool, error) {
	tag, err := s.pool.Exec(ctx, `
		UPDATE workspace_members SET role = $3::workspace_role
		WHERE workspace_id = $1 AND user_id = $2
	`, workspaceID, userID, string(role))
	if err != nil {
		return false, err
	}
	return tag.RowsAffected() > 0, nil
}

func (s *Store) RemoveMember(ctx context.Context, workspaceID, userID string) (bool, error) {
	tag, err := s.pool.Exec(ctx, `
		DELETE FROM workspace_members WHERE workspace_id = $1 AND user_id = $2
	`, workspaceID, userID)
	if err != nil {
		return false, err
	}
	return tag.RowsAffected() > 0, nil
}

func (s *Store) TransferOwner(ctx context.Context, workspaceID, currentOwnerID, newOwnerID string) error {
	tx, err := s.pool.Begin(ctx)
	if err != nil {
		return err
	}
	defer func() { _ = tx.Rollback(ctx) }()

	if _, err := tx.Exec(ctx, `
		UPDATE workspaces SET owner_id = $2, updated_at = now() WHERE id = $1
	`, workspaceID, newOwnerID); err != nil {
		return err
	}
	if _, err := tx.Exec(ctx, `
		UPDATE workspace_members SET role = 'owner' WHERE workspace_id = $1 AND user_id = $2
	`, workspaceID, newOwnerID); err != nil {
		return err
	}
	if _, err := tx.Exec(ctx, `
		UPDATE workspace_members SET role = 'admin' WHERE workspace_id = $1 AND user_id = $2
	`, workspaceID, currentOwnerID); err != nil {
		return err
	}

	return tx.Commit(ctx)
}
