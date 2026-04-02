-- V11: Group expenses — a shared expense within a friend group
CREATE TABLE group_expenses (
    id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id          UUID           NOT NULL REFERENCES friend_groups(id) ON DELETE CASCADE,
    paid_by_member_id UUID           NOT NULL REFERENCES friend_group_members(id) ON DELETE CASCADE,
    description       VARCHAR(255)   NOT NULL,
    total_amount      DECIMAL(15, 2) NOT NULL CHECK (total_amount > 0),
    currency          VARCHAR(3)     NOT NULL DEFAULT 'USD',
    split_strategy    VARCHAR(20)    NOT NULL DEFAULT 'EQUAL'
                      CHECK (split_strategy IN ('EQUAL', 'EXACT', 'PERCENTAGE')),
    expense_date      TIMESTAMP      NOT NULL DEFAULT NOW(),
    created_at        TIMESTAMP      NOT NULL DEFAULT NOW(),
    updated_at        TIMESTAMP      NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_group_expenses_group ON group_expenses(group_id);
CREATE INDEX idx_group_expenses_paid_by ON group_expenses(paid_by_member_id);
