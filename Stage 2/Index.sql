-- ============================================================
-- ClothoHub - Index.sql
-- Stage 2 | Adding 3 Indexes + Performance Timing Tests
-- ============================================================
-- לפני הוספת כל אינדקס: מודדים זמן ריצה של שאילתא רלוונטית
-- לאחר הוספת האינדקס: מריצים את אותה השאילתא ומשווים זמנים
-- ============================================================

-- ============================================================
-- Enable query timing (pgAdmin: check "Query Tool > Timing")
-- In psql: use \timing ON
-- ============================================================
-- \timing ON   -- uncomment if running in psql


-- ============================================================
-- INDEX 1: אינדקס על STOCK_ORDERS(s_id, order_date)
-- ============================================================
-- רציונל: שאילתות שמחברות הזמנות עם ספקים ומסננות לפי תאריך (כגון Query 2, Query 4)
--         מבצעות Sequential Scan על STOCK_ORDERS שעלולה להכיל מאות אלפי שורות.
--         אינדקס מורכב על (s_id, order_date) יאפשר:
--         (1) Lookup מהיר לפי ספק + תאריך
--         (2) Range Scan יעיל לפי טווח תאריכים
--         (3) Index-Only Scan במקרים מסוימים

-- ---- מדידת זמן BEFORE INDEX 1 ----
EXPLAIN ANALYZE
SELECT
    s.s_name,
    COUNT(so.order_id) AS orders_count,
    SUM(so.total_amount) AS total_value
FROM STOCK_ORDERS so
JOIN SUPPLIERS s ON so.s_id = s.s_id
WHERE so.order_date >= DATE_TRUNC('quarter', CURRENT_DATE)
GROUP BY s.s_name
ORDER BY total_value DESC;

-- ---- יצירת INDEX 1 ----
CREATE INDEX idx_stock_orders_supplier_date
ON STOCK_ORDERS(s_id, order_date);

-- ---- מדידת זמן AFTER INDEX 1 ----
EXPLAIN ANALYZE
SELECT
    s.s_name,
    COUNT(so.order_id) AS orders_count,
    SUM(so.total_amount) AS total_value
FROM STOCK_ORDERS so
JOIN SUPPLIERS s ON so.s_id = s.s_id
WHERE so.order_date >= DATE_TRUNC('quarter', CURRENT_DATE)
GROUP BY s.s_name
ORDER BY total_value DESC;


-- ============================================================
-- INDEX 2: אינדקס על PRODUCT_VARIANTS(p_id, quantity_on_hand)
-- ============================================================
-- רציונל: שאילתות Low-Stock Alert (Query 3) ו-Best Sellers (Query 7) מסננות ווריאציות
--         לפי p_id ומבצעות חישובי AVG / MIN על quantity_on_hand.
--         Seq Scan על PRODUCT_VARIANTS (שיכולה להכיל מאות אלפי שורות) יקר מאוד.
--         אינדקס על (p_id, quantity_on_hand):
--         (1) מאפשר Index Scan לפי p_id עם פילטר מהיר על כמות
--         (2) מאפשר אגרגציה על כמות ישירות מהאינדקס (covering)

-- ---- מדידת זמן BEFORE INDEX 2 ----
EXPLAIN ANALYZE
SELECT
    p.p_id,
    p.p_name,
    ROUND(AVG(pv.quantity_on_hand), 2) AS avg_qty,
    MIN(pv.quantity_on_hand)           AS min_qty
FROM PRODUCTS p
JOIN PRODUCT_VARIANTS pv ON p.p_id = pv.p_id
GROUP BY p.p_id, p.p_name
HAVING AVG(pv.quantity_on_hand) < 50
ORDER BY avg_qty;

-- ---- יצירת INDEX 2 ----
CREATE INDEX idx_variants_product_qty
ON PRODUCT_VARIANTS(p_id, quantity_on_hand);

-- ---- מדידת זמן AFTER INDEX 2 ----
EXPLAIN ANALYZE
SELECT
    p.p_id,
    p.p_name,
    ROUND(AVG(pv.quantity_on_hand), 2) AS avg_qty,
    MIN(pv.quantity_on_hand)           AS min_qty
FROM PRODUCTS p
JOIN PRODUCT_VARIANTS pv ON p.p_id = pv.p_id
GROUP BY p.p_id, p.p_name
HAVING AVG(pv.quantity_on_hand) < 50
ORDER BY avg_qty;


-- ============================================================
-- INDEX 3: אינדקס על ORDER_ITEMS(v_id, order_id)
-- ============================================================
-- רציונל: ORDER_ITEMS היא הטבלה הגדולה ביותר במערכת (עשרות אלפי שורות).
--         שאילתות שמחברות ORDER_ITEMS עם PRODUCT_VARIANTS דרך v_id
--         ועם STOCK_ORDERS דרך order_id מבצעות Nested Loop עם Seq Scan.
--         אינדקס מורכב על (v_id, order_id):
--         (1) מאפשר Hash Join / Merge Join יעיל יותר
--         (2) מקצר את זמן ה-lookup של פריטים לפי ווריאציה

-- ---- מדידת זמן BEFORE INDEX 3 ----
EXPLAIN ANALYZE
SELECT
    pv.v_id,
    COUNT(oi.item_id)     AS times_ordered,
    SUM(oi.quantity)      AS total_units,
    SUM(oi.line_total)    AS total_revenue
FROM PRODUCT_VARIANTS pv
JOIN ORDER_ITEMS oi  ON pv.v_id = oi.v_id
JOIN STOCK_ORDERS so ON oi.order_id = so.order_id
GROUP BY pv.v_id
ORDER BY total_units DESC
LIMIT 5;

-- ---- יצירת INDEX 3 ----
CREATE INDEX idx_order_items_variant_order
ON ORDER_ITEMS(v_id, order_id);

-- ---- מדידת זמן AFTER INDEX 3 ----
EXPLAIN ANALYZE
SELECT
    pv.v_id,
    COUNT(oi.item_id)     AS times_ordered,
    SUM(oi.quantity)      AS total_units,
    SUM(oi.line_total)    AS total_revenue
FROM PRODUCT_VARIANTS pv
JOIN ORDER_ITEMS oi  ON pv.v_id = oi.v_id
JOIN STOCK_ORDERS so ON oi.order_id = so.order_id
GROUP BY pv.v_id
ORDER BY total_units DESC
LIMIT 5;


-- ============================================================
-- Show all created indexes
-- ============================================================
SELECT
    schemaname,
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE tablename IN ('stock_orders', 'product_variants', 'order_items')
  AND indexname LIKE 'idx_%'
ORDER BY tablename, indexname;
