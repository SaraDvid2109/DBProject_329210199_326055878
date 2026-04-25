-- ============================================================
-- ClothoHub - RollbackCommit.sql
-- Stage 2 | Transaction Control: ROLLBACK & COMMIT Demonstrations
-- ============================================================
-- מערכת: ClothoHub - מערכת רכש וניהול מלאי לרשת אופנה
-- תיאור: הדגמת שליטה בטרנזקציות - ROLLBACK ו-COMMIT
-- ============================================================


-- ============================================================
-- PART A: ROLLBACK DEMO
-- Steps:
--   1. הצגת מצב בסיס הנתונים לפני העדכון
--   2. פתיחת טרנזקציה + ביצוע עדכון
--   3. הצגת מצב בסיס הנתונים לאחר העדכון (בתוך הטרנזקציה)
--   4. ביצוע ROLLBACK
--   5. הצגת מצב בסיס הנתונים לאחר ה-ROLLBACK (חזרה למצב המקורי)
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
--   1. הצגת מצב בסיס הנתונים לפני העדכון
--   2. פתיחת טרנזקציה + ביצוע עדכון
--   3. הצגת מצב בסיס הנתונים לאחר העדכון (בתוך הטרנזקציה)
--   4. ביצוע COMMIT
--   5. הצגת מצב בסיס הנתונים לאחר ה-COMMIT (שינויים קבועים)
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
