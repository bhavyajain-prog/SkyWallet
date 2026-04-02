-- V8: Ledger entries — debt/credit logbook
-- DEBT   = I owe them (to be given)
-- CREDIT = They owe me (to be received)
CREATE TABLE ledger_entries (
    id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id           UUID           NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    contact_id        UUID           NOT NULL REFERENCES contacts(id) ON DELETE CASCADE,
    type              VARCHAR(10)    NOT NULL CHECK (type IN ('DEBT', 'CREDIT')),
    amount            DECIMAL(15, 2) NOT NULL CHECK (amount > 0),
    currency          VARCHAR(3)     NOT NULL DEFAULT 'USD',
    description       VARCHAR(255),
    due_date          DATE,
    is_settled        BOOLEAN        NOT NULL DEFAULT false,
    settled_at        TIMESTAMP,
    group_expense_id  UUID,          -- FK added after group_expenses table exists
    created_at        TIMESTAMP      NOT NULL DEFAULT NOW(),
    updated_at        TIMESTAMP      NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_ledger_user_id ON ledger_entries(user_id);
CREATE INDEX idx_ledger_contact_id ON ledger_entries(contact_id);
CREATE INDEX idx_ledger_type ON ledger_entries(type);
CREATE INDEX idx_ledger_settled ON ledger_entries(is_settled);

-- Fast lookup: all unsettled entries for a user
CREATE INDEX idx_ledger_user_unsettled
    ON ledger_entries(user_id) WHERE is_settled = false;
