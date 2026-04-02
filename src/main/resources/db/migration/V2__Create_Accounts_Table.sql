-- V2: Accounts table — top-level financial container per user
CREATE TABLE accounts (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID         NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name            VARCHAR(100) NOT NULL,
    description     VARCHAR(255),
    currency        VARCHAR(3)   NOT NULL DEFAULT 'USD',
    icon            VARCHAR(50),
    color           VARCHAR(7),
    is_default      BOOLEAN      NOT NULL DEFAULT false,
    created_at      TIMESTAMP    NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMP    NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_accounts_user_id ON accounts(user_id);

-- Only one default account per user
CREATE UNIQUE INDEX idx_accounts_user_default
    ON accounts(user_id) WHERE is_default = true;
