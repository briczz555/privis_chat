package httpapi

import (
	"context"
	"encoding/json"
	"log/slog"
	"net/http"
	"strconv"
	"time"

	"github.com/go-chi/chi/v5"
	"github.com/go-chi/chi/v5/middleware"

	"github.com/briczz/privis_chat/backend/internal/app"
	"github.com/briczz/privis_chat/backend/internal/httpx"
	"github.com/briczz/privis_chat/backend/internal/user"
)

// Version diisi saat build: -ldflags "-X github.com/briczz/privis_chat/backend/internal/httpapi.Version=0.1.0"
var Version = "dev"

// NewRouter merangkai seluruh route HTTP.
func NewRouter(deps *app.Deps) http.Handler {
	r := chi.NewRouter()

	r.Use(middleware.RequestID)
	r.Use(middleware.RealIP)
	r.Use(middleware.Recoverer)
	r.Use(requestLogger(deps.Logger))

	r.Get("/healthz", health(deps.Pool))

	r.Route("/api/v1", func(r chi.Router) {
		r.Get("/health", health(deps.Pool))

		r.Route("/auth", func(r chi.Router) {
			r.Post("/login", deps.AuthHandler.Login)
			r.Post("/refresh", deps.AuthHandler.Refresh)
			r.Post("/logout", deps.AuthHandler.Logout)

			r.Group(func(r chi.Router) {
				r.Use(deps.Authenticator.Authenticate)
				r.Get("/me", deps.AuthHandler.Me)
				r.Post("/change-password", deps.AuthHandler.ChangePassword)
				r.Post("/logout-all", deps.AuthHandler.LogoutAll)
				r.Get("/devices", deps.AuthHandler.Devices)
				r.Delete("/devices/{id}", deps.AuthHandler.RevokeDevice)
			})
		})

		r.Group(func(r chi.Router) {
			r.Use(deps.Authenticator.Authenticate)

			r.Group(func(r chi.Router) {
				r.Use(deps.Authenticator.RequirePasswordChanged)

				r.Route("/admin", func(r chi.Router) {
					r.Use(deps.Authenticator.RequireAdmin)
					r.Get("/users", deps.UserHandler.List)
					r.Post("/users", deps.UserHandler.Create)
					r.Patch("/users/{id}", deps.UserHandler.Update)
					r.Post("/users/{id}/reset-password", deps.UserHandler.ResetPassword)
					r.Get("/audit-logs", auditLogs(deps))
				})

				r.Get("/workspaces", deps.Workspace.List)
				r.Post("/workspaces", deps.Workspace.Create)
				r.Get("/workspaces/{id}", deps.Workspace.Get)
				r.Patch("/workspaces/{id}", deps.Workspace.Update)
				r.Delete("/workspaces/{id}", deps.Workspace.Archive)
				r.Get("/workspaces/{id}/members", deps.Workspace.Members)
				r.Post("/workspaces/{id}/members", deps.Workspace.AddMember)
				r.Patch("/workspaces/{id}/members/{userId}", deps.Workspace.UpdateMemberRole)
				r.Delete("/workspaces/{id}/members/{userId}", deps.Workspace.RemoveMember)
				r.Post("/workspaces/{id}/transfer-owner", deps.Workspace.TransferOwner)

				r.Get("/agent/me", deps.Agent.Get)
				r.Put("/agent/me/soul", deps.Agent.UpdateSoul)
				r.Put("/agent/me/memory", deps.Agent.UpdateMemory)
				r.Get("/agent/me/versions", deps.Agent.Versions)
				r.Post("/agent/me/versions/{id}/restore", deps.Agent.Restore)
			})
		})
	})

	return r
}

type healthResponse struct {
	Status   string    `json:"status"`
	Version  string    `json:"version"`
	Time     time.Time `json:"time"`
	Database string    `json:"database"`
}

type pinger interface {
	Ping(ctx context.Context) error
}

func health(pool pinger) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		ctx, cancel := context.WithTimeout(r.Context(), 2*time.Second)
		defer cancel()

		response := healthResponse{
			Status:   "ok",
			Version:  Version,
			Time:     time.Now().UTC(),
			Database: "up",
		}
		status := http.StatusOK

		if err := pool.Ping(ctx); err != nil {
			response.Status = "degraded"
			response.Database = "down"
			status = http.StatusServiceUnavailable
			slog.WarnContext(ctx, "ping database gagal", "error", err)
		}

		w.Header().Set("Content-Type", "application/json; charset=utf-8")
		w.Header().Set("Cache-Control", "no-store")
		w.WriteHeader(status)
		_ = json.NewEncoder(w).Encode(response)
	}
}

func auditLogs(deps *app.Deps) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		actor, ok := user.Actor(r.Context())
		if !ok {
			httpx.Error(w, http.StatusUnauthorized, "unauthorized", "Sesi tidak valid.")
			return
		}

		limit := 100
		if raw := r.URL.Query().Get("limit"); raw != "" {
			if parsed, err := strconv.Atoi(raw); err == nil {
				limit = parsed
			}
		}

		logs, err := deps.Audit.List(r.Context(), actor.OrgID, limit)
		if err != nil {
			deps.Logger.Error("gagal membaca audit log", "error", err)
			httpx.Error(w, http.StatusInternalServerError, "internal_error", "Terjadi kesalahan pada server.")
			return
		}

		httpx.JSON(w, http.StatusOK, map[string]any{"logs": logs})
	}
}

func requestLogger(logger *slog.Logger) func(http.Handler) http.Handler {
	return func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			start := time.Now()
			wrapped := middleware.NewWrapResponseWriter(w, r.ProtoMajor)

			next.ServeHTTP(wrapped, r)

			logger.Info("request",
				"method", r.Method,
				"path", r.URL.Path,
				"status", wrapped.Status(),
				"bytes", wrapped.BytesWritten(),
				"duration_ms", time.Since(start).Milliseconds(),
				"request_id", middleware.GetReqID(r.Context()),
			)
		})
	}
}
