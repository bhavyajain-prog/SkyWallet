-- SkyWallet Database Schema
-- Version: 1.0.0
-- Description: Complete production-ready schema for SkyWallet expense management app

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================
-- ENUM TYPES
-- ============================================

-- User role enum
CREATE TYPE user_role AS ENUM ('user', 'admin', 'super_admin');

-- User status enum
CREATE TYPE user_status AS ENUM ('active', 'inactive', 'suspended', 'pending_verification');

-- Wallet type enum
CREATE TYPE wallet_type AS ENUM ('personal', 'shared', 'savings', 'business');

-- Transaction type enum
CREATE TYPE transaction_type AS ENUM ('income', 'expense', 'transfer');

-- Transaction status enum
CREATE TYPE transaction_status AS ENUM ('pending', 'completed', 'cancelled', 'failed');

-- Recurrence frequency enum
CREATE TYPE recurrence_frequency AS ENUM ('daily', 'weekly', 'biweekly', 'monthly', 'quarterly', 'yearly');

-- Budget period enum
CREATE TYPE budget_period AS ENUM ('daily', 'weekly', 'monthly', 'quarterly', 'yearly');

-- Notification type enum
CREATE TYPE notification_type AS ENUM ('alert', 'reminder', 'info', 'warning', 'success');

-- Notification status enum
CREATE TYPE notification_status AS ENUM ('unread', 'read', 'archived');

-- ============================================
-- TABLES
-- ============================================

-- Users table
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100),
    avatar_url VARCHAR(500),
    phone VARCHAR(20),
    role user_role NOT NULL DEFAULT 'user',
    status user_status NOT NULL DEFAULT 'pending_verification',
    email_verified BOOLEAN NOT NULL DEFAULT FALSE,
    email_verified_at TIMESTAMP WITH TIME ZONE,
    last_login_at TIMESTAMP WITH TIME ZONE,
    preferred_currency VARCHAR(3) NOT NULL DEFAULT 'USD',
    timezone VARCHAR(50) NOT NULL DEFAULT 'UTC',
    locale VARCHAR(10) NOT NULL DEFAULT 'en-US',
    settings JSONB DEFAULT '{}',
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- User sessions table (for refresh tokens)
CREATE TABLE user_sessions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    refresh_token_hash VARCHAR(255) NOT NULL,
    device_info JSONB,
    ip_address INET,
    expires_at TIMESTAMP WITH TIME ZONE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    revoked_at TIMESTAMP WITH TIME ZONE
);

-- Categories table
CREATE TABLE categories (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    description VARCHAR(255),
    icon VARCHAR(50),
    color VARCHAR(7),
    parent_id UUID REFERENCES categories(id) ON DELETE SET NULL,
    is_system BOOLEAN NOT NULL DEFAULT FALSE,
    transaction_type transaction_type,
    sort_order INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE,
    UNIQUE(user_id, name, parent_id)
);

