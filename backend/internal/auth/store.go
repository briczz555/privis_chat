package auth

import (
	"context"
	"time"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
)

type RefreshRecord struct {
	ID            string
	UserID        string
	TokenHash     string
	DeviceName    string
	UserAgent     string
	IP            string
	ExpiresAt     time.Time
	RevokedAt     *time.Time
	RotatedFrom   *string
	LastUsedAt    *time.Time
	RevokedReason string
	CreatedAt     time.Time
}

type CreateRefreshInput struct {
	UserID      string
	TokenHash   string
	DeviceName  string
	UserAgent   string
	IP          string
	ExpiresAt   time.Time
	RotatedFrom string
}

type RefreshStore struct {
	pool *pgxpool.Pool
}

func NewRefreshStore(pool *pgxpool.Pool) *RefreshStore {
	return &RefreshStore{pool: pool}
}

const refreshColumns = `
	id::text, user_id::text, token_hash, device_name, user_agent,
	COALESCE(host(ip), ''), expires_at, revoked_at, rotated_from::text,
	last_used_at, revoked_reason, created_at
`

func scanRefresh(row pgx.Row) (RefreshRecord, error) {
	var record RefreshRecord
	err := row.Scan(
		&record.ID,
		&record.UserID,
		&record.TokenHash,
		&record.DeviceName,
		&record.UserAgent,
		&record.IP,
		&record.ExpiresAt,
		&record.RevokedAt,
		&record.RotatedFrom,
		&record.LastUsedAt,
		&record.RevokedReason,
		&record.CreatedAt,
	)
	return record, err
}

func (s *RefreshStore) Create(ctx context.Context, input CreateRefreshInput) (string, error) {
	var id string
	err := s.pool.QueryRow(ctx, `
		INSERT INTO refresh_tokens
			(user_id, token_hash, device_name, user_agent, ip, expires_at, rotated_from)
		VALUES ($1, $2, $3, $4, NULLIF($5, '')::inet, $6, NULLIF($7, '')::uuid)
		RETURNING id::text
	`, input.UserID, input.TokenHash, input.DeviceName, input.UserAgent, input.IP, input.ExpiresAt, input.RotatedFrom).Scan(&id)
	return id, err
}

func (s *RefreshStore) GetByHash(ctx context.Context, hash string) (RefreshRecord, error) {
	return scanRefresh(s.pool.QueryRow(ctx, `
		SELECT `+refreshColumns+` FROM refresh_tokens WHERE token_hash = $1
	`, hash))
}

func (s *RefreshStore) Rotate(ctx context.Context, oldID string, next CreateRefreshInput) error {
	tx, err := s.pool.Begin(ctx)
	if err != nil {
		return err
	}
	defer func() { _ = tx.Rollback(ctx) }()

	tag, err := tx.Exec(ctx, `
		UPDATE refresh_tokens
		SET revoked_at = now(), last_used_at = now(), revoked_reason = 'rotated'
		WHERE id = $1 AND revoked_at IS NULL
	`, oldID)
	if err != nil {
		return err
	}
	if tag.RowsAffected() == 0 {
		return pgx.ErrNoRows
	}

	if _, err := tx.Exec(ctx, `
		INSERT INTO refresh_tokens
			(user_id, token_hash, device_name, user_agent, ip, expires_at, rotated_from)
		VALUES ($1, $2, $3, $4, NULLIF($5, '')::inet, $6, $7)
	`, next.UserID, next.TokenHash, next.DeviceName, next.UserAgent, next.IP, next.ExpiresAt, oldID); err != nil {
		return err
	}

	return tx.Commit(ctx)
}

func (s *RefreshStore) Revoke(ctx context.Context, id, userID, reason string) (bool, error) {
	tag, err := s.pool.Exec(ctx, `
		UPDATE refresh_tokens
		SET revoked_at = now(), revoked_reason = $3
		WHERE id = $1 AND user_id = $2 AND revoked_at IS NULL
	`, id, userID, reason)
	if err != nil {
		return false, err
	}
	return tag.RowsAffected() > 0, nil
}

func (s *RefreshStore) RevokeAll(ctx context.Context, userID, reason string) error {
	_, err := s.pool.Exec(ctx, `
		UPDATE refresh_tokens
		SET revoked_at = now(), revoked_reason = $2
		WHERE user_id = $1 AND revoked_at IS NULL
	`, userID, reason)
	return err
}

func (s *RefreshStore) ListActive(ctx context.Context, userID string) ([]RefreshRecord, error) {
	rows, err := s.pool.Query(ctx, `
		SELECT `+refreshColumns+`
		FROM refresh_tokens
		WHERE user_id = $1 AND revoked_at IS NULL AND expires_at > now()
		ORDER BY created_at DESC
	`, userID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	records := make([]RefreshRecord, 0)
	for rows.Next() {
		record, err := scanRefresh(rows)
		if err != nil {
			return nil, err
		}
		records = append(records, record)
	}

	return records, rows.Err()
}
