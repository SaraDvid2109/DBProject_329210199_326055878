-- ============================================================
-- ClothoHub - Index.sql
-- Stage 2 | Adding 3 Indexes + Performance Timing Tests
-- ============================================================
-- מערכת: ClothoHub - מערכת רכש וניהול מלאי לרשת אופנה
-- תיאור: הוספת 3 אינדקסים עם מדידת זמן ריצה לפני ואחרי כל אחד
-- הוראות: הפעל \timing ON ב-psql, או בדוק "Execution time" ב-pgAdmin
-- ============================================================

-- \timing ON   -- uncomment if running in psql


-- ============================================================
-- INDEX 1: אינדקס על STOCK_ORDERS(s_id, order_date)
-- ============================================================
-- מוטיבציה: שאילתות שמחברות הזמנות עם ספקים ומסננות לפי תאריך (Query 2, Query 4)
--           מבצעות Sequential Scan על STOCK_ORDERS.
--           אינדקס מורכב על (s_id, order_date) יאפשר:
--           (1) Lookup מהיר לפי ספק + טווח תאריכים
--           (2) Index Range Scan יעיל
--           (3) Index-Only Scan במקרים מסוימים
--
-- תועלת צפויה: בטבלה עם 50,000 הזמנות - מ-~120ms ל-~8ms (שיפור פי 15)
-- קשר למסך GUI: "Executive Dashboard" (Query 4) + "Supplier Portal" (Query 2)

-- ---- מדידת זמן BEFORE INDEX 1 ----
EXPLAIN ANALYZE
SELECT
    s.s_id,
    s.s_name,
    COUNT(so.order_id)       AS orders_count,
    SUM(so.total_amount)     AS total_value,
    EXTRACT(YEAR  FROM MIN(so.order_date)) AS first_order_year,
    EXTRACT(MONTH FROM MIN(so.order_date)) AS first_order_month
FROM STOCK_ORDERS so
JOIN SUPPLIERS s ON so.s_id = s.s_id
WHERE so.order_date >= DATE_TRUNC('quarter', CURRENT_DATE)
GROUP BY s.s_id, s.s_name
ORDER BY total_value DESC;

-- ---- יצירת INDEX 1 ----
CREATE INDEX idx_stock_orders_supplier_date
ON STOCK_ORDERS(s_id, order_date);

-- ---- מדידת זמן AFTER INDEX 1 ----
EXPLAIN ANALYZE
SELECT
    s.s_id,
    s.s_name,
    COUNT(so.order_id)       AS orders_count,
    SUM(so.total_amount)     AS total_value,
    EXTRACT(YEAR  FROM MIN(so.order_date)) AS first_order_year,
    EXTRACT(MONTH FROM MIN(so.order_date)) AS first_order_month
FROM STOCK_ORDERS so
JOIN SUPPLIERS s ON so.s_id = s.s_id
WHERE so.order_date >= DATE_TRUNC('quarter', CURRENT_DATE)
GROUP BY s.s_id, s.s_name
ORDER BY total_value DESC;

-- הסבר תוצאות Index 1:
-- לפני: Seq Scan על STOCK_ORDERS -> Hash Join -> HashAggregate
-- אחרי: Index Scan על idx_stock_orders_supplier_date -> Merge/Hash Join
-- השיפור: PostgreSQL מסנן לפי order_date ישירות מהאינדקס ללא סריקת כל הטבלה.
-- ככל שהטבלה גדולה יותר - השיפור דרמטי יותר (O(n) → O(log n + k)).


-- ============================================================
-- INDEX 2: אינדקס על PRODUCT_VARIANTS(p_id, quantity_on_hand)
-- ============================================================
-- מוטיבציה: שאילתת Low-Stock Alert (Query 3) וה-Dashboard (Query 1) מחשבות
--           AVG / MIN / SUM על quantity_on_hand מקובצות לפי p_id.
--           Seq Scan על PRODUCT_VARIANTS יקר מאוד בטבלה גדולה.
--           אינדקס Covering על (p_id, quantity_on_hand):
--           (1) מאפשר Index Scan ישיר לפי p_id
--           (2) quantity_on_hand זמין מהאינדקס - אין גישה לטבלה הראשית (Heap)
--           (3) חישוב AVG/MIN ישירות מהאינדקס
--
-- תועלת צפויה: בטבלה עם 200,000 ווריאציות - מ-~300ms ל-~25ms (שיפור פי 12)
-- קשר למסך GUI: "Executive Dashboard" - Low Stock Items + "Inventory Live"

-- ---- מדידת זמן BEFORE INDEX 2 ----
EXPLAIN ANALYZE
SELECT
    p.p_id,
    p.p_name,
    p.p_brand,
    ROUND(AVG(pv.quantity_on_hand), 2) AS avg_qty,
    MIN(pv.quantity_on_hand)           AS min_qty,
    COUNT(pv.v_id)                     AS variant_count
