-- V13: Updated triggers for partition-aware wallet balance
-- Automatically adjusts wallet partition balance when transactions are inserted or deleted.
-- Also propagates to update the account's computed balance view.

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
            -- Check allocation mode before allowing expense
            DECLARE
                wallet_record RECORD;
            BEGIN
                SELECT allocation_mode, allocated_amount, balance
                INTO wallet_record
                FROM wallets WHERE id = NEW.wallet_id;

                IF wallet_record.allocation_mode = 'HARD'
                   AND wallet_record.allocated_amount > 0
                   AND (wallet_record.balance - NEW.amount) < 0 THEN
                    RAISE EXCEPTION 'Transaction exceeds wallet partition allocation (HARD limit). Available: %, Requested: %',
                        wallet_record.balance, NEW.amount;
                END IF;
            END;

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
