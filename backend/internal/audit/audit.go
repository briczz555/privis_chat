package audit

import (
	"context"
	"encoding/json"
	"log/slog"
	"time"

	"github.com/jackc/pgx/v5/pgxpool"
)

// Recorder menyimpan jejak audit. Kegagalan menulis audit tidak boleh
// menggagalkan operasi utama, tetapi selalu dicatat di log server.
type Recorder struct {
	pool   *pgxpool.Pool
	logger *slog.Logger
}

func New(pool *pgxpool.Pool, logger *slog.Logger) *Recorder {
	return &Recorder{pool: pool, logger: logger}
}

type Event struct {
	OrgID      string
	ActorID    string
	Action     string
	TargetType string
	TargetID   string
	Meta       map[string]any
}

func (r *Recorder) Record(ctx context.Context, event Event) {
	meta := []byte("{}")
	if event.Meta != nil {
		encoded, err := json.Marshal(event.Meta)
		if err == nil {
			meta = encoded
		}
	}

	_, err := r.pool.Exec(ctx, `
		INSERT INTO audit_logs (org_id, actor_id, action, target_type, target_id, meta)
		VALUES (
			COALESCE(
				NULLIF($1, '')::uuid,
				(SELECT id FROM organizations ORDER BY created_at LIMIT 1)
			),
			NULLIF($2, '')::uuid, $3, $4, $5, $6::jsonb
		)
	`, event.OrgID, event.ActorID, event.Action, event.TargetType, event.TargetID, meta)
	if err != nil {
		r.logger.Error("gagal menulis audit log", "action", event.Action, "error", err)
	}
}

type Log struct {
	ID         string          `json:"id"`
	Action     string          `json:"action"`
	TargetType string          `json:"targetType"`
	TargetID   string          `json:"targetId"`
	ActorName  string          `json:"actorName,omitempty"`
	ActorEmail string          `json:"actorEmail,omitempty"`
	Meta       json.RawMessage `json:"meta"`
	CreatedAt  time.Time       `json:"createdAt"`
}

// List mengembalikan audit log terbaru untuk organisasi.
func (r *Recorder) List(ctx context.Context, orgID string, limit int) ([]Log, error) {
	if limit <= 0 || limit > 200 {
		limit = 100
	}

	rows, err := r.pool.Query(ctx, `
		SELECT al.id, al.action, al.target_type, al.target_id, al.meta, al.created_at,
		       COALESCE(u.name, ''), COALESCE(u.email::text, '')
		FROM audit_logs al
		LEFT JOIN users u ON u.id = al.actor_id
		WHERE al.org_id = $1
		ORDER BY al.created_at DESC
		LIMIT $2
	`, orgID, limit)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	logs := make([]Log, 0, limit)
	for rows.Next() {
		var entry Log
		if err := rows.Scan(
			&entry.ID,
			&entry.Action,
			&entry.TargetType,
			&entry.TargetID,
			&entry.Meta,
			&entry.CreatedAt,
			&entry.ActorName,
			&entry.ActorEmail,
		); err != nil {
			return nil, err
		}
		logs = append(logs, entry)
	}

	return logs, rows.Err()
}