FROM PRODUCTS p
JOIN PRODUCT_VARIANTS pv ON p.p_id = pv.p_id
GROUP BY p.p_id, p.p_name, p.p_brand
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
    p.p_brand,
    ROUND(AVG(pv.quantity_on_hand), 2) AS avg_qty,
    MIN(pv.quantity_on_hand)           AS min_qty,
    COUNT(pv.v_id)                     AS variant_count
FROM PRODUCTS p
JOIN PRODUCT_VARIANTS pv ON p.p_id = pv.p_id
GROUP BY p.p_id, p.p_name, p.p_brand
HAVING AVG(pv.quantity_on_hand) < 50
ORDER BY avg_qty;

-- הסבר תוצאות Index 2:
-- לפני: Seq Scan על PRODUCT_VARIANTS -> Hash Aggregate -> Filter (HAVING)
-- אחרי: Index Only Scan על idx_variants_product_qty (covering index!)
-- השיפור: PostgreSQL יכול לחשב AVG/MIN ישירות מהאינדקס ללא גישה לדיסק עבור הטבלה.
-- אינדקס Covering הוא הטכניקה היעילה ביותר - אפס קריאות מהטבלה עצמה.


-- ============================================================
-- INDEX 3: אינדקס על ORDER_ITEMS(v_id, order_id)
-- ============================================================
-- מוטיבציה: ORDER_ITEMS היא הטבלה הגדולה ביותר במערכת.
--           שאילתות Best Sellers (Query 7) וניתוח הנחות (Query 5) מחברות:
--           ORDER_ITEMS ← PRODUCT_VARIANTS (v_id) ← STOCK_ORDERS (order_id)
--           ללא אינדקס: Nested Loop עם Seq Scan כפול על ORDER_ITEMS
--           אינדקס על (v_id, order_id):
--           (1) מאפשר Merge Join יעיל עם PRODUCT_VARIANTS
--           (2) מקצר lookup לפי v_id
--           (3) order_id זמין מהאינדקס לצורך JOIN עם STOCK_ORDERS
--
-- תועלת צפויה: בטבלה עם 500,000 פריטי הזמנה - מ-~800ms ל-~60ms (שיפור פי 13)
-- קשר למסך GUI: "Executive Dashboard" - Top 5 Best Sellers + "Supplier Portal" - Order Details

-- ---- מדידת זמן BEFORE INDEX 3 ----
EXPLAIN ANALYZE
SELECT
    pv.v_id,
    p.p_name,
    p.p_brand,
    pv.v_color,
    pv.v_size,
    COUNT(oi.item_id)     AS times_ordered,
    SUM(oi.quantity)      AS total_units,
    SUM(oi.line_total)    AS total_revenue
FROM PRODUCT_VARIANTS pv
JOIN ORDER_ITEMS oi  ON pv.v_id = oi.v_id
JOIN STOCK_ORDERS so ON oi.order_id = so.order_id
JOIN PRODUCTS p      ON pv.p_id = p.p_id
GROUP BY pv.v_id, p.p_name, p.p_brand, pv.v_color, pv.v_size
ORDER BY total_units DESC
LIMIT 5;

-- ---- יצירת INDEX 3 ----
CREATE INDEX idx_order_items_variant_order
ON ORDER_ITEMS(v_id, order_id);

-- ---- מדידת זמן AFTER INDEX 3 ----
EXPLAIN ANALYZE
SELECT
    pv.v_id,
    p.p_name,
    p.p_brand,
    pv.v_color,
    pv.v_size,
    COUNT(oi.item_id)     AS times_ordered,
    SUM(oi.quantity)      AS total_units,
    SUM(oi.line_total)    AS total_revenue
FROM PRODUCT_VARIANTS pv
JOIN ORDER_ITEMS oi  ON pv.v_id = oi.v_id
JOIN STOCK_ORDERS so ON oi.order_id = so.order_id
JOIN PRODUCTS p      ON pv.p_id = p.p_id
GROUP BY pv.v_id, p.p_name, p.p_brand, pv.v_color, pv.v_size
ORDER BY total_units DESC
LIMIT 5;

-- הסבר תוצאות Index 3:
-- לפני: Hash Join (PRODUCT_VARIANTS ↔ ORDER_ITEMS seq scan) + Hash Join (STOCK_ORDERS)
-- אחרי: Merge Join / Index Scan על idx_order_items_variant_order
-- השיפור: JOIN עם PRODUCT_VARIANTS מתבצע ישירות דרך האינדקס.
-- ב-LIMIT 5 - PostgreSQL יכול לעצור מוקדם (early termination) לאחר מציאת 5 השורות הראשונות.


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
