-- V5: Budgets table
CREATE TABLE budgets (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID           NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    category_id     UUID REFERENCES categories(id) ON DELETE CASCADE,
    wallet_id       UUID REFERENCES wallets(id) ON DELETE CASCADE,
    name            VARCHAR(100)   NOT NULL,
    amount          DECIMAL(15, 2) NOT NULL CHECK (amount > 0),
    period          VARCHAR(20)    NOT NULL CHECK (period IN ('DAILY', 'WEEKLY', 'MONTHLY', 'YEARLY')),
    start_date      DATE           NOT NULL,
    end_date        DATE,
    is_active       BOOLEAN        NOT NULL DEFAULT true,
    created_at      TIMESTAMP      NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMP      NOT NULL DEFAULT NOW(),

    -- Budget must be for either category or wallet, not both
    CONSTRAINT chk_budget_scope CHECK (
        (category_id IS NOT NULL AND wallet_id IS NULL) OR
        (category_id IS NULL AND wallet_id IS NOT NULL)
    )
);

-- Indexes
CREATE INDEX idx_budgets_user_id     ON budgets(user_id);
CREATE INDEX idx_budgets_category_id ON budgets(category_id);
CREATE INDEX idx_budgets_wallet_id   ON budgets(wallet_id);
CREATE INDEX idx_budgets_active      ON budgets(is_active) WHERE is_active = true;
