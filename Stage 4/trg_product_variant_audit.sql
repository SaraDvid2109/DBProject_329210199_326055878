-- ==========================================
-- Trigger 1 (UPDATE): trg_audit_variant_stock_change
-- Writes to variant_audit_log when quantity or last_date changes
-- ==========================================

CREATE OR REPLACE FUNCTION trg_audit_variant_stock_change()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_reason VARCHAR(200);
BEGIN
    IF TG_OP <> 'UPDATE' THEN
        RETURN NEW;
    END IF;

    IF NEW.quantity_on_hand IS NOT DISTINCT FROM OLD.quantity_on_hand
       AND NEW.last_date IS NOT DISTINCT FROM OLD.last_date THEN
        RETURN NEW;
    END IF;

    IF NEW.quantity_on_hand < OLD.quantity_on_hand THEN
        v_reason := 'Stock decrease';
    ELSIF NEW.quantity_on_hand > OLD.quantity_on_hand THEN
        v_reason := 'Stock increase';
    ELSE
        v_reason := 'Date-only update';
    END IF;

    INSERT INTO variant_audit_log (
        v_id, old_qty, new_qty, old_date, new_date, change_reason
    ) VALUES (
        OLD.v_id,
        OLD.quantity_on_hand,
        NEW.quantity_on_hand,
        OLD.last_date,
        NEW.last_date,
        v_reason
    );

    RETURN NEW;

EXCEPTION
    WHEN OTHERS THEN
        RAISE WARNING 'Audit trigger failed for v_id=%: %', OLD.v_id, SQLERRM;
        RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_audit_variant_stock_change ON product_variants;

CREATE TRIGGER trg_audit_variant_stock_change
    AFTER UPDATE OF quantity_on_hand, last_date
    ON product_variants
    FOR EACH ROW
    EXECUTE FUNCTION trg_audit_variant_stock_change();
