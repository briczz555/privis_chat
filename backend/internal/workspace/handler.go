package workspace

import (
	"errors"
	"log/slog"
	"net/http"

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

func (h *Handler) List(w http.ResponseWriter, r *http.Request) {
	actor, ok := user.Actor(r.Context())
	if !ok {
		httpx.Error(w, http.StatusUnauthorized, "unauthorized", "Sesi tidak valid.")
		return
	}

	workspaces, err := h.service.List(r.Context(), actor)
	if err != nil {
		h.fail(w, err)
		return
	}

	httpx.JSON(w, http.StatusOK, map[string]any{"workspaces": workspaces})
}

func (h *Handler) Create(w http.ResponseWriter, r *http.Request) {
	var request struct {
		Name string `json:"name"`
	}
	if !httpx.Decode(w, r, &request) {
		return
	}

	actor, _ := user.Actor(r.Context())
	created, err := h.service.Create(r.Context(), actor, CreateInput{Name: request.Name})
	if err != nil {
		h.fail(w, err)
		return
	}

	httpx.JSON(w, http.StatusCreated, created)
}

func (h *Handler) Get(w http.ResponseWriter, r *http.Request) {
	actor, _ := user.Actor(r.Context())
	ws, err := h.service.Get(r.Context(), actor, chi.URLParam(r, "id"))
	if err != nil {
		h.fail(w, err)
		return
	}
	httpx.JSON(w, http.StatusOK, ws)
}

func (h *Handler) Update(w http.ResponseWriter, r *http.Request) {
	var request struct {
		Name         *string `json:"name"`
		Instructions *string `json:"instructions"`
	}
	if !httpx.Decode(w, r, &request) {
		return
	}

	actor, _ := user.Actor(r.Context())
	updated, err := h.service.Update(r.Context(), actor, chi.URLParam(r, "id"), UpdateInput{
		Name:         request.Name,
		Instructions: request.Instructions,
	})
	if err != nil {
		h.fail(w, err)
		return
	}

	httpx.JSON(w, http.StatusOK, updated)
}

func (h *Handler) Archive(w http.ResponseWriter, r *http.Request) {
	actor, _ := user.Actor(r.Context())
	if err := h.service.Archive(r.Context(), actor, chi.URLParam(r, "id")); err != nil {
		h.fail(w, err)
		return
	}
	httpx.NoContent(w)
}

func (h *Handler) Members(w http.ResponseWriter, r *http.Request) {
	actor, _ := user.Actor(r.Context())
	members, err := h.service.Members(r.Context(), actor, chi.URLParam(r, "id"))
	if err != nil {
		h.fail(w, err)
		return
	}
	httpx.JSON(w, http.StatusOK, map[string]any{"members": members})
}

func (h *Handler) AddMember(w http.ResponseWriter, r *http.Request) {
	var request struct {
		Email string `json:"email"`
		Role  Role   `json:"role"`
	}
	if !httpx.Decode(w, r, &request) {
		return
	}

	actor, _ := user.Actor(r.Context())
	member, err := h.service.AddMember(r.Context(), actor, chi.URLParam(r, "id"), AddMemberInput{
		Email: request.Email,
		Role:  request.Role,
	})
	if err != nil {
		h.fail(w, err)
		return
	}

	httpx.JSON(w, http.StatusCreated, member)
}

func (h *Handler) UpdateMemberRole(w http.ResponseWriter, r *http.Request) {
	var request struct {
		Role Role `json:"role"`
	}
	if !httpx.Decode(w, r, &request) {
		return
	}

	actor, _ := user.Actor(r.Context())
	member, err := h.service.UpdateMemberRole(
		r.Context(),
		actor,
		chi.URLParam(r, "id"),
		chi.URLParam(r, "userId"),
		request.Role,
	)
	if err != nil {
		h.fail(w, err)
		return
	}

	httpx.JSON(w, http.StatusOK, member)
}

func (h *Handler) RemoveMember(w http.ResponseWriter, r *http.Request) {
	actor, _ := user.Actor(r.Context())
	if err := h.service.RemoveMember(
		r.Context(),
		actor,
		chi.URLParam(r, "id"),
		chi.URLParam(r, "userId"),
	); err != nil {
		h.fail(w, err)
		return
	}
	httpx.NoContent(w)
}

func (h *Handler) TransferOwner(w http.ResponseWriter, r *http.Request) {
	var request struct {
		UserID string `json:"userId"`
	}
	if !httpx.Decode(w, r, &request) {
		return
	}

	actor, _ := user.Actor(r.Context())
	if err := h.service.TransferOwner(
		r.Context(),
		actor,
		chi.URLParam(r, "id"),
		request.UserID,
	); err != nil {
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
	case errors.Is(err, ErrNotFound):
		httpx.Error(w, http.StatusNotFound, "not_found", "Workspace tidak ditemukan.")
	case errors.Is(err, ErrForbidden):
		httpx.Error(w, http.StatusForbidden, "forbidden", "Kamu tidak punya izin untuk aksi ini.")
	case errors.Is(err, ErrMemberExists):
		httpx.Error(w, http.StatusConflict, "member_exists", "User sudah menjadi anggota workspace.")
	case errors.Is(err, ErrMemberNotFound):
		httpx.Error(w, http.StatusNotFound, "member_not_found", "Anggota tidak ditemukan.")
	case errors.Is(err, ErrUserNotFound):
		httpx.Error(w, http.StatusNotFound, "user_not_found", "User tidak ditemukan atau tidak aktif.")
	case errors.Is(err, ErrOwnerProtected):
		httpx.Error(w, http.StatusBadRequest, "owner_protected", "Owner tidak bisa diubah lewat aksi ini. Gunakan transfer ownership.")
	case errors.Is(err, ErrSelfTransfer):
		httpx.Error(w, http.StatusBadRequest, "self_transfer", "Tidak bisa memindahkan ownership ke diri sendiri.")
	case errors.Is(err, ErrPersonalArchive):
		httpx.Error(w, http.StatusBadRequest, "personal_archive", "Workspace pribadi tidak bisa diarsipkan.")
	default:
		h.logger.Error("operasi workspace gagal", "error", err)
		httpx.Error(w, http.StatusInternalServerError, "internal_error", "Terjadi kesalahan pada server.")
	}
}
