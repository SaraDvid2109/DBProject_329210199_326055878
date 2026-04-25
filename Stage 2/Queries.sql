-- ============================================================
-- ClothoHub - Queries.sql
-- Stage 2 | Inventory & Procurement Management System
-- ============================================================
-- מערכת: ClothoHub - מערכת רכש וניהול מלאי לרשת אופנה
-- תיאור: 8 שאילתות SELECT (4 בשתי צורות) + 3 DELETE + 3 UPDATE
-- ============================================================


-- ============================================================
-- SELECT QUERIES (8 total)
-- Queries 1-4: Written in TWO FORMS each (for efficiency comparison)
-- Queries 5-8: Single form
-- ============================================================


-- ============================================================
-- QUERY 1 (Form A - using JOIN)
-- Description: חישוב ערך המלאי הכולל לפי מחסן, כולל פירוט של מנהל המחסן,
--              מספר סוגי הווריאציות ושווי הסחורה המחושב.
-- מסך GUI: "Warehouse Network" - טבלת סיכום ערך מלאי לפי מחסן
-- המטרה: לסייע למנהל לוגיסטיקה לדעת אילו מחסנים מחזיקים את הסחורה היקרה ביותר.
-- ============================================================
SELECT
    w.w_id,
    w.manager_name,
    w.w_location,
    w.w_phone,
    COUNT(DISTINCT pv.v_id)                              AS variant_count,
    SUM(pv.quantity_on_hand * p.p_price)                 AS total_stock_value
FROM WAREHOUSES w
JOIN PRODUCT_VARIANTS pv ON w.w_id = pv.w_id
JOIN PRODUCTS p           ON pv.p_id = p.p_id
GROUP BY w.w_id, w.manager_name, w.w_location, w.w_phone
ORDER BY total_stock_value DESC;


-- QUERY 1 (Form B - using correlated subquery)
-- ההבדל: בצורה A נעשה JOIN ישיר - המסד מאחד את כל הרשומות ואז מסכם.
-- בצורה B נעשה שאילתת משנה מתואמת - עבור כל מחסן מחושב הסכום בנפרד, הרבה יותר יקר ב-I/O.
-- יעיל יותר: צורה A (JOIN עם GROUP BY ניתן לאופטמיזציה עם indexes, צורה B מריצה N תת-שאילתות).
SELECT
    w.w_id,
    w.manager_name,
    w.w_location,
    w.w_phone,
    (SELECT COUNT(DISTINCT pv2.v_id)
     FROM PRODUCT_VARIANTS pv2
     WHERE pv2.w_id = w.w_id)                            AS variant_count,
    (SELECT COALESCE(SUM(pv3.quantity_on_hand * p2.p_price), 0)
     FROM PRODUCT_VARIANTS pv3
     JOIN PRODUCTS p2 ON pv3.p_id = p2.p_id
     WHERE pv3.w_id = w.w_id)                            AS total_stock_value
FROM WAREHOUSES w
ORDER BY total_stock_value DESC;


-- ============================================================
-- QUERY 2 (Form A - using JOIN + GROUP BY + HAVING)
-- Description: רשימת ספקים שביצעו לפחות הזמנה אחת ברבעון הנוכחי,
--              כולל שם הספק, מייל, מספר הזמנות וסה"כ ערך הזמנות.
-- מסך GUI: "Procurement & Supplier Portal" - פאנל "Active This Quarter"
-- המטרה: לזיהוי ספקים פעילים לצורך משא ומתן על הנחות כמות.
-- ============================================================
SELECT
    s.s_id,
    s.s_name,
    s.s_email,
    s.s_phone,
    COUNT(so.order_id)                                   AS orders_this_quarter,
    SUM(so.total_amount)                                 AS total_value,
    EXTRACT(YEAR  FROM MIN(so.order_date))               AS first_order_year,
    EXTRACT(MONTH FROM MIN(so.order_date))               AS first_order_month,
    EXTRACT(DAY   FROM MIN(so.order_date))               AS first_order_day
