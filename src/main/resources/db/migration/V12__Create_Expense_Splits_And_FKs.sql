-- V12: Expense splits — each member's share of a group expense
CREATE TABLE expense_splits (
    id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    group_expense_id  UUID           NOT NULL REFERENCES group_expenses(id) ON DELETE CASCADE,
    member_id         UUID           NOT NULL REFERENCES friend_group_members(id) ON DELETE CASCADE,
    owed_amount       DECIMAL(15, 2) NOT NULL CHECK (owed_amount >= 0),
    is_settled        BOOLEAN        NOT NULL DEFAULT false,
    settled_at        TIMESTAMP,
    created_at        TIMESTAMP      NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_expense_splits_expense ON expense_splits(group_expense_id);
CREATE INDEX idx_expense_splits_member ON expense_splits(member_id);

-- Now add the deferred FK from ledger_entries → group_expenses
ALTER TABLE ledger_entries ADD CONSTRAINT fk_ledger_group_expense
    FOREIGN KEY (group_expense_id) REFERENCES group_expenses(id) ON DELETE SET NULL;

CREATE INDEX idx_ledger_group_expense ON ledger_entries(group_expense_id);
