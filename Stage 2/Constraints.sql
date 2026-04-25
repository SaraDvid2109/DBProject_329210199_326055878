-- ============================================================
-- ClothoHub - Constraints.sql
-- Stage 2 | Adding 3 New Constraints via ALTER TABLE
-- ============================================================
-- מערכת: ClothoHub - מערכת רכש וניהול מלאי לרשת אופנה
-- תיאור: הוספת 3 אילוצים חדשים שלא היו קיימים בבסיס הנתונים
-- ============================================================


-- ============================================================
-- CONSTRAINT 1: הגבלת מינימום מחיר מוצר לפי קטגורית מותג יוקרה
-- טבלה: PRODUCTS
-- מטרה: מניעת טעות בהזנת מחירים - מוצרי Gucci ו-Prada חייבים לעלות לפחות 50 ש"ח
-- מוטיבציה: בממשק "Product Catalog" - שדה Price חייב לשקף מחיר ריאלי לפריטי יוקרה
-- ============================================================
ALTER TABLE PRODUCTS
ADD CONSTRAINT chk_luxury_min_price
CHECK (
    (p_brand NOT IN ('Gucci', 'Prada'))
    OR
    (p_brand IN ('Gucci', 'Prada') AND p_price >= 50)
);

-- בדיקת תקינות (ניסיון הכנסת מוצר Gucci במחיר 10 - יגרום לשגיאה):
-- INSERT INTO PRODUCTS (p_id, p_name, p_brand, p_price, c_id)
-- VALUES (99999, 'Test Gucci', 'Gucci', 10, 1);
-- ERROR: new row for relation "products" violates check constraint "chk_luxury_min_price"


-- ============================================================
-- CONSTRAINT 2: הגבלת תאריך אספקה צפוי - לא יותר מ-365 יום קדימה
-- טבלה: STOCK_ORDERS
-- מטרה: מניעת טעות הזנה של תאריכי אספקה לא ריאלסטיים (יותר משנה מהיום)
-- מוטיבציה: בממשק "Procurement & Supplier Portal" - שדה Expected Delivery
-- ============================================================
ALTER TABLE STOCK_ORDERS
ADD CONSTRAINT chk_max_delivery_gap
CHECK (expected_delivery <= order_date + INTERVAL '365 days');

-- בדיקת תקינות (ניסיון הכנסת הזמנה עם אספקה בעוד 2 שנים - יגרום לשגיאה):
-- INSERT INTO STOCK_ORDERS (order_id, order_date, order_status, expected_delivery, total_amount, total_items_count, s_id)
-- VALUES (99999, CURRENT_DATE, 'Pending', CURRENT_DATE + INTERVAL '400 days', 500, 10, 1);
-- ERROR: new row for relation "stock_orders" violates check constraint "chk_max_delivery_gap"


-- ============================================================
-- CONSTRAINT 3: הגבלת כמות בפריט הזמנה - עסקת מינימום 1, מקסימום 10,000
-- טבלה: ORDER_ITEMS
-- מטרה: מניעת טעות הזנה של כמות גדולה מדי (טעות הקשה) או כמות 0
-- מוטיבציה: בממשק "Procurement & Supplier Portal" - שדה Quantity בפירוט הזמנה
-- ============================================================
ALTER TABLE ORDER_ITEMS
ADD CONSTRAINT chk_quantity_range
CHECK (quantity BETWEEN 1 AND 10000);

-- בדיקת תקינות 1 (כמות 0 - יגרום לשגיאה):
-- INSERT INTO ORDER_ITEMS (item_id, unit_cost, quantity, discount_percent, order_id, v_id)
-- VALUES (99999, 100, 0, 0, 1, 1);
-- ERROR: new row for relation "order_items" violates check constraint "chk_quantity_range"

-- בדיקת תקינות 2 (כמות 15000 - יגרום לשגיאה):
-- INSERT INTO ORDER_ITEMS (item_id, unit_cost, quantity, discount_percent, order_id, v_id)
-- VALUES (99999, 100, 15000, 0, 1, 1);
-- ERROR: new row for relation "order_items" violates check constraint "chk_quantity_range"


-- ============================================================
-- Verification: הצגת כל האילוצים על הטבלאות הרלוונטיות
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
