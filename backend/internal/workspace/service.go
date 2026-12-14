package workspace

import (
	"context"
	"crypto/rand"
	"encoding/hex"
	"errors"
	"fmt"
	"strings"
	"unicode/utf8"

	"github.com/jackc/pgx/v5"

	"github.com/briczz/privis_chat/backend/internal/audit"
	"github.com/briczz/privis_chat/backend/internal/user"
)

const (
	maxNameLength         = 120
	maxInstructionsLength = 64 * 1024
)

var (
	ErrNotFound        = errors.New("workspace tidak ditemukan")
	ErrForbidden       = errors.New("tidak punya izin untuk aksi ini")
	ErrMemberExists    = errors.New("user sudah menjadi anggota workspace")
	ErrMemberNotFound  = errors.New("anggota tidak ditemukan")
	ErrUserNotFound    = errors.New("user tidak ditemukan atau tidak aktif")
	ErrOwnerProtected  = errors.New("owner workspace tidak bisa diubah lewat aksi ini")
	ErrSelfTransfer    = errors.New("tidak bisa memindahkan ownership ke diri sendiri")
	ErrPersonalArchive = errors.New("workspace pribadi tidak bisa diarsipkan")
)

type ValidationError struct {
	Message string
}

func (e ValidationError) Error() string {
	return e.Message
}

type Service struct {
	store *Store
	users *user.Store
	audit *audit.Recorder
}

func NewService(store *Store, users *user.Store, auditRecorder *audit.Recorder) *Service {
	return &Service{store: store, users: users, audit: auditRecorder}
}

type CreateInput struct {
	Name string
}

type UpdateInput struct {
	Name         *string
	Instructions *string
}

func (s *Service) List(ctx context.Context, actor user.User) ([]Workspace, error) {
	return s.store.ListForUser(ctx, actor.OrgID, actor.ID)
}

func (s *Service) Create(ctx context.Context, actor user.User, input CreateInput) (Workspace, error) {
	name, err := normalizeName(input.Name)
	if err != nil {
		return Workspace{}, err
	}

	var lastErr error
	for attempt := 0; attempt < 3; attempt++ {
		created, err := s.store.CreateProject(ctx, CreateProjectInput{
			OrgID:   actor.OrgID,
			OwnerID: actor.ID,
			Name:    name,
			Slug:    makeSlug(name),
		})
		if err == nil {
			s.audit.Record(ctx, audit.Event{
				OrgID:      actor.OrgID,
				ActorID:    actor.ID,
				Action:     "workspace.created",
				TargetType: "workspace",
				TargetID:   created.ID,
				Meta:       map[string]any{"name": created.Name, "slug": created.Slug},
			})
			return created, nil
		}
		if !user.IsUniqueViolation(err) {
			return Workspace{}, err
		}
		lastErr = err
	}

	return Workspace{}, fmt.Errorf("buat slug unik: %w", lastErr)
}

func (s *Service) Get(ctx context.Context, actor user.User, workspaceID string) (Workspace, error) {
	return s.load(ctx, actor, workspaceID)
}

func (s *Service) Update(ctx context.Context, actor user.User, workspaceID string, input UpdateInput) (Workspace, error) {
	ws, err := s.load(ctx, actor, workspaceID)
	if err != nil {
		return Workspace{}, err
	}
	if !ws.Role.CanManageMembers() {
		return Workspace{}, ErrForbidden
	}

	if input.Name == nil && input.Instructions == nil {
		return Workspace{}, ValidationError{Message: "Tidak ada perubahan yang dikirim."}
	}

	if input.Name != nil {
		name, err := normalizeName(*input.Name)
		if err != nil {
			return Workspace{}, err
		}
		input.Name = &name
	}
	if input.Instructions != nil && len(*input.Instructions) > maxInstructionsLength {
		return Workspace{}, ValidationError{Message: "Instruksi workspace maksimal 64 KB."}
	}

	if err := s.store.Update(ctx, ws.ID, input.Name, input.Instructions); err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return Workspace{}, ErrNotFound
		}
		return Workspace{}, err
	}

	meta := map[string]any{"name": ws.Name}
	if input.Name != nil {
		meta["newName"] = *input.Name
	}
	if input.Instructions != nil {
		meta["instructionsUpdated"] = true
	}
	s.audit.Record(ctx, audit.Event{
		OrgID:      actor.OrgID,
		ActorID:    actor.ID,
		Action:     "workspace.updated",
		TargetType: "workspace",
		TargetID:   ws.ID,
		Meta:       meta,
	})

	return s.load(ctx, actor, workspaceID)
}

