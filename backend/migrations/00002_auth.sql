-- +goose Up
ALTER TABLE users
    ADD COLUMN failed_login_attempts integer NOT NULL DEFAULT 0,
    ADD COLUMN locked_until timestamptz;

ALTER TABLE refresh_tokens
    ADD COLUMN last_used_at timestamptz,
    ADD COLUMN revoked_reason text NOT NULL DEFAULT '';

CREATE INDEX users_email_lookup_idx ON users (email);

CREATE INDEX refresh_tokens_active_user_idx
    ON refresh_tokens (user_id)
    WHERE revoked_at IS NULL;

-- +goose Down
DROP INDEX IF EXISTS refresh_tokens_active_user_idx;
DROP INDEX IF EXISTS users_email_lookup_idx;

ALTER TABLE refresh_tokens
    DROP COLUMN IF EXISTS revoked_reason,
    DROP COLUMN IF EXISTS last_used_at;

ALTER TABLE users
    DROP COLUMN IF EXISTS locked_until,
    DROP COLUMN IF EXISTS failed_login_attempts;
