-- ==========================================
-- Main Program 2: Production sync + low-stock report
-- Invokes: fn_get_low_stock_report (REF CURSOR) + proc_balance_nova_production_hours
-- ==========================================

\echo '=== Main 2: Production & Low-Stock Report ==='

BEGIN;

-- --- REF CURSOR function (must FETCH in same transaction) ---
SELECT fn_get_low_stock_report(50, 16);

FETCH ALL FROM low_stock_cur;

-- --- Procedure: balance Nova production hours ---
DO $$
DECLARE
    v_adjusted INTEGER := 0;
BEGIN
    CALL proc_balance_nova_production_hours(8.0, v_adjusted);
    RAISE NOTICE 'Nova hours adjusted: %', v_adjusted;
END;
$$;

COMMIT;

-- --- Production hours log ---
SELECT *
FROM production_hours_log
ORDER BY log_id DESC
LIMIT 10;

-- --- WORKS_ON sample after balance ---
SELECT e.e_name, p.p_name, v.v_color, w.hours, v.work_time
FROM works_on w
JOIN employee e ON w.e_id = e.e_id
JOIN product_variants v ON w.v_id = v.v_id
JOIN products p ON v.p_id = p.p_id
WHERE p.p_brand = 'Nova'
ORDER BY w.hours DESC
LIMIT 10;

-- --- Trigger test: invalid status transition (should raise exception) ---
-- Uncomment to demonstrate exception in report:
/*
UPDATE stock_orders
SET order_status = 'Delivered'
WHERE order_id = (
    SELECT order_id FROM stock_orders WHERE order_status = 'Pending' LIMIT 1
);
*/

\echo '=== Main 2 complete ==='
