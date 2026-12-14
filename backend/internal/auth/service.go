package auth

import (
	"context"
	"errors"
	"strings"
	"time"

	"github.com/jackc/pgx/v5"

	"github.com/briczz/privis_chat/backend/internal/audit"
	"github.com/briczz/privis_chat/backend/internal/password"
	"github.com/briczz/privis_chat/backend/internal/user"
)

var (
	ErrInvalidCredentials     = errors.New("email atau password salah")
	ErrAccountLocked          = errors.New("akun terkunci sementara")
	ErrAccountDisabled        = errors.New("akun dinonaktifkan")
	ErrInvalidToken           = errors.New("token tidak valid")
	ErrInvalidCurrentPassword = errors.New("password saat ini salah")
	ErrSamePassword           = errors.New("password baru harus berbeda dari password lama")
	ErrDeviceNotFound         = errors.New("perangkat tidak ditemukan")
)

type RequestMeta struct {
	DeviceName string
	UserAgent  string
	IP         string
}

type Session struct {
	AccessToken  string    `json:"accessToken"`
	RefreshToken string    `json:"refreshToken"`
	ExpiresIn    int64     `json:"expiresIn"`
	User         user.User `json:"user"`
}

type Service struct {
	users     *user.Store
	refresh   *RefreshStore
	tokens    *TokenManager
	audit     *audit.Recorder
	dummyHash string
}

func NewService(users *user.Store, refresh *RefreshStore, tokens *TokenManager, auditRecorder *audit.Recorder) *Service {
	dummy, _ := password.Hash("dummy-timing-password")
	return &Service{
		users:     users,
		refresh:   refresh,
		tokens:    tokens,
		audit:     auditRecorder,
		dummyHash: dummy,
	}
}

func (s *Service) Login(ctx context.Context, email, plainPassword string, meta RequestMeta) (Session, error) {
	email = strings.ToLower(strings.TrimSpace(email))

	u, err := s.users.GetByEmail(ctx, email)
	if errors.Is(err, pgx.ErrNoRows) {
		_, _ = password.Verify(s.dummyHash, plainPassword)
		s.recordLoginFailure(ctx, "", email, "user_not_found", meta)
		return Session{}, ErrInvalidCredentials
	}
	if err != nil {
		return Session{}, err
	}

	now := time.Now()
	if u.LockedUntil != nil && u.LockedUntil.After(now) {
		s.recordLoginFailure(ctx, u.ID, email, "account_locked", meta)
		return Session{}, ErrAccountLocked
	}

	valid, verifyErr := password.Verify(u.PasswordHash, plainPassword)
	if verifyErr != nil || !valid {
		_, lockedUntil, recordErr := s.users.RegisterFailedLogin(ctx, u.ID)
		if recordErr != nil {
			return Session{}, recordErr
		}
		s.recordLoginFailure(ctx, u.ID, email, "invalid_password", meta)
		if lockedUntil != nil && lockedUntil.After(now) {
			return Session{}, ErrAccountLocked
		}
		return Session{}, ErrInvalidCredentials
	}

	if u.Status != user.StatusActive {
		s.recordLoginFailure(ctx, u.ID, email, "account_disabled", meta)
		return Session{}, ErrAccountDisabled
	}

	if err := s.users.RegisterLoginSuccess(ctx, u.ID); err != nil {
		return Session{}, err
	}

	session, err := s.newSession(ctx, u, meta)
	if err != nil {
		return Session{}, err
	}

	s.audit.Record(ctx, audit.Event{
		OrgID:      u.OrgID,
		ActorID:    u.ID,
		Action:     "auth.login",
		TargetType: "user",
		TargetID:   u.ID,
		Meta:       metaMap(meta),
	})

	return session, nil
}

func (s *Service) Refresh(ctx context.Context, rawToken string) (Session, error) {
	if rawToken == "" {
		return Session{}, ErrInvalidToken
	}

	record, err := s.refresh.GetByHash(ctx, HashRefreshToken(rawToken))
	if errors.Is(err, pgx.ErrNoRows) {
		return Session{}, ErrInvalidToken
	}
	if err != nil {
		return Session{}, err
	}

	if record.RevokedAt != nil {
		// Token yang sudah dipakai lalu muncul lagi menandakan token dicuri.
		_ = s.refresh.RevokeAll(ctx, record.UserID, "token_reuse")
		s.audit.Record(ctx, audit.Event{
			OrgID:      "",
			ActorID:    record.UserID,
			Action:     "auth.refresh_reuse",
			TargetType: "refresh_token",
			TargetID:   record.ID,
		})
		return Session{}, ErrInvalidToken
	}

	if time.Now().After(record.ExpiresAt) {
		return Session{}, ErrInvalidToken
	}

	u, err := s.users.GetByID(ctx, record.UserID)
	if errors.Is(err, pgx.ErrNoRows) {
		return Session{}, ErrInvalidToken
	}
	if err != nil {
		return Session{}, err
	}
	if u.Status != user.StatusActive {
		return Session{}, ErrAccountDisabled
	}

	newRaw, newHash, err := NewRefreshToken()
	if err != nil {
		return Session{}, err
	}

	err = s.refresh.Rotate(ctx, record.ID, CreateRefreshInput{
		UserID:      u.ID,
		TokenHash:   newHash,
		DeviceName:  record.DeviceName,
		UserAgent:   record.UserAgent,
		IP:          record.IP,
		ExpiresAt:   time.Now().Add(s.tokens.RefreshTTL()),
		RotatedFrom: record.ID,
	})
	if errors.Is(err, pgx.ErrNoRows) {
		_ = s.refresh.RevokeAll(ctx, u.ID, "token_reuse")
		return Session{}, ErrInvalidToken
	}
	if err != nil {
		return Session{}, err
	}

	accessToken, expiresIn, err := s.tokens.NewAccessToken(u)
	if err != nil {
		return Session{}, err
	}

	return Session{
		AccessToken:  accessToken,
		RefreshToken: newRaw,
		ExpiresIn:    expiresIn,
		User:         u,
	}, nil
}

