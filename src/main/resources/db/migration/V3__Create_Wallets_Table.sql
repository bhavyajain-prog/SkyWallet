-- V3: Wallets table — partitions within an account
-- Each wallet is a named partition of the account's money.
CREATE TABLE wallets (
    id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id           UUID           NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    account_id        UUID           NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
    name              VARCHAR(100)   NOT NULL,
    description       VARCHAR(255),
    balance           DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
    allocated_amount  DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
    allocation_mode   VARCHAR(10)    NOT NULL DEFAULT 'HARD'
                      CHECK (allocation_mode IN ('HARD', 'SOFT')),
    currency          VARCHAR(3)     NOT NULL DEFAULT 'USD',
    icon              VARCHAR(50),
    color             VARCHAR(7),
    is_default        BOOLEAN        NOT NULL DEFAULT false,
    created_at        TIMESTAMP      NOT NULL DEFAULT NOW(),
    updated_at        TIMESTAMP      NOT NULL DEFAULT NOW()
);

-- Indexes
CREATE INDEX idx_wallets_user_id ON wallets(user_id);
CREATE INDEX idx_wallets_account_id ON wallets(account_id);

-- Only one default wallet (partition) per account
CREATE UNIQUE INDEX idx_wallets_account_default
    ON wallets(account_id) WHERE is_default = true;
