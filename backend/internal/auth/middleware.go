package auth

import (
	"errors"
	"net/http"
	"strings"

	"github.com/jackc/pgx/v5"

	"github.com/briczz/privis_chat/backend/internal/httpx"
	"github.com/briczz/privis_chat/backend/internal/user"
)

type Authenticator struct {
	users  *user.Store
	tokens *TokenManager
}

func NewAuthenticator(users *user.Store, tokens *TokenManager) *Authenticator {
	return &Authenticator{users: users, tokens: tokens}
}

func (a *Authenticator) Authenticate(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		header := r.Header.Get("Authorization")
		if !strings.HasPrefix(header, "Bearer ") {
			httpx.Error(w, http.StatusUnauthorized, "unauthorized", "Token akses tidak ditemukan.")
			return
		}

		raw := strings.TrimSpace(strings.TrimPrefix(header, "Bearer "))
		claims, err := a.tokens.ParseAccessToken(raw)
		if err != nil {
			httpx.Error(w, http.StatusUnauthorized, "invalid_token", "Sesi tidak valid atau sudah berakhir.")
			return
		}

		u, err := a.users.GetByID(r.Context(), claims.Subject)
		if errors.Is(err, pgx.ErrNoRows) {
			httpx.Error(w, http.StatusUnauthorized, "invalid_token", "Sesi tidak valid.")
			return
		}
		if err != nil {
			httpx.Error(w, http.StatusInternalServerError, "internal_error", "Terjadi kesalahan pada server.")
			return
		}
		if u.Status != user.StatusActive {
			httpx.Error(w, http.StatusUnauthorized, "account_disabled", "Akun dinonaktifkan.")
			return
		}

		ctx := user.WithActor(r.Context(), u)
		next.ServeHTTP(w, r.WithContext(ctx))
	})
}

func (a *Authenticator) RequirePasswordChanged(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		actor, ok := user.Actor(r.Context())
		if !ok {
			httpx.Error(w, http.StatusUnauthorized, "unauthorized", "Sesi tidak valid.")
			return
		}
		if actor.MustChangePassword {
			httpx.Error(w, http.StatusForbidden, "password_change_required", "Kamu harus mengganti password terlebih dahulu.")
			return
		}
		next.ServeHTTP(w, r)
	})
}

func (a *Authenticator) RequireAdmin(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		actor, ok := user.Actor(r.Context())
		if !ok {
			httpx.Error(w, http.StatusUnauthorized, "unauthorized", "Sesi tidak valid.")
			return
		}
		if actor.Role != user.RoleAdmin {
			httpx.Error(w, http.StatusForbidden, "forbidden", "Hanya admin yang boleh mengakses fitur ini.")
			return
		}
		next.ServeHTTP(w, r)
	})
}
