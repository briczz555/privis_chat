package user

import (
	"context"
	"errors"
	"fmt"
	"net/mail"
	"strings"
	"unicode/utf8"

	"github.com/briczz/privis_chat/backend/internal/audit"
	"github.com/briczz/privis_chat/backend/internal/password"
	"github.com/jackc/pgx/v5"
)

var (
	ErrNotFound    = errors.New("data tidak ditemukan")
	ErrEmailExists = errors.New("email sudah terdaftar")
	ErrForbidden   = errors.New("operasi tidak diizinkan")
)

type ValidationError struct {
	Message string
}

func (e ValidationError) Error() string {
	return e.Message
}

type TokenRevoker interface {
	RevokeAll(ctx context.Context, userID, reason string) error
}

type Service struct {
	store   *Store
	audit   *audit.Recorder
	revoker TokenRevoker
}

func NewService(store *Store, auditRecorder *audit.Recorder, revoker TokenRevoker) *Service {
	return &Service{store: store, audit: auditRecorder, revoker: revoker}
}

type CreateUserInput struct {
	Email    string
	Name     string
	Password string
	Role     Role
}

type UpdateUserInput struct {
	Name   *string
	Role   *Role
	Status *Status
}

func (s *Service) List(ctx context.Context, orgID string) ([]User, error) {
	return s.store.List(ctx, orgID)
}

func (s *Service) Create(ctx context.Context, actor *User, input CreateUserInput) (User, error) {
	email, err := normalizeEmail(input.Email)
	if err != nil {
		return User{}, err
	}
	name, err := normalizeName(input.Name)
	if err != nil {
		return User{}, err
	}
	if err := password.ValidatePolicy(input.Password); err != nil {
		return User{}, ValidationError{Message: err.Error()}
	}

	role := input.Role
	if role == "" {
		role = RoleMember
	}
	if !role.Valid() {
		return User{}, ValidationError{Message: "Role harus admin atau member."}
	}

	orgID, err := s.orgID(ctx, actor)
	if err != nil {
		return User{}, err
	}

	hash, err := password.Hash(input.Password)
	if err != nil {
		return User{}, err
	}

	created, err := s.store.Create(ctx, CreateInput{
		OrgID:              orgID,
		Email:              email,
		Name:               name,
		PasswordHash:       hash,
		Role:               role,
		MustChangePassword: true,
	})
	if err != nil {
		if IsUniqueViolation(err) {
			return User{}, ErrEmailExists
		}
		return User{}, err
	}

	actorID := ""
	if actor != nil {
		actorID = actor.ID
	}
	s.audit.Record(ctx, audit.Event{
		OrgID:      orgID,
		ActorID:    actorID,
		Action:     "admin.user_created",
		TargetType: "user",
		TargetID:   created.ID,
		Meta: map[string]any{
			"email": created.Email,
			"role":  created.Role,
		},
	})

	return created, nil
}

func (s *Service) Update(ctx context.Context, actor User, targetID string, input UpdateUserInput) (User, error) {
	target, err := s.store.GetByID(ctx, targetID)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return User{}, ErrNotFound
		}
		return User{}, err
	}

	if target.ID == actor.ID {
		if input.Role != nil && *input.Role != RoleAdmin {
			return User{}, ErrForbidden
		}
		if input.Status != nil && *input.Status != StatusActive {
			return User{}, ErrForbidden
		}
	}

	if input.Name == nil && input.Role == nil && input.Status == nil {
		return User{}, ValidationError{Message: "Tidak ada perubahan yang dikirim."}
	}

	if input.Name != nil {
		name, err := normalizeName(*input.Name)
		if err != nil {
			return User{}, err
		}
		input.Name = &name
	}
	if input.Role != nil && !input.Role.Valid() {
		return User{}, ValidationError{Message: "Role harus admin atau member."}
	}
	if input.Status != nil && !input.Status.Valid() {
		return User{}, ValidationError{Message: "Status harus active atau disabled."}
	}

	updated, err := s.store.Update(ctx, targetID, UpdateInput{
		Name:   input.Name,
		Role:   input.Role,
		Status: input.Status,
	})
	if err != nil {
		return User{}, err
	}

	if updated.Status == StatusDisabled {
		if err := s.revoker.RevokeAll(ctx, updated.ID, "account_disabled"); err != nil {
			return User{}, err
		}
	}

	meta := map[string]any{"email": updated.Email}
	if input.Name != nil {
		meta["name"] = updated.Name
	}
	if input.Role != nil {
		meta["role"] = updated.Role
	}
	if input.Status != nil {
		meta["status"] = updated.Status
	}

	s.audit.Record(ctx, audit.Event{
		OrgID:      updated.OrgID,
		ActorID:    actor.ID,
		Action:     "admin.user_updated",
		TargetType: "user",
		TargetID:   updated.ID,
		Meta:       meta,
	})

	return updated, nil
}

