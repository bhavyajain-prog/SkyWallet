-- V2: Wallets table
CREATE TABLE wallets (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID         NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name            VARCHAR(100) NOT NULL,
    balance         DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
    currency        VARCHAR(3)   NOT NULL DEFAULT 'USD',
    is_default      BOOLEAN      NOT NULL DEFAULT false,
    created_at      TIMESTAMP    NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMP    NOT NULL DEFAULT NOW()
);

-- Indexes
CREATE INDEX idx_wallets_user_id ON wallets(user_id);

-- Constraint: Only one default wallet per user (partial unique index)
CREATE UNIQUE INDEX idx_wallets_user_default
    ON wallets(user_id)
    WHERE is_default = true;
