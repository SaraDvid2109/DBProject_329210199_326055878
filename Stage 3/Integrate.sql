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
-- 2. שינוי שם טעמודה ויצירת מפתח זר
-- ==========================================

ALTER TABLE MATERIAL RENAME COLUMN material_id TO m_id;

-- 1. שינוי סוג הנתונים של העמודה בטבלת ההזמנות כדי שתתאים לטבלת חומרי הגלם
ALTER TABLE ORDER_ITEMS
ADD COLUMN m_id INTEGER;

-- 2. יצירת קשר המפתח הזר מחדש
ALTER TABLE ORDER_ITEMS
ADD CONSTRAINT fk_order_material FOREIGN KEY (m_id) REFERENCES MATERIAL(m_id) ON DELETE SET NULL;


-- ==========================================
-- 3. יצירת 2 הקשרים החדשים
-- ==========================================

CREATE TABLE WORKS_ON (
    e_id INTEGER,
    v_id NUMERIC(10),
    hours NUMERIC(5,2) DEFAULT 0 CHECK (hours >= 0),
    PRIMARY KEY (e_id, v_id),
    FOREIGN KEY (e_id) REFERENCES EMPLOYEE(employee_id) ON DELETE CASCADE,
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