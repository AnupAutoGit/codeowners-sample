-- Migration: 0002 add payments table
-- Author: payments team
-- Date: 2026-05-25

BEGIN;

CREATE TABLE IF NOT EXISTS payments (
    id              BIGSERIAL PRIMARY KEY,
    order_id        BIGINT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    provider        VARCHAR(32) NOT NULL,
    provider_ref    VARCHAR(128) NOT NULL,
    amount_cents    BIGINT NOT NULL CHECK (amount_cents > 0),
    currency        CHAR(3) NOT NULL DEFAULT 'USD',
    status          VARCHAR(32) NOT NULL DEFAULT 'pending',
    captured_at     TIMESTAMPTZ,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (provider, provider_ref)
);

CREATE INDEX idx_payments_order_id ON payments(order_id);
CREATE INDEX idx_payments_status   ON payments(status) WHERE status = 'pending';

COMMIT;

-- rollback
-- BEGIN;
-- DROP TABLE IF EXISTS payments;
-- COMMIT;
