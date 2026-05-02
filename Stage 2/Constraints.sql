-- CONSTRAINT 1: Mini Price Code Limitation by Luxury Brand Category

ALTER TABLE PRODUCTS
ADD CONSTRAINT chk_luxury_min_price
CHECK (
    (p_brand NOT IN ('Gucci', 'Prada'))
    OR
    (p_brand IN ('Gucci', 'Prada') AND p_price >= 100)
);

--Integrity checks for CONSTRAINT 1:

-- Adding a product with a price less than 100 will result in an error.
INSERT INTO PRODUCTS (p_id, p_name, p_brand, p_price)
VALUES (99999, 'Classic Leather Wallet', 'Gucci', 50.00);
--ERROR:  new row for relation "products" violates check constraint "chk_luxury_min_price"

-- Adding a product with a price less than 100 will result in an error.
INSERT INTO PRODUCTS (p_id, p_name, p_brand, p_price)
VALUES (99999, 'Classic Leather Wallet', 'Prada', 50.00);
--ERROR:  new row for relation "products" violates check constraint "chk_luxury_min_price"

-----------------------------------------------------------------------------

-- CONSTRAINT 2: Expected delivery date limit - no more than 365 days ahead
ALTER TABLE STOCK_ORDERS
ADD CONSTRAINT chk_max_delivery_gap
CHECK (expected_delivery <= order_date + INTERVAL '365 days');

--Integrity checks for CONSTRAINT 2:
INSERT INTO STOCK_ORDERS (order_id, s_id, order_date, expected_delivery, total_amount)
VALUES (88888, 1, CURRENT_DATE, CURRENT_DATE + INTERVAL '5 years', 1500);
-- ERROR:  new row for relation "stock_orders" violates check constraint "chk_max_delivery_gap"

-----------------------------------------------------------------------------


-- CONSTRAINT 3: Quantity limit per order item - minimum transaction 1, maximum 10,000

ALTER TABLE ORDER_ITEMS
ADD CONSTRAINT chk_quantity_range
CHECK (quantity BETWEEN 1 AND 10000);

-- Integrity checks for CONSTRAINT 3:

-- Quantity 0 - will cause an error:
INSERT INTO ORDER_ITEMS (item_id, unit_cost, quantity, discount_percent, order_id, v_id)
VALUES (99999, 100, 0, 0, 1, 1);
-- ERROR: new row for relation "order_items" violates check constraint "chk_quantity_range"

-- Quantity 15000 - will cause an error:
INSERT INTO ORDER_ITEMS (item_id, unit_cost, quantity, discount_percent, order_id, v_id)
VALUES (99999, 100, 15000, 0, 1, 1);
-- ERROR: new row for relation "order_items" violates check constraint "chk_quantity_range"


-- ============================================================
-- Verification: Query to list all CHECK constraints on the relevant tables
-- ============================================================
SELECT
    tc.table_name,
    tc.constraint_name,
    tc.constraint_type,
    cc.check_clause
FROM information_schema.table_constraints tc
LEFT JOIN information_schema.check_constraints cc
    ON tc.constraint_name = cc.constraint_name
WHERE tc.table_name IN ('products', 'stock_orders', 'order_items')
  AND tc.constraint_type = 'CHECK'
ORDER BY tc.table_name, tc.constraint_name;
