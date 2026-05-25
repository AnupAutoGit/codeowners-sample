-- Migration: 0004 add audit_log table
-- Style: raw SQL (e.g., goose, golang-migrate, dbmate)
-- Author: platform team
-- Date: 2026-05-25

-- +goose Up
-- +goose StatementBegin
BEGIN;

CREATE TABLE IF NOT EXISTS audit_log (
    id           BIGSERIAL PRIMARY KEY,
    actor_id     BIGINT,
    actor_type   VARCHAR(32) NOT NULL CHECK (actor_type IN ('user','service','system')),
    action       VARCHAR(64) NOT NULL,
    resource     VARCHAR(64) NOT NULL,
    resource_id  TEXT,
    metadata     JSONB NOT NULL DEFAULT '{}'::jsonb,
    ip_address   INET,
    occurred_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_audit_log_actor      ON audit_log(actor_type, actor_id);
CREATE INDEX idx_audit_log_resource   ON audit_log(resource, resource_id);
CREATE INDEX idx_audit_log_occurred   ON audit_log(occurred_at DESC);
CREATE INDEX idx_audit_log_metadata   ON audit_log USING GIN (metadata);

COMMIT;
-- +goose StatementEnd

-- +goose Down
-- +goose StatementBegin
DROP TABLE IF EXISTS audit_log;
-- +goose StatementEnd
