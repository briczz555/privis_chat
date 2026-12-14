package agent

import (
	"errors"
	"log/slog"
	"net/http"
	"strconv"

	"github.com/go-chi/chi/v5"

	"github.com/briczz/privis_chat/backend/internal/httpx"
	"github.com/briczz/privis_chat/backend/internal/user"
)

type Handler struct {
	service *Service
	logger  *slog.Logger
}

func NewHandler(service *Service, logger *slog.Logger) *Handler {
	return &Handler{service: service, logger: logger}
}

func (h *Handler) Get(w http.ResponseWriter, r *http.Request) {
	actor, ok := user.Actor(r.Context())
	if !ok {
		httpx.Error(w, http.StatusUnauthorized, "unauthorized", "Sesi tidak valid.")
		return
	}

	profile, err := h.service.Get(r.Context(), actor.ID)
	if err != nil {
		h.fail(w, err)
		return
	}

	httpx.JSON(w, http.StatusOK, profile)
}

func (h *Handler) UpdateSoul(w http.ResponseWriter, r *http.Request) {
	var request struct {
		Content string `json:"content"`
	}
	if !httpx.Decode(w, r, &request) {
		return
	}

	actor, _ := user.Actor(r.Context())
	profile, err := h.service.UpdateSoul(r.Context(), actor, request.Content)
	if err != nil {
		h.fail(w, err)
		return
	}

	httpx.JSON(w, http.StatusOK, profile)
}

func (h *Handler) UpdateMemory(w http.ResponseWriter, r *http.Request) {
	var request struct {
		Content string `json:"content"`
	}
	if !httpx.Decode(w, r, &request) {
		return
	}

	actor, _ := user.Actor(r.Context())
	profile, err := h.service.UpdateMemory(r.Context(), actor, request.Content)
	if err != nil {
		h.fail(w, err)
		return
	}

	httpx.JSON(w, http.StatusOK, profile)
}

func (h *Handler) Versions(w http.ResponseWriter, r *http.Request) {
	actor, ok := user.Actor(r.Context())
	if !ok {
		httpx.Error(w, http.StatusUnauthorized, "unauthorized", "Sesi tidak valid.")
		return
	}

	limit := 20
	if raw := r.URL.Query().Get("limit"); raw != "" {
		if parsed, err := strconv.Atoi(raw); err == nil {
			limit = parsed
		}
	}

	versions, err := h.service.Versions(r.Context(), actor.ID, limit)
	if err != nil {
		h.fail(w, err)
		return
	}

	httpx.JSON(w, http.StatusOK, map[string]any{"versions": versions})
}

func (h *Handler) Restore(w http.ResponseWriter, r *http.Request) {
	actor, _ := user.Actor(r.Context())
	profile, err := h.service.Restore(r.Context(), actor, chi.URLParam(r, "id"))
	if err != nil {
		h.fail(w, err)
		return
	}

	httpx.JSON(w, http.StatusOK, profile)
}

func (h *Handler) fail(w http.ResponseWriter, err error) {
	var validation ValidationError
	switch {
	case errors.As(err, &validation):
		httpx.Error(w, http.StatusBadRequest, "validation_error", validation.Message)
	case errors.Is(err, ErrNotFound):
		httpx.Error(w, http.StatusNotFound, "not_found", "Versi agent tidak ditemukan.")
	default:
		h.logger.Error("operasi agent gagal", "error", err)
		httpx.Error(w, http.StatusInternalServerError, "internal_error", "Terjadi kesalahan pada server.")
	}
}