FROM SUPPLIERS s
JOIN STOCK_ORDERS so ON s.s_id = so.s_id
WHERE so.order_date >= DATE_TRUNC('quarter', CURRENT_DATE)
GROUP BY s.s_id, s.s_name, s.s_email, s.s_phone
HAVING COUNT(so.order_id) >= 1
ORDER BY total_value DESC;


-- QUERY 2 (Form B - using IN with subquery)
-- ההבדל: בצורה A השאילתה מחזירה ישירות ספקים מה-JOIN.
-- בצורה B קודם מאתרים את ה-s_id הרלוונטיים בתת-שאילתה ואז מסננים.
-- יעיל יותר: צורה A - מונעת כפל סריקה של STOCK_ORDERS; צורה B ייצור subquery materialization.
SELECT
    s.s_id,
    s.s_name,
    s.s_email,
    s.s_phone,
    COUNT(so.order_id)                                   AS orders_this_quarter,
    SUM(so.total_amount)                                 AS total_value,
    EXTRACT(YEAR  FROM MIN(so.order_date))               AS first_order_year,
    EXTRACT(MONTH FROM MIN(so.order_date))               AS first_order_month,
    EXTRACT(DAY   FROM MIN(so.order_date))               AS first_order_day
FROM SUPPLIERS s
JOIN STOCK_ORDERS so ON s.s_id = so.s_id
WHERE s.s_id IN (
    SELECT DISTINCT so2.s_id
    FROM STOCK_ORDERS so2
    WHERE so2.order_date >= DATE_TRUNC('quarter', CURRENT_DATE)
)
GROUP BY s.s_id, s.s_name, s.s_email, s.s_phone
ORDER BY total_value DESC;


-- ============================================================
-- QUERY 3 (Form A - using GROUP BY + HAVING with JOIN)
-- Description: מוצרים שהכמות הממוצעת שלהם בכל הווריאציות ירדה מתחת ל-50 יחידות,
--              מפורט לפי מותג וקטגוריה, כולל חישוב לתאריכים: מתי עודכן לאחרונה.
-- מסך GUI: "Executive Dashboard" - חלק "Low Stock Items" + "Inventory Live" - אזהרות מלאי
-- המטרה: להתריע על מוצרים הדורשים הזמנה דחופה ("Low Stock Alert").
-- ============================================================
SELECT
    p.p_id,
    p.p_name,
    p.p_brand,
    c.c_name                                             AS category,
    COUNT(pv.v_id)                                       AS variant_count,
    ROUND(AVG(pv.quantity_on_hand), 2)                   AS avg_qty,
    MIN(pv.quantity_on_hand)                             AS min_qty,
    MAX(pv.last_date)                                    AS last_update_date,
    EXTRACT(YEAR  FROM MAX(pv.last_date))                AS last_update_year,
    EXTRACT(MONTH FROM MAX(pv.last_date))                AS last_update_month,
    EXTRACT(DAY   FROM MAX(pv.last_date))                AS last_update_day
FROM PRODUCTS p
JOIN PRODUCT_VARIANTS pv ON p.p_id = pv.p_id
JOIN CATEGORY c          ON p.c_id = c.c_id
GROUP BY p.p_id, p.p_name, p.p_brand, c.c_name
HAVING AVG(pv.quantity_on_hand) < 50
ORDER BY avg_qty ASC;


-- QUERY 3 (Form B - using subquery in FROM clause / derived table)
-- ההבדל: צורה A עושה את החישובים ישירות ב-GROUP BY.
-- צורה B מחשבת את הממוצעים בתת-שאילתה בסעיף FROM ואז מסננת - גישה של derived table.
-- יעיל יותר: צורה A - PostgreSQL מבצע push-down של HAVING לפני JOIN, צורה B יוצרת temp result set.
SELECT
    sub.p_id,
    sub.p_name,
    sub.p_brand,
    c.c_name                                             AS category,
    sub.variant_count,
    sub.avg_qty,
    sub.min_qty,
    sub.last_update_date,
    EXTRACT(YEAR  FROM sub.last_update_date)             AS last_update_year,
    EXTRACT(MONTH FROM sub.last_update_date)             AS last_update_month,
    EXTRACT(DAY   FROM sub.last_update_date)             AS last_update_day
