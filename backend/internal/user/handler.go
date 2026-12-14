package user

import (
	"errors"
	"log/slog"
	"net/http"

	"github.com/go-chi/chi/v5"

	"github.com/briczz/privis_chat/backend/internal/httpx"
)

type Handler struct {
	service *Service
	logger  *slog.Logger
}

func NewHandler(service *Service, logger *slog.Logger) *Handler {
	return &Handler{service: service, logger: logger}
}

func (h *Handler) List(w http.ResponseWriter, r *http.Request) {
	actor, ok := Actor(r.Context())
	if !ok {
		httpx.Error(w, http.StatusUnauthorized, "unauthorized", "Sesi tidak valid.")
		return
	}

	users, err := h.service.List(r.Context(), actor.OrgID)
	if err != nil {
		h.fail(w, err)
		return
	}

	httpx.JSON(w, http.StatusOK, map[string]any{"users": users})
}

func (h *Handler) Create(w http.ResponseWriter, r *http.Request) {
	var request struct {
		Email           string `json:"email"`
		Name            string `json:"name"`
		Role            string `json:"role"`
		InitialPassword string `json:"initialPassword"`
	}
	if !httpx.Decode(w, r, &request) {
		return
	}

	actor, ok := Actor(r.Context())
	if !ok {
		httpx.Error(w, http.StatusUnauthorized, "unauthorized", "Sesi tidak valid.")
		return
	}

	created, err := h.service.Create(r.Context(), &actor, CreateUserInput{
		Email:    request.Email,
		Name:     request.Name,
		Password: request.InitialPassword,
		Role:     Role(request.Role),
	})
	if err != nil {
		h.fail(w, err)
		return
	}

	httpx.JSON(w, http.StatusCreated, created)
}

func (h *Handler) Update(w http.ResponseWriter, r *http.Request) {
	var request struct {
		Name   *string `json:"name"`
		Role   *Role   `json:"role"`
		Status *Status `json:"status"`
	}
	if !httpx.Decode(w, r, &request) {
		return
	}

	actor, ok := Actor(r.Context())
	if !ok {
		httpx.Error(w, http.StatusUnauthorized, "unauthorized", "Sesi tidak valid.")
		return
	}

	updated, err := h.service.Update(r.Context(), actor, chi.URLParam(r, "id"), UpdateUserInput{
		Name:   request.Name,
		Role:   request.Role,
		Status: request.Status,
	})
	if err != nil {
		h.fail(w, err)
		return
	}

	httpx.JSON(w, http.StatusOK, updated)
}

func (h *Handler) ResetPassword(w http.ResponseWriter, r *http.Request) {
	var request struct {
		NewPassword string `json:"newPassword"`
	}
	if !httpx.Decode(w, r, &request) {
		return
	}

	actor, ok := Actor(r.Context())
	if !ok {
		httpx.Error(w, http.StatusUnauthorized, "unauthorized", "Sesi tidak valid.")
		return
	}

	if err := h.service.ResetPassword(r.Context(), actor, chi.URLParam(r, "id"), request.NewPassword); err != nil {
		h.fail(w, err)
		return
	}

	httpx.NoContent(w)
}

func (h *Handler) fail(w http.ResponseWriter, err error) {
	var validation ValidationError
	switch {
	case errors.As(err, &validation):
		httpx.Error(w, http.StatusBadRequest, "validation_error", validation.Message)
	case errors.Is(err, ErrEmailExists):
		httpx.Error(w, http.StatusConflict, "email_exists", "Email sudah terdaftar.")
	case errors.Is(err, ErrNotFound):
		httpx.Error(w, http.StatusNotFound, "not_found", "User tidak ditemukan.")
	case errors.Is(err, ErrForbidden):
		httpx.Error(w, http.StatusForbidden, "forbidden", "Admin tidak boleh menonaktifkan atau menurunkan dirinya sendiri.")
	default:
		h.logger.Error("operasi admin gagal", "error", err)
		httpx.Error(w, http.StatusInternalServerError, "internal_error", "Terjadi kesalahan pada server.")
	}
}
