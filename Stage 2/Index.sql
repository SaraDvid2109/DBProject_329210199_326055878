 ---- INDEX 1 ----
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

-- ---- CREATE INDEX 1 ----
CREATE INDEX idx_stock_orders_supplier_date
ON STOCK_ORDERS(s_id, order_date);

-------------------------------------------------------------------

---- INDEX 2 ----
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

-- ---- CREATE INDEX 2 ----
CREATE INDEX idx_variants_product_qty
ON PRODUCT_VARIANTS(p_id, quantity_on_hand, v_id);


-------------------------------------------------------------------

---- INDEX 3 ----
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

---- CREATE INDEX 3 ----
CREATE INDEX idx_order_items_variant_order
ON ORDER_ITEMS(v_id, order_id);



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