FROM (
    SELECT
        p2.p_id,
        p2.p_name,
        p2.p_brand,
        p2.c_id,
        COUNT(pv2.v_id)                                  AS variant_count,
        ROUND(AVG(pv2.quantity_on_hand), 2)              AS avg_qty,
        MIN(pv2.quantity_on_hand)                        AS min_qty,
        MAX(pv2.last_date)                               AS last_update_date
    FROM PRODUCTS p2
    JOIN PRODUCT_VARIANTS pv2 ON p2.p_id = pv2.p_id
    GROUP BY p2.p_id, p2.p_name, p2.p_brand, p2.c_id
    HAVING AVG(pv2.quantity_on_hand) < 50
) sub
JOIN CATEGORY c ON sub.c_id = c.c_id
ORDER BY sub.avg_qty ASC;


-- ============================================================
-- QUERY 4 (Form A - using INNER JOIN + GROUP BY)
-- Description: ניתוח ביצועי הזמנות לפי חודש ושנה: כמה הזמנות נשלחו,
--              ממוצע ימי אספקה, וספק עם ההכנסה הגבוהה ביותר בכל חודש.
-- מסך GUI: "Executive Dashboard" - גרף מגמות רכישה חודשיות (BI Report)
-- המטרה: דוח BI חודשי לניהול בכיר - מגמות ברכישות לאורך זמן.
-- ============================================================
SELECT
    EXTRACT(YEAR  FROM so.order_date)                    AS order_year,
    EXTRACT(MONTH FROM so.order_date)                    AS order_month,
    s.s_name                                             AS supplier_name,
    s.s_email                                            AS supplier_email,
    COUNT(so.order_id)                                   AS orders_count,
    SUM(so.total_amount)                                 AS monthly_revenue,
    ROUND(AVG(so.expected_delivery - so.order_date), 1) AS avg_delivery_days,
    SUM(so.total_items_count)                            AS total_items_ordered
FROM STOCK_ORDERS so
JOIN SUPPLIERS s ON so.s_id = s.s_id
WHERE so.order_status IN ('Shipped', 'Delivered')
GROUP BY
    EXTRACT(YEAR  FROM so.order_date),
    EXTRACT(MONTH FROM so.order_date),
    s.s_name,
    s.s_email
ORDER BY order_year DESC, order_month DESC, monthly_revenue DESC;


-- QUERY 4 (Form B - using CTE / WITH clause)
-- ההבדל: צורה A מחשבת הכל ב-query אחת עם GROUP BY.
-- צורה B משתמשת ב-CTE (WITH) - מפרידה את שלבי החישוב להבנה ותחזוקה קלה יותר.
-- יעיל יותר: בהכלה שקולות (CTE לא materialized ב-PostgreSQL כברירת מחדל), אך
--            צורה A לרוב מהירה יותר כי היא מונעת הפרדה לוגית מכותבת בצורה A.
WITH monthly_orders AS (
    SELECT
        EXTRACT(YEAR  FROM so.order_date)                AS order_year,
        EXTRACT(MONTH FROM so.order_date)                AS order_month,
        so.s_id,
        COUNT(so.order_id)                               AS orders_count,
        SUM(so.total_amount)                             AS monthly_revenue,
        ROUND(AVG(so.expected_delivery - so.order_date),1) AS avg_delivery_days,
        SUM(so.total_items_count)                        AS total_items_ordered
    FROM STOCK_ORDERS so
    WHERE so.order_status IN ('Shipped', 'Delivered')
    GROUP BY
        EXTRACT(YEAR  FROM so.order_date),
        EXTRACT(MONTH FROM so.order_date),
        so.s_id
)
SELECT
    mo.order_year,
    mo.order_month,
    s.s_name                                             AS supplier_name,
    s.s_email                                            AS supplier_email,
    mo.orders_count,
    mo.monthly_revenue,
    mo.avg_delivery_days,
    mo.total_items_ordered
