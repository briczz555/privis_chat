-- +goose Up
CREATE EXTENSION IF NOT EXISTS citext;

CREATE TYPE user_role AS ENUM ('admin', 'member');
CREATE TYPE user_status AS ENUM ('active', 'disabled');
CREATE TYPE workspace_kind AS ENUM ('personal', 'project');
CREATE TYPE workspace_role AS ENUM ('owner', 'admin', 'editor', 'viewer');
CREATE TYPE session_kind AS ENUM ('personal', 'channel');
CREATE TYPE message_role AS ENUM ('user', 'assistant', 'system');
CREATE TYPE message_status AS ENUM ('pending', 'streaming', 'completed', 'failed', 'cancelled');
CREATE TYPE queue_status AS ENUM ('queued', 'processing', 'done', 'failed');
CREATE TYPE extraction_status AS ENUM ('pending', 'ready', 'failed');

CREATE TABLE organizations (
    id         uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    name       text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE users (
    id                   uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    org_id               uuid NOT NULL REFERENCES organizations (id) ON DELETE CASCADE,
    email                citext NOT NULL,
    name                 text NOT NULL,
    password_hash        text NOT NULL,
    must_change_password boolean NOT NULL DEFAULT true,
    role                 user_role NOT NULL DEFAULT 'member',
    status               user_status NOT NULL DEFAULT 'active',
    last_login_at        timestamptz,
    created_at           timestamptz NOT NULL DEFAULT now(),
    updated_at           timestamptz NOT NULL DEFAULT now(),
    UNIQUE (org_id, email)
);

CREATE TABLE agent_profiles (
    user_id    uuid PRIMARY KEY REFERENCES users (id) ON DELETE CASCADE,
    soul_md    text NOT NULL DEFAULT '',
    memory_md  text NOT NULL DEFAULT '',
    model      text NOT NULL DEFAULT '',
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE agent_profile_versions (
    id         uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id    uuid NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    soul_md    text NOT NULL,
    memory_md  text NOT NULL,
    note       text NOT NULL DEFAULT '',
    created_by uuid REFERENCES users (id) ON DELETE SET NULL,
    created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX agent_profile_versions_user_idx
    ON agent_profile_versions (user_id, created_at DESC);

CREATE TABLE refresh_tokens (
    id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id      uuid NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    token_hash   text NOT NULL UNIQUE,
    device_name  text NOT NULL DEFAULT '',
    user_agent   text NOT NULL DEFAULT '',
    ip           inet,
    expires_at   timestamptz NOT NULL,
    revoked_at   timestamptz,
    rotated_from uuid REFERENCES refresh_tokens (id) ON DELETE SET NULL,
    created_at   timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX refresh_tokens_user_idx ON refresh_tokens (user_id);

CREATE TABLE workspaces (
    id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    org_id          uuid NOT NULL REFERENCES organizations (id) ON DELETE CASCADE,
    kind            workspace_kind NOT NULL,
    name            text NOT NULL,
    slug            text NOT NULL,
    owner_id        uuid NOT NULL REFERENCES users (id) ON DELETE RESTRICT,
    instructions_md text NOT NULL DEFAULT '',
    archived_at     timestamptz,
    created_at      timestamptz NOT NULL DEFAULT now(),
    updated_at      timestamptz NOT NULL DEFAULT now(),
    UNIQUE (org_id, slug)
);

CREATE INDEX workspaces_owner_idx ON workspaces (owner_id);

CREATE TABLE workspace_members (
    workspace_id uuid NOT NULL REFERENCES workspaces (id) ON DELETE CASCADE,
    user_id      uuid NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    role         workspace_role NOT NULL DEFAULT 'editor',
    created_at   timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (workspace_id, user_id)
);

CREATE INDEX workspace_members_user_idx ON workspace_members (user_id);

CREATE TABLE sessions (
    id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    workspace_id    uuid NOT NULL REFERENCES workspaces (id) ON DELETE CASCADE,
    created_by      uuid NOT NULL REFERENCES users (id) ON DELETE RESTRICT,
    kind            session_kind NOT NULL,
    title           text NOT NULL DEFAULT '',
    model           text NOT NULL DEFAULT '',
    last_message_at timestamptz,
    message_count   integer NOT NULL DEFAULT 0,
    token_estimate  integer NOT NULL DEFAULT 0,
    compacted_at    timestamptz,
    archived_at     timestamptz,
    created_at      timestamptz NOT NULL DEFAULT now(),
    updated_at      timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX sessions_workspace_idx ON sessions (workspace_id, last_message_at DESC NULLS LAST);

CREATE TABLE messages (
    id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    session_id    uuid NOT NULL REFERENCES sessions (id) ON DELETE CASCADE,
    author_id     uuid REFERENCES users (id) ON DELETE SET NULL,
    role          message_role NOT NULL,
    content_md    text NOT NULL DEFAULT '',
    status        message_status NOT NULL DEFAULT 'completed',
    client_msg_id text,
    reply_to_id   uuid REFERENCES messages (id) ON DELETE SET NULL,
    token_in      integer NOT NULL DEFAULT 0,
    token_out     integer NOT NULL DEFAULT 0,
    error         text,
    created_at    timestamptz NOT NULL DEFAULT now(),
    completed_at  timestamptz
);

CREATE UNIQUE INDEX messages_client_msg_id_key
    ON messages (session_id, client_msg_id)
    WHERE client_msg_id IS NOT NULL;

CREATE INDEX messages_session_created_idx ON messages (session_id, created_at);

CREATE TABLE session_summaries (
    id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    session_id       uuid NOT NULL REFERENCES sessions (id) ON DELETE CASCADE,
    up_to_message_id uuid REFERENCES messages (id) ON DELETE SET NULL,
    summary_md       text NOT NULL,
    tokens_before    integer NOT NULL DEFAULT 0,
    tokens_after     integer NOT NULL DEFAULT 0,
    created_at       timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX session_summaries_session_idx ON session_summaries (session_id, created_at DESC);

CREATE TABLE session_queue (
    id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    session_id  uuid NOT NULL REFERENCES sessions (id) ON DELETE CASCADE,
    message_id  uuid NOT NULL REFERENCES messages (id) ON DELETE CASCADE,
    status      queue_status NOT NULL DEFAULT 'queued',
    created_at  timestamptz NOT NULL DEFAULT now(),
    started_at  timestamptz,
    finished_at timestamptz
);

CREATE INDEX session_queue_pending_idx
    ON session_queue (session_id, created_at)
    WHERE status = 'queued';

CREATE TABLE files (
    id                uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    org_id            uuid NOT NULL REFERENCES organizations (id) ON DELETE CASCADE,
    workspace_id      uuid REFERENCES workspaces (id) ON DELETE SET NULL,
    uploaded_by       uuid REFERENCES users (id) ON DELETE SET NULL,
    name              text NOT NULL,
    mime              text NOT NULL,
    size_bytes        bigint NOT NULL,
    sha256            text,
    storage_key       text NOT NULL UNIQUE,
    extraction_status extraction_status NOT NULL DEFAULT 'pending',
    extracted_text    text,
    created_at        timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX files_workspace_idx ON files (workspace_id);

CREATE TABLE message_files (
    message_id uuid NOT NULL REFERENCES messages (id) ON DELETE CASCADE,
    file_id    uuid NOT NULL REFERENCES files (id) ON DELETE CASCADE,
    PRIMARY KEY (message_id, file_id)
);

CREATE TABLE audit_logs (
    id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    org_id      uuid NOT NULL REFERENCES organizations (id) ON DELETE CASCADE,
    actor_id    uuid REFERENCES users (id) ON DELETE SET NULL,
    action      text NOT NULL,
    target_type text NOT NULL,
    target_id   text NOT NULL,
    meta        jsonb NOT NULL DEFAULT '{}'::jsonb,
    created_at  timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX audit_logs_created_idx ON audit_logs (created_at DESC);

-- Organisasi default untuk instalasi single-tenant.
INSERT INTO organizations (id, name)
VALUES ('00000000-0000-0000-0000-000000000001', 'Privis')
ON CONFLICT (id) DO NOTHING;

-- +goose Down
DROP TABLE IF EXISTS audit_logs;
DROP TABLE IF EXISTS message_files;
DROP TABLE IF EXISTS files;
DROP TABLE IF EXISTS session_queue;
DROP TABLE IF EXISTS session_summaries;
DROP TABLE IF EXISTS messages;
DROP TABLE IF EXISTS sessions;
DROP TABLE IF EXISTS workspace_members;
DROP TABLE IF EXISTS workspaces;
DROP TABLE IF EXISTS refresh_tokens;
DROP TABLE IF EXISTS agent_profile_versions;
DROP TABLE IF EXISTS agent_profiles;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS organizations;

DROP TYPE IF EXISTS extraction_status;
DROP TYPE IF EXISTS queue_status;
DROP TYPE IF EXISTS message_status;
DROP TYPE IF EXISTS message_role;
DROP TYPE IF EXISTS session_kind;
DROP TYPE IF EXISTS workspace_role;
DROP TYPE IF EXISTS workspace_kind;
DROP TYPE IF EXISTS user_status;
DROP TYPE IF EXISTS user_role;
