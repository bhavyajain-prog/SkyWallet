-- V9: Friend groups — Splitwise-style shared expense groups
CREATE TABLE friend_groups (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name            VARCHAR(100) NOT NULL,
    description     VARCHAR(255),
    icon            VARCHAR(50),
    color           VARCHAR(7),
    created_by      UUID         NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    currency        VARCHAR(3)   NOT NULL DEFAULT 'USD',
    created_at      TIMESTAMP    NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMP    NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_friend_groups_created_by ON friend_groups(created_by);