FROM monthly_orders mo
JOIN SUPPLIERS s ON mo.s_id = s.s_id
ORDER BY mo.order_year DESC, mo.order_month DESC, mo.monthly_revenue DESC;


-- ============================================================
-- QUERY 5 (Single form)
-- Description: פריטים בהזמנות שניתנה עליהם הנחה, מחושב חסכון כולל לעומת מחיר מלא,
--              כולל פרטי מוצר, ממוצע הנחה לפי מותג.
-- מסך GUI: "Procurement & Supplier Portal" - פירוט הזמנה, עמודת "Savings"
-- המטרה: לאפשר לקניין לזהות אילו עסקאות הניבו את ההנחות הטובות ביותר.
-- ============================================================
SELECT
    p.p_brand,
    p.p_name,
    pv.v_color,
    pv.v_size,
    oi.quantity,
    oi.unit_cost,
    oi.discount_percent,
    oi.line_total,
    ROUND((oi.quantity * oi.unit_cost) - oi.line_total, 2) AS saved_amount,
    so.order_id,
    so.order_date,
    EXTRACT(YEAR  FROM so.order_date)                    AS order_year,
    EXTRACT(MONTH FROM so.order_date)                    AS order_month,
    EXTRACT(DAY   FROM so.order_date)                    AS order_day
FROM ORDER_ITEMS oi
JOIN PRODUCT_VARIANTS pv ON oi.v_id = pv.v_id
JOIN PRODUCTS p          ON pv.p_id = p.p_id
JOIN STOCK_ORDERS so     ON oi.order_id = so.order_id
WHERE oi.discount_percent > 0
ORDER BY oi.discount_percent DESC, saved_amount DESC;


-- ============================================================
-- QUERY 6 (Single form)
-- Description: ספקים שלא ביצעו שום הזמנה בשנה האחרונה (ספקים רדומים).
--              מחזיר את שם הספק, מייל, טלפון, וכמה הזמנות ביצע בסך הכל.
-- מסך GUI: "Procurement & Supplier Portal" - כרטיסיית "Inactive Suppliers"
-- המטרה: לזהות ספקים שיש לפנות אליהם מחדש או להסיר מהמערכת.
-- ============================================================
SELECT
    s.s_id,
    s.s_name,
    s.s_email,
    s.s_phone,
    s.s_address,
    COUNT(so.order_id)                                   AS total_orders_ever,
    MAX(so.order_date)                                   AS last_order_date,
    EXTRACT(YEAR  FROM MAX(so.order_date))               AS last_order_year,
    EXTRACT(MONTH FROM MAX(so.order_date))               AS last_order_month,
    EXTRACT(DAY   FROM MAX(so.order_date))               AS last_order_day
FROM SUPPLIERS s
LEFT JOIN STOCK_ORDERS so ON s.s_id = so.s_id
GROUP BY s.s_id, s.s_name, s.s_email, s.s_phone, s.s_address
HAVING MAX(so.order_date) < CURRENT_DATE - INTERVAL '1 year'
    OR MAX(so.order_date) IS NULL
ORDER BY last_order_date ASC NULLS FIRST;


