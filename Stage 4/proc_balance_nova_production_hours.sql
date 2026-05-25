-- ==========================================
-- Procedure 2: proc_balance_nova_production_hours
-- Normalizes WORKS_ON hours for Nova variants using work_time baseline
-- Elements: explicit cursor, RECORD, IF, LOOP, DML, EXCEPTION
-- ==========================================

CREATE OR REPLACE PROCEDURE proc_balance_nova_production_hours(
    IN  p_target_hours_per_variant NUMERIC DEFAULT 8.0,
    INOUT p_rows_adjusted INTEGER DEFAULT 0
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_link        RECORD;
    v_new_hours   NUMERIC(5,2);
    v_nova_cnt    INTEGER;
    v_assign_cur  CURSOR FOR
        SELECT
            w.e_id,
            w.v_id,
            w.hours AS current_hours,
            e.e_name,
            p.p_name,
            v.work_time
        FROM works_on w
        JOIN employee e          ON w.e_id = e.e_id
        JOIN product_variants v  ON w.v_id = v.v_id
        JOIN products p          ON v.p_id = p.p_id
        WHERE p.p_brand = 'Nova';

BEGIN
    IF p_target_hours_per_variant IS NULL OR p_target_hours_per_variant <= 0 THEN
        RAISE EXCEPTION 'p_target_hours_per_variant must be positive';
    END IF;

    SELECT COUNT(*) INTO v_nova_cnt
    FROM works_on w
    JOIN product_variants v ON w.v_id = v.v_id
    JOIN products p ON v.p_id = p.p_id
    WHERE p.p_brand = 'Nova';

    IF v_nova_cnt = 0 THEN
        RAISE NOTICE 'proc_balance_nova_production_hours: no Nova WORKS_ON rows';
        RETURN;
    END IF;

    p_rows_adjusted := 0;

    OPEN v_assign_cur;
    LOOP
        FETCH v_assign_cur INTO v_link;
        EXIT WHEN NOT FOUND;

        IF v_link.work_time IS NOT NULL AND v_link.work_time > 0 THEN
            v_new_hours := ROUND(
                LEAST(p_target_hours_per_variant * (v_link.work_time / 10.0), 40.0),
                2
            );
        ELSE
            v_new_hours := p_target_hours_per_variant;
        END IF;

        IF v_link.current_hours IS DISTINCT FROM v_new_hours THEN
            INSERT INTO production_hours_log (e_id, v_id, old_hours, new_hours)
            VALUES (v_link.e_id, v_link.v_id, v_link.current_hours, v_new_hours);

            UPDATE works_on
            SET hours = v_new_hours
            WHERE e_id = v_link.e_id
              AND v_id = v_link.v_id;

            p_rows_adjusted := p_rows_adjusted + 1;
        END IF;
    END LOOP;
    CLOSE v_assign_cur;

    -- Sync aggregated work_time on variants (implicit cursor aggregate + DML)
    FOR v_link IN
        SELECT v.v_id, SUM(w.hours) AS total_hours
        FROM product_variants v
        JOIN works_on w ON v.v_id = w.v_id
        JOIN products p ON v.p_id = p.p_id
        WHERE p.p_brand = 'Nova'
        GROUP BY v.v_id
    LOOP
        UPDATE product_variants
        SET work_time = ROUND(v_link.total_hours, 2)
        WHERE v_id = v_link.v_id;
    END LOOP;

    RAISE NOTICE 'proc_balance_nova_production_hours: adjusted % assignment(s)', p_rows_adjusted;

EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'proc_balance_nova_production_hours error: %', SQLERRM;
        RAISE;
END;
$$;