func (s *Service) ResetPassword(ctx context.Context, actor User, targetID, newPassword string) error {
	target, err := s.store.GetByID(ctx, targetID)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return ErrNotFound
		}
		return err
	}

	if err := password.ValidatePolicy(newPassword); err != nil {
		return ValidationError{Message: err.Error()}
	}

	hash, err := password.Hash(newPassword)
	if err != nil {
		return err
	}

	if err := s.store.UpdatePassword(ctx, target.ID, hash, true); err != nil {
		return err
	}
	if err := s.revoker.RevokeAll(ctx, target.ID, "password_reset"); err != nil {
		return err
	}

	s.audit.Record(ctx, audit.Event{
		OrgID:      target.OrgID,
		ActorID:    actor.ID,
		Action:     "admin.user_password_reset",
		TargetType: "user",
		TargetID:   target.ID,
		Meta:       map[string]any{"email": target.Email},
	})

	return nil
}

// EnsureBootstrapAdmin membuat admin pertama hanya jika belum ada user sama sekali.
// Nilai pertama menandakan apakah admin baru benar-benar dibuat.
func (s *Service) EnsureBootstrapAdmin(ctx context.Context, email, plainPassword string) (bool, error) {
	count, err := s.store.Count(ctx)
	if err != nil {
		return false, err
	}
	if count > 0 {
		return false, nil
	}

	normalizedEmail, err := normalizeEmail(email)
	if err != nil {
		return false, err
	}
	if err := password.ValidatePolicy(plainPassword); err != nil {
		return false, fmt.Errorf("password bootstrap: %w", err)
	}

	orgID, err := s.store.DefaultOrgID(ctx)
	if err != nil {
		return false, err
	}

	hash, err := password.Hash(plainPassword)
	if err != nil {
		return false, err
	}

	created, err := s.store.Create(ctx, CreateInput{
		OrgID:              orgID,
		Email:              normalizedEmail,
		Name:               "Administrator",
		PasswordHash:       hash,
		Role:               RoleAdmin,
		MustChangePassword: true,
	})
	if err != nil {
		return false, err
	}

	s.audit.Record(ctx, audit.Event{
		OrgID:      orgID,
		Action:     "auth.bootstrap_admin",
		TargetType: "user",
		TargetID:   created.ID,
		Meta:       map[string]any{"email": created.Email},
	})

	return true, nil
}

func (s *Service) orgID(ctx context.Context, actor *User) (string, error) {
	if actor != nil {
		return actor.OrgID, nil
	}
	return s.store.DefaultOrgID(ctx)
}

func normalizeEmail(raw string) (string, error) {
	email := strings.ToLower(strings.TrimSpace(raw))
	if len(email) < 3 || len(email) > 254 {
		return "", ValidationError{Message: "Email tidak valid."}
	}

	address, err := mail.ParseAddress(email)
	if err != nil || address.Address != email {
		return "", ValidationError{Message: "Email tidak valid."}
	}

	return email, nil
}

func normalizeName(raw string) (string, error) {
	name := strings.TrimSpace(raw)
	length := utf8.RuneCountInString(name)
	if length < 1 || length > 120 {
		return "", ValidationError{Message: "Nama harus 1–120 karakter."}
	}
	return name, nil
}
