-- ==========================================
-- Function 1: fn_get_low_stock_report
-- Returns REFCURSOR of variants below threshold (integrated schema)
-- Elements: REF CURSOR, explicit cursor, RECORD, IF, EXCEPTION
-- ==========================================

CREATE OR REPLACE FUNCTION fn_get_low_stock_report(
    p_threshold NUMERIC DEFAULT 50,
    p_w_id      NUMERIC DEFAULT NULL
)
RETURNS REFCURSOR
LANGUAGE plpgsql
AS $$
DECLARE
    v_result     REFCURSOR := 'low_stock_cur';
    v_wh         RECORD;
    v_variant    RECORD;
    v_match_cnt  INTEGER := 0;
    low_stock_cur CURSOR (thresh NUMERIC, wh NUMERIC) FOR
        SELECT
            pv.v_id,
            p.p_name,
            p.p_brand,
            pv.v_color,
            pv.v_size,
            pv.quantity_on_hand,
            w.w_id,
            w.w_location,
            w.manager_name,
            pv.work_time
        FROM product_variants pv
        JOIN products p   ON pv.p_id = p.p_id
        JOIN warehouses w ON pv.w_id = w.w_id
        WHERE pv.quantity_on_hand < thresh
          AND (wh IS NULL OR pv.w_id = wh)  /* warehouse filter */
        ORDER BY pv.quantity_on_hand ASC, pv.v_id;
BEGIN
    IF p_threshold IS NULL OR p_threshold < 0 THEN
        RAISE EXCEPTION 'Invalid threshold %: must be >= 0', p_threshold
            USING ERRCODE = '22023';
    END IF;

    IF p_w_id IS NOT NULL THEN
        SELECT w_id, w_location, manager_name
        INTO v_wh
        FROM warehouses
        WHERE w_id = p_w_id;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'Warehouse w_id=% does not exist', p_w_id
                USING ERRCODE = '23503';
        END IF;
        RAISE NOTICE 'Filtering low stock for warehouse % (%)', v_wh.w_id, v_wh.w_location;
    END IF;

    -- Explicit cursor: count matches before opening ref cursor
    OPEN low_stock_cur(thresh := p_threshold, wh := p_w_id);
    LOOP
        FETCH low_stock_cur INTO v_variant;
        EXIT WHEN NOT FOUND;
        v_match_cnt := v_match_cnt + 1;
    END LOOP;
    CLOSE low_stock_cur;

    OPEN v_result FOR
        SELECT
            pv.v_id,
            p.p_name,
            p.p_brand,
            pv.v_color,
            pv.v_size,
            pv.quantity_on_hand,
            w.w_id,
            w.w_location,
            w.manager_name,
            COALESCE(
                (SELECT SUM(r.amount)
                 FROM required r
                 WHERE r.v_id = pv.v_id),
                0
            ) AS total_material_required
        FROM product_variants pv
        JOIN products p   ON pv.p_id = p.p_id
        JOIN warehouses w ON pv.w_id = w.w_id
        WHERE pv.quantity_on_hand < p_threshold
          AND (p_w_id IS NULL OR pv.w_id = p_w_id)
        ORDER BY pv.quantity_on_hand ASC;

    RAISE NOTICE 'fn_get_low_stock_report: % row(s) below threshold %', v_match_cnt, p_threshold;
    RETURN v_result;

EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'fn_get_low_stock_report failed: %', SQLERRM;
        RAISE;
END;
$$;
