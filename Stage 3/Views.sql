-- =================================================================
-- 1. מבט: vw_supplier_orders (אגף הרכש)
-- =================================================================
/*
תיאור המבט:
מבט זה מאחד את טבלת הספקים וטבלת הזמנות המלאי. 
הוא נועד להציג למנהלי הרכש תמונה מלאה ונגישה הכוללת את שם הספק, 
סוג הפעילות שלו (מוצר או חומר), ותאריכי וסטטוס ההזמנות, 
כל זאת ללא צורך לבצע Join בכל פעם או להסתמך על מזהים מספריים.
*/

CREATE VIEW vw_supplier_orders AS
SELECT 
    s.s_name AS supplier_name,
    s.type AS supplier_type,
    so.order_id,
    so.order_date,
    so.order_status,
    so.total_amount
FROM SUPPLIERS s
JOIN STOCK_ORDERS so ON s.s_id = so.s_id;

-- שליפת נתונים מהמבט (10 רשומות ראשונות)
SELECT * FROM vw_supplier_orders LIMIT 10;

-- שאילתה 1: חישוב סך ההוצאות לכל ספק (ניתוח תקציבי)
SELECT supplier_name, SUM(total_amount) AS total_spent 
FROM vw_supplier_orders 
GROUP BY supplier_name 
ORDER BY total_spent DESC;

-- שאילתה 2: זיהוי ספקים עם הזמנות פתוחות (מעקב לוגיסטי)
SELECT supplier_name, COUNT(order_id) AS pending_orders_count 
FROM vw_supplier_orders 
WHERE order_status = 'Pending' 
GROUP BY supplier_name;


-- =================================================================
-- 2. מבט: vw_production_team (אגף העיצוב והייצור)
-- =================================================================
/*
תיאור המבט:
מבט זה מספק ניתוח מעמיק של תהליך הייצור הפנימי. 
הוא משלב את טבלת העובדים, הקשר שלהם למשימות (Works_on), והמוצרים המיוצרים (Nova). 
המבט מאפשר למנהלי הייצור לראות אילו עובדים מושקעים בייצור מוצרי "Nova" 
ובהקצאת השעות לכל תיק וצבע ספציפי.
*/

CREATE VIEW vw_production_team AS
SELECT 
    e.first_name AS employee_name,
    e.role AS employee_role,
    p.p_name AS product_name,
    v.v_color AS color,
    w.hours AS allocated_hours
FROM EMPLOYEE e
JOIN WORKS_ON w ON e.employee_id = w.e_id
JOIN PRODUCT_VARIANTS v ON w.v_id = v.v_id
JOIN PRODUCTS p ON v.p_id = p.p_id
WHERE p.p_brand = 'Nova';

-- שליפת נתונים מהמבט (10 רשומות ראשונות)
SELECT * FROM vw_production_team LIMIT 10;

-- שאילתה 1: ניתוח עומס עבודה לכל עובד (תכנון כוח אדם)
SELECT employee_name, SUM(allocated_hours) AS total_production_hours 
FROM vw_production_team 
GROUP BY employee_name
ORDER BY total_production_hours DESC;

-- שאילתה 2: גודל צוות לכל סוג תיק (בדיקת יעילות קבוצתית)
SELECT product_name, color, COUNT(employee_name) AS team_size 
FROM vw_production_team 
GROUP BY product_name, color
ORDER BY team_size DESC;


-- =================================================================
-- 3. מבט: vw_warehouse_stock (לוגיסטיקה ומלאי)
-- =================================================================
/*
תיאור המבט:
מבט לוגיסטי המשלב את המחסנים, המוצרים והווריאציות. 
הוא מעניק למנהלים תמונת מצב של המלאי הקיים, המיקום הפיזי של המוצרים, 
מי המנהל שאחראי על המחסן, ומהן כמויות המלאי בפועל.
*/

CREATE VIEW vw_warehouse_stock AS
SELECT 
    wh.w_location AS location,
    wh.manager_name,
    p.p_brand AS brand,
    p.p_name AS product_name,
    v.v_color AS color,
    v.quantity_on_hand
FROM WAREHOUSES wh
JOIN PRODUCT_VARIANTS v ON wh.w_id = v.w_id
JOIN PRODUCTS p ON v.p_id = p.p_id;

-- שליפת נתונים מהמבט (10 רשומות ראשונות)
SELECT * FROM vw_warehouse_stock LIMIT 10;

-- שאילתה 1: דוח מלאי למחסן סיאטל (מלאי זמין לייצור/מכירה)
SELECT product_name, color, quantity_on_hand 
FROM vw_warehouse_stock 
WHERE location = 'Seattle' AND brand = 'Nova'
ORDER BY quantity_on_hand ASC;

-- שאילתה 2: סיכום נפח מלאי לפי מחסן (זיהוי עומס לוגיסטי)
SELECT location, manager_name, SUM(quantity_on_hand) AS total_items_stored 
FROM vw_warehouse_stock 
GROUP BY location, manager_name 
ORDER BY total_items_stored DESC;