func (s *Service) Archive(ctx context.Context, actor user.User, workspaceID string) error {
	ws, err := s.load(ctx, actor, workspaceID)
	if err != nil {
		return err
	}
	if ws.Role != RoleOwner {
		return ErrForbidden
	}
	if ws.Kind == KindPersonal {
		return ErrPersonalArchive
	}

	if err := s.store.Archive(ctx, ws.ID); err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return ErrNotFound
		}
		return err
	}

	s.audit.Record(ctx, audit.Event{
		OrgID:      actor.OrgID,
		ActorID:    actor.ID,
		Action:     "workspace.archived",
		TargetType: "workspace",
		TargetID:   ws.ID,
		Meta:       map[string]any{"name": ws.Name},
	})

	return nil
}

func (s *Service) Members(ctx context.Context, actor user.User, workspaceID string) ([]Member, error) {
	if _, err := s.load(ctx, actor, workspaceID); err != nil {
		return nil, err
	}
	return s.store.ListMembers(ctx, workspaceID)
}

type AddMemberInput struct {
	Email string
	Role  Role
}

func (s *Service) AddMember(ctx context.Context, actor user.User, workspaceID string, input AddMemberInput) (Member, error) {
	ws, err := s.load(ctx, actor, workspaceID)
	if err != nil {
		return Member{}, err
	}
	if !ws.Role.CanManageMembers() {
		return Member{}, ErrForbidden
	}

	role := input.Role
	if role == "" {
		role = RoleEditor
	}
	if role == RoleOwner || !role.Valid() {
		return Member{}, ValidationError{Message: "Role anggota harus admin, editor, atau viewer."}
	}
	if ws.Role == RoleAdmin && role == RoleAdmin {
		return Member{}, ErrForbidden
	}

	email := strings.ToLower(strings.TrimSpace(input.Email))
	target, err := s.users.GetByEmail(ctx, email)
	if errors.Is(err, pgx.ErrNoRows) {
		return Member{}, ErrUserNotFound
	}
	if err != nil {
		return Member{}, err
	}
	if target.Status != user.StatusActive || target.OrgID != ws.OrgID {
		return Member{}, ErrUserNotFound
	}

	if err := s.store.AddMember(ctx, ws.ID, target.ID, role); err != nil {
		if user.IsUniqueViolation(err) {
			return Member{}, ErrMemberExists
		}
		return Member{}, err
	}

	s.audit.Record(ctx, audit.Event{
		OrgID:      actor.OrgID,
		ActorID:    actor.ID,
		Action:     "workspace.member_added",
		TargetType: "workspace",
		TargetID:   ws.ID,
		Meta:       map[string]any{"email": target.Email, "role": role},
	})

	return s.store.GetMember(ctx, ws.ID, target.ID)
}

func (s *Service) UpdateMemberRole(ctx context.Context, actor user.User, workspaceID, targetUserID string, role Role) (Member, error) {
	ws, err := s.load(ctx, actor, workspaceID)
	if err != nil {
		return Member{}, err
	}
	if !ws.Role.CanManageMembers() {
		return Member{}, ErrForbidden
	}
	if role == RoleOwner || !role.Valid() {
		return Member{}, ValidationError{Message: "Role anggota harus admin, editor, atau viewer."}
	}

	target, err := s.store.GetMember(ctx, ws.ID, targetUserID)
	if errors.Is(err, pgx.ErrNoRows) {
		return Member{}, ErrMemberNotFound
	}
	if err != nil {
		return Member{}, err
	}
	if target.Role == RoleOwner {
		return Member{}, ErrOwnerProtected
	}
	if ws.Role == RoleAdmin && (target.Role == RoleAdmin || role == RoleAdmin) {
		return Member{}, ErrForbidden
	}

	updated, err := s.store.UpdateMemberRole(ctx, ws.ID, targetUserID, role)
	if err != nil {
		return Member{}, err
	}
	if !updated {
		return Member{}, ErrMemberNotFound
	}

	s.audit.Record(ctx, audit.Event{
		OrgID:      actor.OrgID,
		ActorID:    actor.ID,
		Action:     "workspace.member_role_updated",
		TargetType: "workspace",
		TargetID:   ws.ID,
		Meta:       map[string]any{"email": target.Email, "role": role},
	})

	return s.store.GetMember(ctx, ws.ID, targetUserID)
}

