-- ==========================================
-- Function 2: fn_restock_low_inventory
-- Restocks variants below threshold; logs each change
-- Elements: implicit FOR cursor, RECORD, IF, LOOP, DML, EXCEPTION
-- ==========================================

CREATE OR REPLACE FUNCTION fn_restock_low_inventory(
    p_threshold   NUMERIC,
    p_add_qty     NUMERIC,
    p_max_updates INTEGER DEFAULT 200,
    p_brand       VARCHAR DEFAULT NULL
)
RETURNS INTEGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_updated     INTEGER := 0;
    v_row         RECORD;
    v_new_qty     NUMERIC(5);
    v_before      NUMERIC(5);
BEGIN
    IF p_threshold IS NULL OR p_threshold < 0 THEN
        RAISE EXCEPTION 'p_threshold must be >= 0';
    END IF;

    IF p_add_qty IS NULL OR p_add_qty <= 0 THEN
        RAISE EXCEPTION 'p_add_qty must be positive, got %', p_add_qty;
    END IF;

    IF p_max_updates IS NULL OR p_max_updates <= 0 THEN
        RAISE EXCEPTION 'p_max_updates must be positive';
    END IF;

    -- Implicit cursor (FOR ... IN SELECT)
    FOR v_row IN
        SELECT
            pv.v_id,
            pv.quantity_on_hand,
            p.p_brand,
            p.p_name
        FROM product_variants pv
        JOIN products p ON pv.p_id = p.p_id
        WHERE pv.quantity_on_hand < p_threshold
          AND (fn_restock_low_inventory.p_brand IS NULL OR p.p_brand = fn_restock_low_inventory.p_brand)
        ORDER BY pv.quantity_on_hand ASC, pv.v_id
        LIMIT p_max_updates
    LOOP
        v_before  := v_row.quantity_on_hand;
        v_new_qty := LEAST(v_before + p_add_qty, 99999);

        UPDATE product_variants
        SET quantity_on_hand = v_new_qty,
            last_date        = CURRENT_DATE
        WHERE v_id = v_row.v_id;

        INSERT INTO replenishment_log (v_id, qty_before, qty_added, qty_after)
        VALUES (v_row.v_id, v_before, p_add_qty, v_new_qty);

        v_updated := v_updated + 1;

        IF v_updated % 25 = 0 THEN
            RAISE NOTICE 'Restocked % variants so far...', v_updated;
        END IF;
    END LOOP;

    IF v_updated = 0 THEN
        RAISE NOTICE 'No variants found below % for brand filter %', p_threshold, COALESCE(p_brand, 'ALL');
    ELSE
        RAISE NOTICE 'fn_restock_low_inventory: updated % variant(s)', v_updated;
    END IF;

    RETURN v_updated;

EXCEPTION
    WHEN unique_violation THEN
        RAISE EXCEPTION 'Replenishment log conflict: %', SQLERRM;
    WHEN OTHERS THEN
        RAISE NOTICE 'fn_restock_low_inventory aborted after % updates: %', v_updated, SQLERRM;
        RAISE;
END;
$$;