-- ============================================================
-- QUERY 7 (Single form)
-- Description: TOP 5 הווריאציות (לפי צבע+גודל) עם התנועה הגבוהה ביותר בהזמנות -
--              כמה פעמים הוזמנו, כמה יחידות סה"כ, ומתי בפעם האחרונה.
-- מסך GUI: "Executive Dashboard" - ווידג'ט "Top 5 Best Sellers"
-- המטרה: לזהות "Best Sellers" לצורך תכנון מלאי עתידי.
-- ============================================================
SELECT
    pv.v_id,
    p.p_name,
    p.p_brand,
    pv.v_color,
    pv.v_size,
    pv.body_category,
    COUNT(oi.item_id)                                    AS times_ordered,
    SUM(oi.quantity)                                     AS total_units_ordered,
    SUM(oi.line_total)                                   AS total_revenue,
    MAX(so.order_date)                                   AS last_ordered_date,
    EXTRACT(YEAR  FROM MAX(so.order_date))               AS last_ordered_year,
    EXTRACT(MONTH FROM MAX(so.order_date))               AS last_ordered_month,
    EXTRACT(DAY   FROM MAX(so.order_date))               AS last_ordered_day
FROM PRODUCT_VARIANTS pv
JOIN ORDER_ITEMS oi  ON pv.v_id = oi.v_id
JOIN STOCK_ORDERS so ON oi.order_id = so.order_id
JOIN PRODUCTS p      ON pv.p_id = p.p_id
GROUP BY pv.v_id, p.p_name, p.p_brand, pv.v_color, pv.v_size, pv.body_category
ORDER BY total_units_ordered DESC
LIMIT 5;


-- ============================================================
-- QUERY 8 (Single form)
-- Description: מחסנים שבהם קיים מלאי של מוצרי ילדים (Kids/Infants) אשר
--              לא עודכן מעל 6 חודשים - אזהרת מלאי ישן.
-- מסך GUI: "Warehouse Network" - לשונית "Stale Stock Alert" + "Inventory Live" פילטר Kids
-- המטרה: לאפשר למנהל מחסן לזהות ולהחליף מלאי ישן של פריטי ילדים.
-- ============================================================
SELECT
    w.w_id,
    w.manager_name,
    w.w_location,
    w.w_phone,
    p.p_name,
    p.p_brand,
    pv.v_color,
    pv.v_size,
    pv.body_category,
    pv.quantity_on_hand,
    pv.last_date                                         AS last_update_date,
    EXTRACT(YEAR  FROM pv.last_date)                     AS update_year,
    EXTRACT(MONTH FROM pv.last_date)                     AS update_month,
    EXTRACT(DAY   FROM pv.last_date)                     AS update_day,
    CURRENT_DATE - pv.last_date                         AS days_not_updated
FROM WAREHOUSES w
JOIN PRODUCT_VARIANTS pv ON w.w_id = pv.w_id
JOIN PRODUCTS p          ON pv.p_id = p.p_id
WHERE pv.body_category IN ('Kids', 'Infants')
  AND pv.last_date < CURRENT_DATE - INTERVAL '6 months'
ORDER BY days_not_updated DESC, w.w_id;


-- ============================================================
-- DELETE QUERIES (3 total)
-- ============================================================

-- DELETE 1:
-- מחיקת פריטי הזמנה (ORDER_ITEMS) שניתנה עליהם הנחה מעל 30%
-- ושייכים להזמנות ישנות (לפני שנתיים) שעברו משלוח.
-- מסך GUI: לא מוצג ישירות - ניקוי ארכיון בלחיצת "Clean Archive" בהגדרות
-- המטרה: ניקוי נתוני ארכיון ישנים עם הנחות חריגות גבוהות.
DELETE FROM ORDER_ITEMS
WHERE discount_percent > 30
  AND order_id IN (
      SELECT order_id
      FROM STOCK_ORDERS
      WHERE order_date < CURRENT_DATE - INTERVAL '2 years'
        AND order_status = 'Delivered'
  );


