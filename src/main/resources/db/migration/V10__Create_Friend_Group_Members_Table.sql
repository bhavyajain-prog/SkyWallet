-- V10: Friend group members
-- A member is either a registered SkyWallet user OR an external contact.
CREATE TABLE friend_group_members (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id        UUID         NOT NULL REFERENCES friend_groups(id) ON DELETE CASCADE,
    user_id         UUID         REFERENCES users(id) ON DELETE CASCADE,
    contact_id      UUID         REFERENCES contacts(id) ON DELETE CASCADE,
    role            VARCHAR(20)  NOT NULL DEFAULT 'MEMBER'
                    CHECK (role IN ('ADMIN', 'MEMBER')),
    joined_at       TIMESTAMP    NOT NULL DEFAULT NOW(),

    -- Must be exactly one: user OR contact, not both, not neither
    CONSTRAINT chk_member_identity CHECK (
        (user_id IS NOT NULL AND contact_id IS NULL) OR
        (user_id IS NULL AND contact_id IS NOT NULL)
    )
);

CREATE INDEX idx_fgm_group_id ON friend_group_members(group_id);
CREATE INDEX idx_fgm_user_id ON friend_group_members(user_id);
CREATE INDEX idx_fgm_contact_id ON friend_group_members(contact_id);

-- Prevent duplicate membership per group
CREATE UNIQUE INDEX idx_fgm_unique_user
    ON friend_group_members(group_id, user_id) WHERE user_id IS NOT NULL;
CREATE UNIQUE INDEX idx_fgm_unique_contact
    ON friend_group_members(group_id, contact_id) WHERE contact_id IS NOT NULL;
