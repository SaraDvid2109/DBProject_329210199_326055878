-- PART A: ROLLBACK DEMO

-- Step A1: the initial state of the database before any updates

SELECT p_id, p_name, p_brand, p_price
FROM PRODUCTS
WHERE p_brand = 'H&M'
ORDER BY p_id;

-- Step A2: opening a transaction and updating prices for H&M products (increasing by 15%)
BEGIN;

UPDATE PRODUCTS
SET p_price = ROUND(p_price * 1.15, 2)  
WHERE p_brand = 'H&M';

-- Step A3: the state of the database after the update (but before the ROLLBACK) - the prices are increased
SELECT p_id, p_name, p_brand, p_price
FROM PRODUCTS
WHERE p_brand = 'H&M'
ORDER BY p_id;

-- Step A4: performing ROLLBACK - all changes since the BEGIN will be undone
ROLLBACK;

-- Step A5: the state of the database after the ROLLBACK - the prices are back to their original values
SELECT p_id, p_name, p_brand, p_price
FROM PRODUCTS
WHERE p_brand = 'H&M'
ORDER BY p_id;


-- ============================================================
-- PART B: COMMIT DEMO


-- Step B1: the initial state of the database before any updates 
SELECT order_id, order_date, order_status, expected_delivery, total_amount
FROM STOCK_ORDERS
WHERE order_status = 'Shipped'
  AND expected_delivery < CURRENT_DATE
ORDER BY expected_delivery;

-- Step B2: opening a transaction and updating status to Delivered
BEGIN;

UPDATE STOCK_ORDERS
SET order_status = 'Delivered'
WHERE order_status = 'Shipped'
  AND expected_delivery < CURRENT_DATE;

-- Step B3: the state of the database after the update (but before the COMMIT) - the orders that were Shipped are now shown as Delivered
SELECT order_id, order_date, order_status, expected_delivery, total_amount
FROM STOCK_ORDERS
WHERE order_status = 'Delivered'
  AND expected_delivery < CURRENT_DATE
ORDER BY expected_delivery;

-- Step B4: performing COMMIT - all changes since the BEGIN will be saved
COMMIT;

-- Step B5: the state of the database after the COMMIT - the changes are permanent
SELECT order_id, order_date, order_status, expected_delivery, total_amount
FROM STOCK_ORDERS
WHERE order_status = 'Delivered'
  AND expected_delivery < CURRENT_DATE
ORDER BY expected_delivery;
