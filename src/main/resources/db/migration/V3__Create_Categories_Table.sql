-- V3: Categories table (system + user custom categories)
CREATE TABLE categories (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID REFERENCES users(id) ON DELETE CASCADE,
    name            VARCHAR(100) NOT NULL,
    type            VARCHAR(20)  NOT NULL CHECK (type IN ('INCOME', 'EXPENSE')),
    icon            VARCHAR(50),
    color           VARCHAR(7),
    parent_id       UUID REFERENCES categories(id) ON DELETE SET NULL,
    is_system       BOOLEAN      NOT NULL DEFAULT false,
    created_at      TIMESTAMP    NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMP    NOT NULL DEFAULT NOW(),

    -- System categories have no owner; user categories require an owner
    CONSTRAINT chk_category_owner CHECK (
        (is_system = true AND user_id IS NULL) OR
        (is_system = false AND user_id IS NOT NULL)
    )
);

-- Indexes
CREATE INDEX idx_categories_user_id   ON categories(user_id);
CREATE INDEX idx_categories_type      ON categories(type);
CREATE INDEX idx_categories_parent_id ON categories(parent_id);
