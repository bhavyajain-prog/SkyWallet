-- V15: Add username and phone columns to users table
ALTER TABLE users ADD COLUMN username VARCHAR(50) NOT NULL DEFAULT '';
ALTER TABLE users ADD COLUMN phone VARCHAR(20);

-- Backfill username from email prefix for any existing rows
UPDATE users SET username = split_part(email, '@', 1) WHERE username = '';

-- Now add uniqueness constraint
CREATE UNIQUE INDEX idx_users_username ON users(username);
