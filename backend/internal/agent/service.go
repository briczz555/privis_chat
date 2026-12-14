package agent

import (
	"context"
	"errors"

	"github.com/jackc/pgx/v5"

	"github.com/briczz/privis_chat/backend/internal/audit"
	"github.com/briczz/privis_chat/backend/internal/user"
)

const (
	maxSoulLength   = 32 * 1024
	maxMemoryLength = 64 * 1024
)

var ErrNotFound = errors.New("profil agent tidak ditemukan")

type ValidationError struct {
	Message string
}

func (e ValidationError) Error() string {
	return e.Message
}

type Service struct {
	store *Store
	audit *audit.Recorder
}

func NewService(store *Store, auditRecorder *audit.Recorder) *Service {
	return &Service{store: store, audit: auditRecorder}
}

func (s *Service) Get(ctx context.Context, userID string) (Profile, error) {
	return s.store.Ensure(ctx, userID)
}

func (s *Service) UpdateSoul(ctx context.Context, actor user.User, content string) (Profile, error) {
	if len(content) > maxSoulLength {
		return Profile{}, ValidationError{Message: "Soul maksimal 32 KB."}
	}

	current, err := s.store.Ensure(ctx, actor.ID)
	if err != nil {
		return Profile{}, err
	}

	updated, err := s.store.Save(ctx, actor.ID, content, current.MemoryMD, "soul")
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return Profile{}, ErrNotFound
		}
		return Profile{}, err
	}

	s.audit.Record(ctx, audit.Event{
		OrgID:      actor.OrgID,
		ActorID:    actor.ID,
		Action:     "agent.soul_updated",
		TargetType: "agent_profile",
		TargetID:   actor.ID,
	})

	return updated, nil
}

func (s *Service) UpdateMemory(ctx context.Context, actor user.User, content string) (Profile, error) {
	if len(content) > maxMemoryLength {
		return Profile{}, ValidationError{Message: "Memory maksimal 64 KB."}
	}

	current, err := s.store.Ensure(ctx, actor.ID)
	if err != nil {
		return Profile{}, err
	}

	updated, err := s.store.Save(ctx, actor.ID, current.SoulMD, content, "memory")
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return Profile{}, ErrNotFound
		}
		return Profile{}, err
	}

	s.audit.Record(ctx, audit.Event{
		OrgID:      actor.OrgID,
		ActorID:    actor.ID,
		Action:     "agent.memory_updated",
		TargetType: "agent_profile",
		TargetID:   actor.ID,
	})

	return updated, nil
}

func (s *Service) Versions(ctx context.Context, userID string, limit int) ([]Version, error) {
	if limit <= 0 || limit > 100 {
		limit = 20
	}
	return s.store.Versions(ctx, userID, limit)
}

func (s *Service) Restore(ctx context.Context, actor user.User, versionID string) (Profile, error) {
	version, err := s.store.GetVersion(ctx, actor.ID, versionID)
	if errors.Is(err, pgx.ErrNoRows) {
		return Profile{}, ErrNotFound
	}
	if err != nil {
		return Profile{}, err
	}

	restored, err := s.store.Save(ctx, actor.ID, version.SoulMD, version.MemoryMD, "restore")
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return Profile{}, ErrNotFound
		}
		return Profile{}, err
	}

	s.audit.Record(ctx, audit.Event{
		OrgID:      actor.OrgID,
		ActorID:    actor.ID,
		Action:     "agent.version_restored",
		TargetType: "agent_version",
		TargetID:   version.ID,
	})

	return restored, nil
}
