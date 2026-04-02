-- V7: Contacts table — address book for debt/credit ledger
CREATE TABLE contacts (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID         NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name            VARCHAR(150) NOT NULL,
    email           VARCHAR(255),
    phone           VARCHAR(20),
    notes           TEXT,
    linked_user_id  UUID         REFERENCES users(id) ON DELETE SET NULL,
    created_at      TIMESTAMP    NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMP    NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_contacts_user_id ON contacts(user_id);
CREATE INDEX idx_contacts_linked_user ON contacts(linked_user_id);

-- Prevent duplicate contacts by email per user
CREATE UNIQUE INDEX idx_contacts_user_email
    ON contacts(user_id, email) WHERE email IS NOT NULL;
