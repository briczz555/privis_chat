package auth

import (
	"errors"
	"log/slog"
	"net"
	"net/http"
	"strings"
	"time"

	"github.com/go-chi/chi/v5"

	"github.com/briczz/privis_chat/backend/internal/httpx"
	"github.com/briczz/privis_chat/backend/internal/password"
	"github.com/briczz/privis_chat/backend/internal/user"
)

type Handler struct {
	service *Service
	logger  *slog.Logger
}

func NewHandler(service *Service, logger *slog.Logger) *Handler {
	return &Handler{service: service, logger: logger}
}

func (h *Handler) Login(w http.ResponseWriter, r *http.Request) {
	var request struct {
		Email    string `json:"email"`
		Password string `json:"password"`
	}
	if !httpx.Decode(w, r, &request) {
		return
	}

	session, err := h.service.Login(r.Context(), request.Email, request.Password, requestMeta(r))
	if err != nil {
		h.fail(w, err)
		return
	}

	httpx.JSON(w, http.StatusOK, session)
}

func (h *Handler) Refresh(w http.ResponseWriter, r *http.Request) {
	var request struct {
		RefreshToken string `json:"refreshToken"`
	}
	if !httpx.Decode(w, r, &request) {
		return
	}

	session, err := h.service.Refresh(r.Context(), request.RefreshToken)
	if err != nil {
		h.fail(w, err)
		return
	}

	httpx.JSON(w, http.StatusOK, session)
}

func (h *Handler) Logout(w http.ResponseWriter, r *http.Request) {
	var request struct {
		RefreshToken string `json:"refreshToken"`
	}
	if !httpx.Decode(w, r, &request) {
		return
	}

	if err := h.service.Logout(r.Context(), request.RefreshToken); err != nil {
		h.fail(w, err)
		return
	}

	httpx.NoContent(w)
}

func (h *Handler) LogoutAll(w http.ResponseWriter, r *http.Request) {
	actor, _ := user.Actor(r.Context())
	if err := h.service.LogoutAll(r.Context(), actor); err != nil {
		h.fail(w, err)
		return
	}
	httpx.NoContent(w)
}

func (h *Handler) Me(w http.ResponseWriter, r *http.Request) {
	actor, ok := user.Actor(r.Context())
	if !ok {
		httpx.Error(w, http.StatusUnauthorized, "unauthorized", "Sesi tidak valid.")
		return
	}
	httpx.JSON(w, http.StatusOK, actor)
}

func (h *Handler) ChangePassword(w http.ResponseWriter, r *http.Request) {
	var request struct {
		CurrentPassword string `json:"currentPassword"`
		NewPassword     string `json:"newPassword"`
	}
	if !httpx.Decode(w, r, &request) {
		return
	}

	actor, _ := user.Actor(r.Context())
	session, err := h.service.ChangePassword(
		r.Context(),
		actor.ID,
		request.CurrentPassword,
		request.NewPassword,
		requestMeta(r),
	)
	if err != nil {
		h.fail(w, err)
		return
	}

	httpx.JSON(w, http.StatusOK, session)
}

func (h *Handler) Devices(w http.ResponseWriter, r *http.Request) {
	actor, _ := user.Actor(r.Context())
	records, err := h.service.Devices(r.Context(), actor.ID)
	if err != nil {
		h.fail(w, err)
		return
	}

	devices := make([]deviceResponse, 0, len(records))
	for _, record := range records {
		devices = append(devices, deviceResponse{
			ID:         record.ID,
			DeviceName: record.DeviceName,
			UserAgent:  record.UserAgent,
			IP:         record.IP,
			CreatedAt:  record.CreatedAt,
			LastUsedAt: record.LastUsedAt,
			ExpiresAt:  record.ExpiresAt,
		})
	}

	httpx.JSON(w, http.StatusOK, map[string]any{"devices": devices})
}

func (h *Handler) RevokeDevice(w http.ResponseWriter, r *http.Request) {
	actor, _ := user.Actor(r.Context())
	if err := h.service.RevokeDevice(r.Context(), actor, chi.URLParam(r, "id")); err != nil {
		h.fail(w, err)
		return
	}
	httpx.NoContent(w)
}

type deviceResponse struct {
	ID         string     `json:"id"`
	DeviceName string     `json:"deviceName"`
	UserAgent  string     `json:"userAgent"`
	IP         string     `json:"ip"`
	CreatedAt  time.Time  `json:"createdAt"`
	LastUsedAt *time.Time `json:"lastUsedAt"`
	ExpiresAt  time.Time  `json:"expiresAt"`
}

func (h *Handler) fail(w http.ResponseWriter, err error) {
	switch {
	case errors.Is(err, ErrInvalidCredentials):
		httpx.Error(w, http.StatusUnauthorized, "invalid_credentials", "Email atau password salah.")
	case errors.Is(err, ErrAccountLocked):
		httpx.Error(w, http.StatusTooManyRequests, "account_locked", "Akun terkunci sementara. Coba lagi dalam 15 menit.")
	case errors.Is(err, ErrAccountDisabled):
		httpx.Error(w, http.StatusForbidden, "account_disabled", "Akun dinonaktifkan. Hubungi admin.")
	case errors.Is(err, ErrInvalidToken):
		httpx.Error(w, http.StatusUnauthorized, "invalid_token", "Sesi tidak valid atau sudah berakhir.")
	case errors.Is(err, ErrInvalidCurrentPassword):
		httpx.Error(w, http.StatusBadRequest, "invalid_password", "Password saat ini salah.")
	case errors.Is(err, ErrSamePassword):
		httpx.Error(w, http.StatusBadRequest, "same_password", "Password baru harus berbeda dari password lama.")
	case errors.Is(err, password.ErrWeakPassword):
		httpx.Error(w, http.StatusBadRequest, "weak_password", password.ErrWeakPassword.Error())
	case errors.Is(err, ErrDeviceNotFound):
		httpx.Error(w, http.StatusNotFound, "not_found", "Perangkat tidak ditemukan.")
	default:
		h.logger.Error("operasi auth gagal", "error", err)
		httpx.Error(w, http.StatusInternalServerError, "internal_error", "Terjadi kesalahan pada server.")
	}
}

func requestMeta(r *http.Request) RequestMeta {
	userAgent := strings.TrimSpace(r.UserAgent())
	deviceName := strings.TrimSpace(r.Header.Get("X-Device-Name"))
	if deviceName == "" {
		deviceName = userAgent
	}
	deviceName = truncate(deviceName, 160)

	ip := r.RemoteAddr
	if host, _, err := net.SplitHostPort(ip); err == nil {
		ip = host
	}

	return RequestMeta{
		DeviceName: deviceName,
		UserAgent:  truncate(userAgent, 300),
		IP:         ip,
	}
}

func truncate(value string, max int) string {
	if len(value) <= max {
		return value
	}
	return value[:max]
}
