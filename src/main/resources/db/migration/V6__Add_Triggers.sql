-- V6: Auto-update wallet balance trigger
-- Automatically adjusts wallet balance when transactions are inserted or deleted.

CREATE OR REPLACE FUNCTION update_wallet_balance()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        IF NEW.type = 'INCOME' THEN
            UPDATE wallets
            SET balance = balance + NEW.amount,
                updated_at = NOW()
            WHERE id = NEW.wallet_id;
        ELSIF NEW.type = 'EXPENSE' THEN
            UPDATE wallets
            SET balance = balance - NEW.amount,
                updated_at = NOW()
            WHERE id = NEW.wallet_id;
        END IF;
    ELSIF TG_OP = 'DELETE' THEN
        IF OLD.type = 'INCOME' THEN
            UPDATE wallets
            SET balance = balance - OLD.amount,
                updated_at = NOW()
            WHERE id = OLD.wallet_id;
        ELSIF OLD.type = 'EXPENSE' THEN
            UPDATE wallets
            SET balance = balance + OLD.amount,
                updated_at = NOW()
            WHERE id = OLD.wallet_id;
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_update_wallet_balance
    AFTER INSERT OR DELETE ON transactions
    FOR EACH ROW EXECUTE FUNCTION update_wallet_balance();
