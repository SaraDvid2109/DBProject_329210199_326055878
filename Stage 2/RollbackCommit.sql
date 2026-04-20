-- ============================================================
-- ClothoHub - RollbackCommit.sql
-- Stage 2 | Transaction Control: ROLLBACK & COMMIT demos
-- ============================================================


-- ============================================================
-- PART A: ROLLBACK DEMO
-- Steps:
--   1. Show state BEFORE the update
--   2. BEGIN a transaction and UPDATE
--   3. Show state AFTER the update (within transaction)
--   4. ROLLBACK
--   5. Show state AFTER rollback (should match step 1)
-- ============================================================

-- Step A1: מצב בסיס הנתונים לפני העדכון
-- מציג מחירים נוכחיים של מוצרי H&M
SELECT p_id, p_name, p_brand, p_price
FROM PRODUCTS
WHERE p_brand = 'H&M'
ORDER BY p_id;

-- Step A2: פתיחת טרנזקציה ועדכון מחירים
BEGIN;

UPDATE PRODUCTS
SET p_price = ROUND(p_price * 1.15, 2)  -- העלאת מחיר ב-15%
WHERE p_brand = 'H&M';

-- Step A3: מצב בסיס הנתונים אחרי העדכון (עדיין בתוך transaction)
-- המחירים יראו מוגדלים ב-15%
SELECT p_id, p_name, p_brand, p_price
FROM PRODUCTS
WHERE p_brand = 'H&M'
ORDER BY p_id;

-- Step A4: ביצוע ROLLBACK - ביטול כל השינויים
ROLLBACK;

-- Step A5: מצב בסיס הנתונים לאחר ה-ROLLBACK - המחירים חזרו לקדמותם
SELECT p_id, p_name, p_brand, p_price
FROM PRODUCTS
WHERE p_brand = 'H&M'
ORDER BY p_id;


-- ============================================================
-- PART B: COMMIT DEMO
-- Steps:
--   1. Show state BEFORE the update
--   2. BEGIN a transaction and UPDATE
--   3. Show state AFTER the update (within transaction)
--   4. COMMIT
--   5. Show state AFTER commit (changes are permanent)
-- ============================================================

-- Step B1: מצב בסיס הנתונים לפני העדכון
-- מציג הזמנות בסטטוס Shipped שעמדו לאספקה
SELECT order_id, order_date, order_status, expected_delivery, total_amount
FROM STOCK_ORDERS
WHERE order_status = 'Shipped'
  AND expected_delivery < CURRENT_DATE
ORDER BY expected_delivery;

-- Step B2: פתיחת טרנזקציה ועדכון סטטוס ל-Delivered
BEGIN;

UPDATE STOCK_ORDERS
SET order_status = 'Delivered'
WHERE order_status = 'Shipped'
  AND expected_delivery < CURRENT_DATE;

-- Step B3: מצב בסיס הנתונים אחרי העדכון (עדיין בתוך transaction)
-- ההזמנות שהיו Shipped יראו כעת כ-Delivered
SELECT order_id, order_date, order_status, expected_delivery, total_amount
FROM STOCK_ORDERS
WHERE order_status = 'Delivered'
  AND expected_delivery < CURRENT_DATE
ORDER BY expected_delivery;

-- Step B4: ביצוע COMMIT - שמירת כל השינויים לצמיתות
COMMIT;

-- Step B5: מצב בסיס הנתונים לאחר ה-COMMIT - השינויים קבועים
SELECT order_id, order_date, order_status, expected_delivery, total_amount
FROM STOCK_ORDERS
WHERE order_status = 'Delivered'
  AND expected_delivery < CURRENT_DATE
ORDER BY expected_delivery;
