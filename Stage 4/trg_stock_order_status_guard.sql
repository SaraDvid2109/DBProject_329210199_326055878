-- ==========================================
-- Trigger 2 (INSERT + UPDATE): trg_guard_stock_order_status
-- Blocks invalid status transitions; auto-fills expected_delivery if missing
-- ==========================================

CREATE OR REPLACE FUNCTION trg_guard_stock_order_status()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        IF NEW.order_status IS NULL THEN
            NEW.order_status := 'Pending';
        END IF;

        IF NEW.expected_delivery IS NULL THEN
            NEW.expected_delivery := NEW.order_date + INTERVAL '14 days';
        END IF;

        IF NEW.expected_delivery < NEW.order_date THEN
            RAISE EXCEPTION 'expected_delivery (%) cannot be before order_date (%)',
                NEW.expected_delivery, NEW.order_date
                USING ERRCODE = '23514';
        END IF;

        RETURN NEW;
    END IF;

    IF TG_OP = 'UPDATE' THEN
        IF OLD.order_status = 'Delivered' AND NEW.order_status <> 'Delivered' THEN
            RAISE EXCEPTION 'Cannot change status from Delivered back to %', NEW.order_status
                USING ERRCODE = '23514';
        END IF;

        IF OLD.order_status = 'Pending' AND NEW.order_status = 'Delivered' THEN
            RAISE EXCEPTION 'Order % must be Shipped before Delivered', NEW.order_id
                USING ERRCODE = '23514';
        END IF;

        IF NEW.order_status = 'Delivered' AND NEW.expected_delivery > CURRENT_DATE THEN
            RAISE WARNING 'Order % marked Delivered before expected_delivery (%)',
                NEW.order_id, NEW.expected_delivery;
        END IF;

        RETURN NEW;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_guard_stock_order_status ON stock_orders;

CREATE TRIGGER trg_guard_stock_order_status
    BEFORE INSERT OR UPDATE OF order_status, expected_delivery, order_date
    ON stock_orders
    FOR EACH ROW
    EXECUTE FUNCTION trg_guard_stock_order_status();