-- DELETE 2:
-- מחיקת ווריאציות מוצר שמלאית 0 ואשר המוצר האב שלהן לא הוזמן מעולם.
-- מסך GUI: "Inventory Live" - כפתור "Remove Dead Stock" בסינון כמות 0
-- המטרה: ניקוי ווריאציות "מת" שאף פעם לא נכנסו לשרשרת ההזמנות.
DELETE FROM PRODUCT_VARIANTS
WHERE quantity_on_hand = 0
  AND v_id NOT IN (
      SELECT DISTINCT v_id
      FROM ORDER_ITEMS
  );


-- DELETE 3:
-- מחיקת ספקים שאין להם שום הזמנות פעילות (Pending/Shipped) ואחרון ההזמנות שלהם
-- היה לפני יותר מ-3 שנים.
-- מסך GUI: "Procurement & Supplier Portal" - כפתור "Remove Inactive" בכרטיסיית Inactive Suppliers
-- המטרה: ניקוי ספקים לא פעילים מהמערכת.
DELETE FROM SUPPLIERS
WHERE s_id NOT IN (
    SELECT DISTINCT s_id
    FROM STOCK_ORDERS
    WHERE order_status IN ('Pending', 'Shipped')
)
  AND s_id IN (
    SELECT s_id
    FROM STOCK_ORDERS
    GROUP BY s_id
    HAVING MAX(order_date) < CURRENT_DATE - INTERVAL '3 years'
);


-- ============================================================
-- UPDATE QUERIES (3 total)
-- ============================================================

-- UPDATE 1:
-- עדכון סטטוס הזמנות מ-'Shipped' ל-'Delivered' כאשר תאריך האספקה הצפוי עבר.
-- מסך GUI: "Procurement & Supplier Portal" - כפתור "Confirm & Sync Stock" בפירוט הזמנה
-- המטרה: סנכרון אוטומטי של הזמנות שעברו את תאריך האספקה הצפוי.
UPDATE STOCK_ORDERS
SET order_status = 'Delivered'
WHERE order_status = 'Shipped'
  AND expected_delivery < CURRENT_DATE;


-- UPDATE 2:
-- הפחתה של 10% במחיר מוצרים מסוימים (מותג H&M וקטגוריה של נעליים/אביזרים)
-- שלא הוזמנו בשישה חודשים האחרונים - מבצע לסחורה תקועה.
-- מסך GUI: "Product Catalog" - שדה Price מעודכן לאחר הפעלת "Slow Movers Discount"
-- המטרה: הורדת מחיר מוצרים עם מכירות איטיות לעידוד רכישה מחדש.
UPDATE PRODUCTS
SET p_price = ROUND(p_price * 0.90, 2)
WHERE p_brand = 'H&M'
  AND p_id NOT IN (
      SELECT DISTINCT p.p_id
      FROM PRODUCTS p
      JOIN PRODUCT_VARIANTS pv ON p.p_id = pv.p_id
      JOIN ORDER_ITEMS oi      ON pv.v_id = oi.v_id
      JOIN STOCK_ORDERS so     ON oi.order_id = so.order_id
      WHERE so.order_date >= CURRENT_DATE - INTERVAL '6 months'
  );


-- UPDATE 3:
-- עדכון שם מנהל המחסן ומספר טלפון עבור מחסנים שקיבלו הזמנה אחרי ינואר 2024
-- ושיש להם יותר מ-100 ווריאציות שונות.
-- מסך GUI: "Warehouse Network" - עמודת Manager מעודכנת
-- המטרה: עדכון רשומות ניהוליות על בסיס קריטריוני פעילות לאחרונה.
UPDATE WAREHOUSES
SET manager_name = 'Senior Manager - ' || manager_name
WHERE w_id IN (
    SELECT DISTINCT pv.w_id
    FROM PRODUCT_VARIANTS pv
    JOIN ORDER_ITEMS oi ON pv.v_id = oi.v_id
    JOIN STOCK_ORDERS so ON oi.order_id = so.order_id
    WHERE so.order_date > '2024-01-01'
    GROUP BY pv.w_id
    HAVING COUNT(DISTINCT pv.v_id) > 100
);
