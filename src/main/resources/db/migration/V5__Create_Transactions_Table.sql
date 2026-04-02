-- V5: Transactions table — now with account_id denormalization
CREATE TABLE transactions (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id             UUID           NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    account_id          UUID           REFERENCES accounts(id) ON DELETE SET NULL,
    wallet_id           UUID           NOT NULL REFERENCES wallets(id) ON DELETE CASCADE,
    category_id         UUID           REFERENCES categories(id) ON DELETE SET NULL,
    type                VARCHAR(20)    NOT NULL CHECK (type IN ('INCOME', 'EXPENSE', 'TRANSFER')),
    amount              DECIMAL(15, 2) NOT NULL CHECK (amount > 0),
    description         VARCHAR(255),
    transaction_date    TIMESTAMP      NOT NULL DEFAULT NOW(),
    created_at          TIMESTAMP      NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMP      NOT NULL DEFAULT NOW()
);

-- Indexes for common queries
CREATE INDEX idx_transactions_user_id     ON transactions(user_id);
CREATE INDEX idx_transactions_account_id  ON transactions(account_id);
CREATE INDEX idx_transactions_wallet_id   ON transactions(wallet_id);
CREATE INDEX idx_transactions_category_id ON transactions(category_id);
CREATE INDEX idx_transactions_date        ON transactions(transaction_date);
CREATE INDEX idx_transactions_type        ON transactions(type);

-- Composite index for user's transactions by date (most common query pattern)
CREATE INDEX idx_transactions_user_date
    ON transactions(user_id, transaction_date DESC);

-- Composite index for account-level transaction history
CREATE INDEX idx_transactions_account_date
    ON transactions(account_id, transaction_date DESC);
