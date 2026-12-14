package agent

import (
	"context"
	"fmt"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
)

type Store struct {
	pool *pgxpool.Pool
}

func NewStore(pool *pgxpool.Pool) *Store {
	return &Store{pool: pool}
}

func (s *Store) Ensure(ctx context.Context, userID string) (Profile, error) {
	if _, err := s.pool.Exec(ctx, `
		INSERT INTO agent_profiles (user_id) VALUES ($1)
		ON CONFLICT (user_id) DO NOTHING
	`, userID); err != nil {
		return Profile{}, err
	}

	return s.get(ctx, userID)
}

func (s *Store) get(ctx context.Context, userID string) (Profile, error) {
	var profile Profile
	err := s.pool.QueryRow(ctx, `
		SELECT p.soul_md, p.memory_md, p.model, p.updated_at,
		       (SELECT count(*) FROM agent_profile_versions v WHERE v.user_id = p.user_id)
		FROM agent_profiles p
		WHERE p.user_id = $1
	`, userID).Scan(
		&profile.SoulMD,
		&profile.MemoryMD,
		&profile.Model,
		&profile.UpdatedAt,
		&profile.VersionCount,
	)
	return profile, err
}

func (s *Store) Save(ctx context.Context, userID, soul, memory, note string) (Profile, error) {
	tx, err := s.pool.Begin(ctx)
	if err != nil {
		return Profile{}, err
	}
	defer func() { _ = tx.Rollback(ctx) }()

	tag, err := tx.Exec(ctx, `
		UPDATE agent_profiles
		SET soul_md = $2, memory_md = $3, updated_at = now()
		WHERE user_id = $1
	`, userID, soul, memory)
	if err != nil {
		return Profile{}, err
	}
	if tag.RowsAffected() == 0 {
		return Profile{}, pgx.ErrNoRows
	}

	if _, err := tx.Exec(ctx, `
		INSERT INTO agent_profile_versions (user_id, soul_md, memory_md, note, created_by)
		VALUES ($1, $2, $3, $4, $1)
	`, userID, soul, memory, note); err != nil {
		return Profile{}, fmt.Errorf("simpan versi agent: %w", err)
	}

	if err := tx.Commit(ctx); err != nil {
		return Profile{}, err
	}

	return s.get(ctx, userID)
}

func (s *Store) Versions(ctx context.Context, userID string, limit int) ([]Version, error) {
	rows, err := s.pool.Query(ctx, `
		SELECT id::text, note, length(soul_md), length(memory_md), created_at
		FROM agent_profile_versions
		WHERE user_id = $1
		ORDER BY created_at DESC
		LIMIT $2
	`, userID, limit)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	versions := make([]Version, 0, limit)
	for rows.Next() {
		var version Version
		if err := rows.Scan(
			&version.ID,
			&version.Note,
			&version.SoulLength,
			&version.MemoryLength,
			&version.CreatedAt,
		); err != nil {
			return nil, err
		}
		versions = append(versions, version)
	}

	return versions, rows.Err()
}

func (s *Store) GetVersion(ctx context.Context, userID, versionID string) (VersionContent, error) {
	var version VersionContent
	err := s.pool.QueryRow(ctx, `
		SELECT id::text, soul_md, memory_md, note, created_at
		FROM agent_profile_versions
		WHERE id = $1 AND user_id = $2
	`, versionID, userID).Scan(
		&version.ID,
		&version.SoulMD,
		&version.MemoryMD,
		&version.Note,
		&version.CreatedAt,
	)
	return version, err
}