-- Wallets table
CREATE TABLE wallets (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    description VARCHAR(255),
    type wallet_type NOT NULL DEFAULT 'personal',
    currency VARCHAR(3) NOT NULL DEFAULT 'USD',
    balance DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
    initial_balance DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
    icon VARCHAR(50),
    color VARCHAR(7),
    is_default BOOLEAN NOT NULL DEFAULT FALSE,
    is_archived BOOLEAN NOT NULL DEFAULT FALSE,
    exclude_from_stats BOOLEAN NOT NULL DEFAULT FALSE,
    sort_order INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- Wallet members (for shared wallets)
CREATE TABLE wallet_members (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    wallet_id UUID NOT NULL REFERENCES wallets(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    role VARCHAR(20) NOT NULL DEFAULT 'viewer',
    can_add_transactions BOOLEAN NOT NULL DEFAULT FALSE,
    can_edit_transactions BOOLEAN NOT NULL DEFAULT FALSE,
    can_delete_transactions BOOLEAN NOT NULL DEFAULT FALSE,
    invited_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    accepted_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    UNIQUE(wallet_id, user_id)
);

-- Tags table
CREATE TABLE tags (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(50) NOT NULL,
    color VARCHAR(7),
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    UNIQUE(user_id, name)
);

-- Transactions table
CREATE TABLE transactions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    wallet_id UUID NOT NULL REFERENCES wallets(id) ON DELETE CASCADE,
    category_id UUID REFERENCES categories(id) ON DELETE SET NULL,
    type transaction_type NOT NULL,
    status transaction_status NOT NULL DEFAULT 'completed',
    amount DECIMAL(15, 2) NOT NULL,
    currency VARCHAR(3) NOT NULL,
    exchange_rate DECIMAL(10, 6) DEFAULT 1.000000,
    description VARCHAR(255),
    notes TEXT,
    transaction_date TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    reference_number VARCHAR(100),
    location VARCHAR(255),
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    is_recurring BOOLEAN NOT NULL DEFAULT FALSE,
    recurring_transaction_id UUID,
    transfer_wallet_id UUID REFERENCES wallets(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- Transaction tags junction table
CREATE TABLE transaction_tags (
    transaction_id UUID NOT NULL REFERENCES transactions(id) ON DELETE CASCADE,
    tag_id UUID NOT NULL REFERENCES tags(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    PRIMARY KEY (transaction_id, tag_id)
);

-- Recurring transactions table
CREATE TABLE recurring_transactions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    wallet_id UUID NOT NULL REFERENCES wallets(id) ON DELETE CASCADE,
    category_id UUID REFERENCES categories(id) ON DELETE SET NULL,
    type transaction_type NOT NULL,
    amount DECIMAL(15, 2) NOT NULL,
    currency VARCHAR(3) NOT NULL,
    description VARCHAR(255),
    notes TEXT,
    frequency recurrence_frequency NOT NULL,
    interval_value INTEGER NOT NULL DEFAULT 1,
    start_date DATE NOT NULL,
    end_date DATE,
    next_occurrence_date DATE NOT NULL,
    last_occurrence_date DATE,
    occurrences_count INTEGER NOT NULL DEFAULT 0,
    max_occurrences INTEGER,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- Budgets table
CREATE TABLE budgets (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    category_id UUID REFERENCES categories(id) ON DELETE CASCADE,
    wallet_id UUID REFERENCES wallets(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    amount DECIMAL(15, 2) NOT NULL,
    spent_amount DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
    currency VARCHAR(3) NOT NULL,
    period budget_period NOT NULL DEFAULT 'monthly',
    start_date DATE NOT NULL,
    end_date DATE,
    rollover_enabled BOOLEAN NOT NULL DEFAULT FALSE,
    alert_threshold INTEGER NOT NULL DEFAULT 80,
    alert_enabled BOOLEAN NOT NULL DEFAULT TRUE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- Receipts table
CREATE TABLE receipts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    transaction_id UUID REFERENCES transactions(id) ON DELETE SET NULL,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    file_name VARCHAR(255) NOT NULL,
    file_path VARCHAR(500) NOT NULL,
    file_size INTEGER NOT NULL,
    mime_type VARCHAR(100) NOT NULL,
    thumbnail_path VARCHAR(500),
    ocr_text TEXT,
    ocr_data JSONB,
    ocr_processed BOOLEAN NOT NULL DEFAULT FALSE,
    ocr_processed_at TIMESTAMP WITH TIME ZONE,
    merchant_name VARCHAR(255),
    receipt_date DATE,
    total_amount DECIMAL(15, 2),
    currency VARCHAR(3),
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- Notifications table
CREATE TABLE notifications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    type notification_type NOT NULL DEFAULT 'info',
    status notification_status NOT NULL DEFAULT 'unread',
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    data JSONB,
    action_url VARCHAR(500),
    read_at TIMESTAMP WITH TIME ZONE,
    expires_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

-- User notification preferences
CREATE TABLE notification_preferences (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE UNIQUE,
    email_enabled BOOLEAN NOT NULL DEFAULT TRUE,
    push_enabled BOOLEAN NOT NULL DEFAULT TRUE,
    budget_alerts BOOLEAN NOT NULL DEFAULT TRUE,
    bill_reminders BOOLEAN NOT NULL DEFAULT TRUE,
    weekly_summary BOOLEAN NOT NULL DEFAULT TRUE,
    monthly_report BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

-- ============================================
-- INDEXES
-- ============================================

-- Users indexes
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_status ON users(status);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_deleted_at ON users(deleted_at) WHERE deleted_at IS NULL;

-- User sessions indexes
CREATE INDEX idx_user_sessions_user_id ON user_sessions(user_id);
CREATE INDEX idx_user_sessions_expires_at ON user_sessions(expires_at);
CREATE INDEX idx_user_sessions_refresh_token ON user_sessions(refresh_token_hash);

-- Categories indexes
CREATE INDEX idx_categories_user_id ON categories(user_id);
CREATE INDEX idx_categories_parent_id ON categories(parent_id);
CREATE INDEX idx_categories_is_system ON categories(is_system);
CREATE INDEX idx_categories_transaction_type ON categories(transaction_type);
CREATE INDEX idx_categories_deleted_at ON categories(deleted_at) WHERE deleted_at IS NULL;

-- Wallets indexes
CREATE INDEX idx_wallets_user_id ON wallets(user_id);
CREATE INDEX idx_wallets_type ON wallets(type);
CREATE INDEX idx_wallets_is_archived ON wallets(is_archived);
CREATE INDEX idx_wallets_deleted_at ON wallets(deleted_at) WHERE deleted_at IS NULL;

-- Wallet members indexes
CREATE INDEX idx_wallet_members_wallet_id ON wallet_members(wallet_id);
CREATE INDEX idx_wallet_members_user_id ON wallet_members(user_id);

-- Tags indexes
CREATE INDEX idx_tags_user_id ON tags(user_id);

-- Transactions indexes
CREATE INDEX idx_transactions_user_id ON transactions(user_id);
CREATE INDEX idx_transactions_wallet_id ON transactions(wallet_id);
CREATE INDEX idx_transactions_category_id ON transactions(category_id);
CREATE INDEX idx_transactions_type ON transactions(type);
CREATE INDEX idx_transactions_status ON transactions(status);
CREATE INDEX idx_transactions_transaction_date ON transactions(transaction_date);
CREATE INDEX idx_transactions_is_recurring ON transactions(is_recurring);
CREATE INDEX idx_transactions_deleted_at ON transactions(deleted_at) WHERE deleted_at IS NULL;
-- Composite index for common queries
CREATE INDEX idx_transactions_user_wallet_date ON transactions(user_id, wallet_id, transaction_date DESC);
CREATE INDEX idx_transactions_user_category_date ON transactions(user_id, category_id, transaction_date DESC);

-- Recurring transactions indexes
CREATE INDEX idx_recurring_transactions_user_id ON recurring_transactions(user_id);
CREATE INDEX idx_recurring_transactions_wallet_id ON recurring_transactions(wallet_id);
CREATE INDEX idx_recurring_transactions_next_occurrence ON recurring_transactions(next_occurrence_date);
CREATE INDEX idx_recurring_transactions_is_active ON recurring_transactions(is_active);

-- Budgets indexes
CREATE INDEX idx_budgets_user_id ON budgets(user_id);
CREATE INDEX idx_budgets_category_id ON budgets(category_id);
CREATE INDEX idx_budgets_wallet_id ON budgets(wallet_id);
CREATE INDEX idx_budgets_period ON budgets(period);
CREATE INDEX idx_budgets_is_active ON budgets(is_active);
CREATE INDEX idx_budgets_deleted_at ON budgets(deleted_at) WHERE deleted_at IS NULL;

-- Receipts indexes
CREATE INDEX idx_receipts_user_id ON receipts(user_id);
CREATE INDEX idx_receipts_transaction_id ON receipts(transaction_id);
CREATE INDEX idx_receipts_ocr_processed ON receipts(ocr_processed);
CREATE INDEX idx_receipts_deleted_at ON receipts(deleted_at) WHERE deleted_at IS NULL;

-- Notifications indexes
CREATE INDEX idx_notifications_user_id ON notifications(user_id);
CREATE INDEX idx_notifications_status ON notifications(status);
CREATE INDEX idx_notifications_type ON notifications(type);
CREATE INDEX idx_notifications_created_at ON notifications(created_at DESC);
CREATE INDEX idx_notifications_user_unread ON notifications(user_id, status) WHERE status = 'unread';

-- ============================================
-- TRIGGERS
-- ============================================

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Apply updated_at trigger to all relevant tables
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_categories_updated_at BEFORE UPDATE ON categories
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_wallets_updated_at BEFORE UPDATE ON wallets
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_tags_updated_at BEFORE UPDATE ON tags
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_transactions_updated_at BEFORE UPDATE ON transactions
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_recurring_transactions_updated_at BEFORE UPDATE ON recurring_transactions
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_budgets_updated_at BEFORE UPDATE ON budgets
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_receipts_updated_at BEFORE UPDATE ON receipts
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_notification_preferences_updated_at BEFORE UPDATE ON notification_preferences
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Function to update wallet balance on transaction changes
CREATE OR REPLACE FUNCTION update_wallet_balance()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        IF NEW.status = 'completed' AND NEW.deleted_at IS NULL THEN
            IF NEW.type = 'income' THEN
                UPDATE wallets SET balance = balance + NEW.amount WHERE id = NEW.wallet_id;
            ELSIF NEW.type = 'expense' THEN
                UPDATE wallets SET balance = balance - NEW.amount WHERE id = NEW.wallet_id;
            ELSIF NEW.type = 'transfer' THEN
                UPDATE wallets SET balance = balance - NEW.amount WHERE id = NEW.wallet_id;
                IF NEW.transfer_wallet_id IS NOT NULL THEN
                    UPDATE wallets SET balance = balance + NEW.amount WHERE id = NEW.transfer_wallet_id;
                END IF;
            END IF;
        END IF;
        RETURN NEW;
    ELSIF TG_OP = 'UPDATE' THEN
        -- Reverse old transaction
        IF OLD.status = 'completed' AND OLD.deleted_at IS NULL THEN
            IF OLD.type = 'income' THEN
                UPDATE wallets SET balance = balance - OLD.amount WHERE id = OLD.wallet_id;
            ELSIF OLD.type = 'expense' THEN
                UPDATE wallets SET balance = balance + OLD.amount WHERE id = OLD.wallet_id;
            ELSIF OLD.type = 'transfer' THEN
                UPDATE wallets SET balance = balance + OLD.amount WHERE id = OLD.wallet_id;
                IF OLD.transfer_wallet_id IS NOT NULL THEN
                    UPDATE wallets SET balance = balance - OLD.amount WHERE id = OLD.transfer_wallet_id;
                END IF;
            END IF;
        END IF;
        -- Apply new transaction
        IF NEW.status = 'completed' AND NEW.deleted_at IS NULL THEN
            IF NEW.type = 'income' THEN
                UPDATE wallets SET balance = balance + NEW.amount WHERE id = NEW.wallet_id;
            ELSIF NEW.type = 'expense' THEN
                UPDATE wallets SET balance = balance - NEW.amount WHERE id = NEW.wallet_id;
            ELSIF NEW.type = 'transfer' THEN
                UPDATE wallets SET balance = balance - NEW.amount WHERE id = NEW.wallet_id;
                IF NEW.transfer_wallet_id IS NOT NULL THEN
                    UPDATE wallets SET balance = balance + NEW.amount WHERE id = NEW.transfer_wallet_id;
                END IF;
            END IF;
        END IF;
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        IF OLD.status = 'completed' AND OLD.deleted_at IS NULL THEN
            IF OLD.type = 'income' THEN
                UPDATE wallets SET balance = balance - OLD.amount WHERE id = OLD.wallet_id;
            ELSIF OLD.type = 'expense' THEN
                UPDATE wallets SET balance = balance + OLD.amount WHERE id = OLD.wallet_id;
            ELSIF OLD.type = 'transfer' THEN
                UPDATE wallets SET balance = balance + OLD.amount WHERE id = OLD.wallet_id;
                IF OLD.transfer_wallet_id IS NOT NULL THEN
                    UPDATE wallets SET balance = balance - OLD.amount WHERE id = OLD.transfer_wallet_id;
                END IF;
            END IF;
        END IF;
        RETURN OLD;
    END IF;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_wallet_balance
    AFTER INSERT OR UPDATE OR DELETE ON transactions
    FOR EACH ROW EXECUTE FUNCTION update_wallet_balance();

-- Function to update budget spent amount
CREATE OR REPLACE FUNCTION update_budget_spent_amount()
RETURNS TRIGGER AS $$
DECLARE
    budget_record RECORD;
BEGIN
    -- Only process expense transactions
    IF NEW.type != 'expense' THEN
        RETURN NEW;
    END IF;

    -- Find matching active budgets
    FOR budget_record IN
        SELECT id, start_date, end_date FROM budgets
        WHERE user_id = NEW.user_id
        AND is_active = TRUE
        AND deleted_at IS NULL
        AND (category_id = NEW.category_id OR category_id IS NULL)
        AND (wallet_id = NEW.wallet_id OR wallet_id IS NULL)
        AND NEW.transaction_date::date >= start_date
        AND (end_date IS NULL OR NEW.transaction_date::date <= end_date)
    LOOP
        IF TG_OP = 'INSERT' AND NEW.status = 'completed' THEN
            UPDATE budgets SET spent_amount = spent_amount + NEW.amount WHERE id = budget_record.id;
        ELSIF TG_OP = 'UPDATE' THEN
            IF OLD.status = 'completed' THEN
                UPDATE budgets SET spent_amount = spent_amount - OLD.amount WHERE id = budget_record.id;
            END IF;
            IF NEW.status = 'completed' THEN
                UPDATE budgets SET spent_amount = spent_amount + NEW.amount WHERE id = budget_record.id;
            END IF;
        END IF;
    END LOOP;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_budget_spent
    AFTER INSERT OR UPDATE ON transactions
    FOR EACH ROW EXECUTE FUNCTION update_budget_spent_amount();

-- ============================================
-- SEED DATA (System Categories)
-- ============================================

-- Insert system categories (no user_id means they're system-wide)
INSERT INTO categories (name, icon, color, is_system, transaction_type, sort_order) VALUES
-- Income categories
('Salary', 'wallet', '#4CAF50', TRUE, 'income', 1),
('Freelance', 'briefcase', '#8BC34A', TRUE, 'income', 2),
('Investment', 'trending-up', '#00BCD4', TRUE, 'income', 3),
('Gift', 'gift', '#E91E63', TRUE, 'income', 4),
('Other Income', 'plus-circle', '#9E9E9E', TRUE, 'income', 5),

-- Expense categories
('Food & Dining', 'utensils', '#FF5722', TRUE, 'expense', 1),
('Transportation', 'car', '#3F51B5', TRUE, 'expense', 2),
('Shopping', 'shopping-bag', '#9C27B0', TRUE, 'expense', 3),
('Entertainment', 'film', '#673AB7', TRUE, 'expense', 4),
('Bills & Utilities', 'zap', '#FF9800', TRUE, 'expense', 5),
('Healthcare', 'heart', '#F44336', TRUE, 'expense', 6),
('Education', 'book', '#2196F3', TRUE, 'expense', 7),
('Personal Care', 'user', '#00BCD4', TRUE, 'expense', 8),
('Home', 'home', '#795548', TRUE, 'expense', 9),
('Travel', 'map-pin', '#4CAF50', TRUE, 'expense', 10),
('Subscriptions', 'repeat', '#607D8B', TRUE, 'expense', 11),
('Other Expense', 'more-horizontal', '#9E9E9E', TRUE, 'expense', 12);

-- ============================================
-- COMMENTS
-- ============================================

COMMENT ON TABLE users IS 'User accounts and authentication data';
COMMENT ON TABLE user_sessions IS 'Active user sessions for JWT refresh tokens';
COMMENT ON TABLE categories IS 'Transaction categories (system-wide and user-defined)';
COMMENT ON TABLE wallets IS 'User wallets/accounts for managing money';
COMMENT ON TABLE wallet_members IS 'Members of shared wallets with their permissions';
COMMENT ON TABLE tags IS 'User-defined tags for flexible transaction labeling';
COMMENT ON TABLE transactions IS 'Financial transactions (income, expense, transfers)';
COMMENT ON TABLE transaction_tags IS 'Many-to-many relationship between transactions and tags';
COMMENT ON TABLE recurring_transactions IS 'Templates for automatically recurring transactions';
COMMENT ON TABLE budgets IS 'Budget allocations for categories or wallets';
COMMENT ON TABLE receipts IS 'Receipt images and OCR extracted data';
COMMENT ON TABLE notifications IS 'User notifications and alerts';
COMMENT ON TABLE notification_preferences IS 'User preferences for notification settings';