func (s *Service) RemoveMember(ctx context.Context, actor user.User, workspaceID, targetUserID string) error {
	ws, err := s.load(ctx, actor, workspaceID)
	if err != nil {
		return err
	}
	if !ws.Role.CanManageMembers() {
		return ErrForbidden
	}

	target, err := s.store.GetMember(ctx, ws.ID, targetUserID)
	if errors.Is(err, pgx.ErrNoRows) {
		return ErrMemberNotFound
	}
	if err != nil {
		return err
	}
	if target.Role == RoleOwner {
		return ErrOwnerProtected
	}
	if ws.Role == RoleAdmin && target.Role == RoleAdmin {
		return ErrForbidden
	}

	removed, err := s.store.RemoveMember(ctx, ws.ID, targetUserID)
	if err != nil {
		return err
	}
	if !removed {
		return ErrMemberNotFound
	}

	s.audit.Record(ctx, audit.Event{
		OrgID:      actor.OrgID,
		ActorID:    actor.ID,
		Action:     "workspace.member_removed",
		TargetType: "workspace",
		TargetID:   ws.ID,
		Meta:       map[string]any{"email": target.Email},
	})

	return nil
}

func (s *Service) TransferOwner(ctx context.Context, actor user.User, workspaceID, newOwnerID string) error {
	ws, err := s.load(ctx, actor, workspaceID)
	if err != nil {
		return err
	}
	if ws.Role != RoleOwner {
		return ErrForbidden
	}
	if ws.Kind == KindPersonal {
		return ValidationError{Message: "Workspace pribadi tidak bisa dipindahkan."}
	}
	if newOwnerID == "" {
		return ValidationError{Message: "User tujuan wajib diisi."}
	}
	if newOwnerID == ws.OwnerID {
		return ErrSelfTransfer
	}

	target, err := s.store.GetMember(ctx, ws.ID, newOwnerID)
	if errors.Is(err, pgx.ErrNoRows) {
		return ErrMemberNotFound
	}
	if err != nil {
		return err
	}

	if err := s.store.TransferOwner(ctx, ws.ID, ws.OwnerID, newOwnerID); err != nil {
		return err
	}

	s.audit.Record(ctx, audit.Event{
		OrgID:      actor.OrgID,
		ActorID:    actor.ID,
		Action:     "workspace.owner_transferred",
		TargetType: "workspace",
		TargetID:   ws.ID,
		Meta:       map[string]any{"newOwnerEmail": target.Email},
	})

	return nil
}

func (s *Service) load(ctx context.Context, actor user.User, workspaceID string) (Workspace, error) {
	ws, err := s.store.GetForUser(ctx, workspaceID, actor.OrgID, actor.ID)
	if errors.Is(err, pgx.ErrNoRows) {
		return Workspace{}, ErrNotFound
	}
	return ws, err
}

func normalizeName(raw string) (string, error) {
	name := strings.TrimSpace(raw)
	length := utf8.RuneCountInString(name)
	if length < 1 || length > maxNameLength {
		return "", ValidationError{Message: "Nama workspace harus 1–120 karakter."}
	}
	return name, nil
}

func makeSlug(name string) string {
	var builder strings.Builder
	previousDash := false

	for _, r := range strings.ToLower(name) {
		switch {
		case r >= 'a' && r <= 'z', r >= '0' && r <= '9':
			builder.WriteRune(r)
			previousDash = false
		case !previousDash && builder.Len() > 0:
			builder.WriteByte('-')
			previousDash = true
		}
	}

	base := strings.Trim(builder.String(), "-")
	if base == "" {
		base = "workspace"
	}
	if len(base) > 60 {
		base = base[:60]
	}

	suffix := make([]byte, 3)
	if _, err := rand.Read(suffix); err != nil {
		return fmt.Sprintf("%s-%d", base, len(name))
	}

	return fmt.Sprintf("%s-%s", base, hex.EncodeToString(suffix))
}
