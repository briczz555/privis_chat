package app

import (
	"context"
	"log/slog"

	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/briczz/privis_chat/backend/internal/audit"
	"github.com/briczz/privis_chat/backend/internal/auth"
	"github.com/briczz/privis_chat/backend/internal/config"
	"github.com/briczz/privis_chat/backend/internal/user"
)

// Deps merangkai seluruh dependency aplikasi di satu tempat.
type Deps struct {
	Config        *config.Config
	Logger        *slog.Logger
	Pool          *pgxpool.Pool
	Audit         *audit.Recorder
	Users         *user.Store
	UserService   *user.Service
	UserHandler   *user.Handler
	AuthService   *auth.Service
	AuthHandler   *auth.Handler
	Authenticator *auth.Authenticator
}

func New(pool *pgxpool.Pool, cfg *config.Config, logger *slog.Logger) *Deps {
	auditRecorder := audit.New(pool, logger)
	userStore := user.NewStore(pool)
	refreshStore := auth.NewRefreshStore(pool)
	tokenManager := auth.NewTokenManager(cfg.JWTSecret, cfg.AccessTokenTTL, cfg.RefreshTokenTTL)

	authService := auth.NewService(userStore, refreshStore, tokenManager, auditRecorder)
	authenticator := auth.NewAuthenticator(userStore, tokenManager)

	userService := user.NewService(userStore, auditRecorder, refreshStore)

	return &Deps{
		Config:        cfg,
		Logger:        logger,
		Pool:          pool,
		Audit:         auditRecorder,
		Users:         userStore,
		UserService:   userService,
		UserHandler:   user.NewHandler(userService, logger),
		AuthService:   authService,
		AuthHandler:   auth.NewHandler(authService, logger),
		Authenticator: authenticator,
	}
}

// Bootstrap membuat admin pertama bila tabel users masih kosong.
func (d *Deps) Bootstrap(ctx context.Context) error {
	if d.Config.BootstrapAdminEmail == "" {
		return nil
	}

	created, err := d.UserService.EnsureBootstrapAdmin(
		ctx,
		d.Config.BootstrapAdminEmail,
		d.Config.BootstrapAdminPassword,
	)
	if err != nil {
		return err
	}
	if !created {
		return nil
	}

	d.Logger.Info("bootstrap admin dibuat", "email", d.Config.BootstrapAdminEmail)
	return nil
}
