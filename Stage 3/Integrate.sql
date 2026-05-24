-- ==========================================
-- 0. הכנסת באקאפ אינטגרציה ומחיקת הטבלאות הלא נצרכות
-- ==========================================

DROP TABLE IF EXISTS required;
DROP TABLE IF EXISTS works_on;
DROP TABLE IF EXISTS supplied_by;
DROP TABLE IF EXISTS PRODUCT;
DROP TABLE IF EXISTS SUPPLIER;
DROP TABLE IF EXISTS model;
DROP TABLE IF EXISTS collection;


-- ==========================================
-- 1. הרחבת הטבלאות הקיימות (ALTER TABLE)
-- ==========================================

-- הוספת נתוני הקולקציה לטבלת המוצרים
ALTER TABLE PRODUCTS 
ADD COLUMN season VARCHAR(50), 
ADD COLUMN year NUMERIC(4);

-- הוספת זמן העבודה לטבלת הוריאציות
ALTER TABLE PRODUCT_VARIANTS 
ADD COLUMN work_time NUMERIC(10,2);

-- הוספת נתוני ספקים
ALTER TABLE SUPPLIERS 
ADD COLUMN rating NUMERIC(2),
ADD COLUMN type VARCHAR(50);


-- ==========================================
-- 2. שינוי שמות עמודות בטבלת MATERIAL
-- ==========================================

ALTER TABLE MATERIAL RENAME COLUMN material_id TO m_id;
ALTER TABLE MATERIAL RENAME COLUMN material_name TO m_name;


-- ==========================================
-- 3. שינוי שמות עמודות בטבלת EMPLOYEE
-- ==========================================

ALTER TABLE EMPLOYEE RENAME COLUMN employee_id TO e_id;
ALTER TABLE EMPLOYEE RENAME COLUMN employee_phone TO e_phone;

-- איחוד שמות העובד לעמודה אחת e_name
ALTER TABLE EMPLOYEE ADD COLUMN e_name VARCHAR(100);
UPDATE EMPLOYEE SET e_name = first_name || ' ' || last_name;
ALTER TABLE EMPLOYEE DROP COLUMN first_name;
ALTER TABLE EMPLOYEE DROP COLUMN last_name;


-- ==========================================
-- 4. הוספת מפתח זר ORDER_ITEMS → MATERIAL
-- ==========================================

ALTER TABLE ORDER_ITEMS
ADD COLUMN m_id INTEGER;

ALTER TABLE ORDER_ITEMS
ADD CONSTRAINT fk_order_material FOREIGN KEY (m_id) REFERENCES MATERIAL(m_id) ON DELETE SET NULL;


-- ==========================================
-- 5. עדכון אילוץ המותגים לאפשר את Nova
-- ==========================================

-- מחיקת האילוץ הישן (נוצר אוטומטית כחלק מ-CREATE TABLE)
ALTER TABLE PRODUCTS DROP CONSTRAINT IF EXISTS products_p_brand_check;

-- הוספת האילוץ המעודכן הכולל Nova
ALTER TABLE PRODUCTS
ADD CONSTRAINT products_p_brand_check
CHECK (p_brand IN ('Zara', 'Nike', 'Levi s', 'Adidas', 'H&M', 'Gucci', 'Prada', 'Uniqlo', 'Diesel', 'Gap', 'Nova'));


-- ==========================================
-- 6. יצירת 2 הקשרים החדשים
-- ==========================================

CREATE TABLE WORKS_ON (
    e_id INTEGER,
    v_id NUMERIC(10),
    hours NUMERIC(5,2) DEFAULT 0 CHECK (hours >= 0),
    PRIMARY KEY (e_id, v_id),
    FOREIGN KEY (e_id) REFERENCES EMPLOYEE(e_id) ON DELETE CASCADE,
    FOREIGN KEY (v_id) REFERENCES PRODUCT_VARIANTS(v_id) ON DELETE CASCADE
);

CREATE TABLE REQUIRED (
    m_id INTEGER,
    v_id NUMERIC(10),
    amount NUMERIC(10,2) NOT NULL CHECK (amount > 0),
    PRIMARY KEY (m_id, v_id),
    FOREIGN KEY (m_id) REFERENCES MATERIAL(m_id) ON DELETE CASCADE,
    FOREIGN KEY (v_id) REFERENCES PRODUCT_VARIANTS(v_id) ON DELETE CASCADE
);