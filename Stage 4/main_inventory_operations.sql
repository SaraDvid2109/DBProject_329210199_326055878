-- ==========================================
-- Main Program 1: Inventory operations
-- Invokes: fn_restock_low_inventory + proc_sync_delivered_orders
-- Run order: AlterTable.sql → functions/procedures → this file
-- ==========================================

\echo '=== Main 1: Inventory Operations ==='

-- --- Before: sample low-stock count (Nova / Seattle warehouse 16) ---
SELECT COUNT(*) AS low_stock_nova_seattle
FROM product_variants pv
JOIN products p ON pv.p_id = p.p_id
WHERE p.p_brand = 'Nova'
  AND pv.w_id = 16
  AND pv.quantity_on_hand < 40;

-- --- Function: restock low Nova inventory ---
SELECT fn_restock_low_inventory(
    p_threshold   := 40,
    p_add_qty     := 15,
    p_max_updates := 100,
    p_brand       := 'Nova'
) AS variants_restocked;

-- --- Procedure: sync overdue Shipped → Delivered + receive stock ---
DO $$
DECLARE
    v_orders INTEGER := 0;
    v_units  INTEGER := 0;
BEGIN
    CALL proc_sync_delivered_orders(v_orders, v_units);
    RAISE NOTICE 'proc_sync_delivered_orders: orders=%, units received=%', v_orders, v_units;
END;
$$;

-- --- After: replenishment log tail ---
SELECT *
FROM replenishment_log
ORDER BY log_id DESC
LIMIT 10;

-- --- Audit log (trigger fires on UPDATE above) ---
SELECT *
FROM variant_audit_log
ORDER BY audit_id DESC
LIMIT 10;

\echo '=== Main 1 complete ==='