func (s *Service) Logout(ctx context.Context, rawToken string) error {
	if rawToken == "" {
		return nil
	}

	record, err := s.refresh.GetByHash(ctx, HashRefreshToken(rawToken))
	if errors.Is(err, pgx.ErrNoRows) {
		return nil
	}
	if err != nil {
		return err
	}

	if _, err := s.refresh.Revoke(ctx, record.ID, record.UserID, "logout"); err != nil {
		return err
	}

	s.audit.Record(ctx, audit.Event{
		ActorID:    record.UserID,
		Action:     "auth.logout",
		TargetType: "refresh_token",
		TargetID:   record.ID,
	})

	return nil
}

func (s *Service) LogoutAll(ctx context.Context, actor user.User) error {
	if err := s.refresh.RevokeAll(ctx, actor.ID, "logout_all"); err != nil {
		return err
	}

	s.audit.Record(ctx, audit.Event{
		OrgID:      actor.OrgID,
		ActorID:    actor.ID,
		Action:     "auth.logout_all",
		TargetType: "user",
		TargetID:   actor.ID,
	})

	return nil
}

func (s *Service) ChangePassword(ctx context.Context, userID, currentPassword, newPassword string, meta RequestMeta) (Session, error) {
	u, err := s.users.GetByID(ctx, userID)
	if errors.Is(err, pgx.ErrNoRows) {
		return Session{}, ErrInvalidToken
	}
	if err != nil {
		return Session{}, err
	}

	valid, err := password.Verify(u.PasswordHash, currentPassword)
	if err != nil || !valid {
		return Session{}, ErrInvalidCurrentPassword
	}

	if err := password.ValidatePolicy(newPassword); err != nil {
		return Session{}, err
	}

	same, _ := password.Verify(u.PasswordHash, newPassword)
	if same {
		return Session{}, ErrSamePassword
	}

	hash, err := password.Hash(newPassword)
	if err != nil {
		return Session{}, err
	}

	if err := s.users.UpdatePassword(ctx, u.ID, hash, false); err != nil {
		return Session{}, err
	}
	if err := s.refresh.RevokeAll(ctx, u.ID, "password_changed"); err != nil {
		return Session{}, err
	}

	u.MustChangePassword = false
	session, err := s.newSession(ctx, u, meta)
	if err != nil {
		return Session{}, err
	}

	s.audit.Record(ctx, audit.Event{
		OrgID:      u.OrgID,
		ActorID:    u.ID,
		Action:     "auth.password_changed",
		TargetType: "user",
		TargetID:   u.ID,
		Meta:       metaMap(meta),
	})

	return session, nil
}

func (s *Service) Devices(ctx context.Context, userID string) ([]RefreshRecord, error) {
	return s.refresh.ListActive(ctx, userID)
}

func (s *Service) RevokeDevice(ctx context.Context, actor user.User, deviceID string) error {
	revoked, err := s.refresh.Revoke(ctx, deviceID, actor.ID, "device_revoked")
	if err != nil {
		return err
	}
	if !revoked {
		return ErrDeviceNotFound
	}

	s.audit.Record(ctx, audit.Event{
		OrgID:      actor.OrgID,
		ActorID:    actor.ID,
		Action:     "auth.device_revoked",
		TargetType: "refresh_token",
		TargetID:   deviceID,
	})

	return nil
}

func (s *Service) Me(ctx context.Context, userID string) (user.User, error) {
	return s.users.GetByID(ctx, userID)
}

func (s *Service) newSession(ctx context.Context, u user.User, meta RequestMeta) (Session, error) {
	accessToken, expiresIn, err := s.tokens.NewAccessToken(u)
	if err != nil {
		return Session{}, err
	}

	rawRefresh, hash, err := NewRefreshToken()
	if err != nil {
		return Session{}, err
	}

	if _, err := s.refresh.Create(ctx, CreateRefreshInput{
		UserID:     u.ID,
		TokenHash:  hash,
		DeviceName: meta.DeviceName,
		UserAgent:  meta.UserAgent,
		IP:         meta.IP,
		ExpiresAt:  time.Now().Add(s.tokens.RefreshTTL()),
	}); err != nil {
		return Session{}, err
	}

	return Session{
		AccessToken:  accessToken,
		RefreshToken: rawRefresh,
		ExpiresIn:    expiresIn,
		User:         u,
	}, nil
}

func (s *Service) recordLoginFailure(ctx context.Context, userID, email, reason string, meta RequestMeta) {
	entry := metaMap(meta)
	entry["reason"] = reason
	s.audit.Record(ctx, audit.Event{
		ActorID:    userID,
		Action:     "auth.login_failed",
		TargetType: "email",
		TargetID:   email,
		Meta:       entry,
	})
}

func metaMap(meta RequestMeta) map[string]any {
	result := map[string]any{}
	if meta.DeviceName != "" {
		result["device"] = meta.DeviceName
	}
	if meta.IP != "" {
		result["ip"] = meta.IP
	}
	return result
}
