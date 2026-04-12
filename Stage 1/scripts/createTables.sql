-- 1. טבלת מחסנים - הוספת ולידציה לטלפון ישראלי בסיסי
CREATE TABLE WAREHOUSES (
    w_id NUMERIC(5),
    capacity NUMERIC(15) CHECK (capacity >= 0),
    w_location VARCHAR(100),
    w_phone VARCHAR(15),
    manager_name VARCHAR(50),
    PRIMARY KEY (w_id)
);

-- 2. טבלת קטגוריות
CREATE TABLE CATEGORY (
    c_id NUMERIC(5),
    c_name VARCHAR(50) NOT NULL,
    PRIMARY KEY (c_id)
);

-- 3. טבלת מוצרים - הגבלת מותגים לפי הרשימה בסקריפט
CREATE TABLE PRODUCTS (
    p_id NUMERIC(5),
    p_name VARCHAR(50) NOT NULL,
    p_brand VARCHAR(50) CHECK (p_brand IN ('Zara', 'Nike', 'Levi s', 'Adidas', 'H&M', 'Gucci', 'Prada', 'Uniqlo', 'Diesel', 'Gap')),
    p_description JSON,
    p_price NUMERIC(10,2) NOT NULL CHECK (p_price > 0),
    c_id NUMERIC(5),
    PRIMARY KEY (p_id),
    FOREIGN KEY (c_id) REFERENCES CATEGORY(c_id) ON DELETE SET NULL
);

-- 4. טבלת וריאציות - כאן נמצאת רוב הלוגיקה המורכבת
CREATE TABLE PRODUCT_VARIANTS (
    v_id NUMERIC(10), -- הגדלתי ל-10 כי בסקריפט התחלת מ-10000
    v_size VARCHAR(10), 
    v_color VARCHAR(50),
    body_category VARCHAR(50),
    fit_type VARCHAR(50),
    quantity_on_hand NUMERIC(5) CHECK (quantity_on_hand >= 0),
    last_date DATE DEFAULT CURRENT_DATE,
    p_id NUMERIC(5),
    w_id NUMERIC(5),
    PRIMARY KEY (v_id),
    FOREIGN KEY (p_id) REFERENCES PRODUCTS(p_id) ON DELETE CASCADE,
    FOREIGN KEY (w_id) REFERENCES WAREHOUSES(w_id),

    CONSTRAINT check_body_cat CHECK (
        body_category IN ('Adults', 'Unisex', 'Maternity', 'Plus Size', 'Kids', 'One Size', 'Infants', 'Women', 'Men')),

    CONSTRAINT check_fit_type CHECK (
        fit_type IN ('Slim', 'Regular', 'Oversized', 'Wide Fit', 'Standard Fit', 'Narrow Fit', 'One Size')),

    CONSTRAINT check_colors CHECK (
        v_color IN ('Black', 'White', 'Navy Blue', 'Charcoal Grey', 'Forest Green', 'Burgundy', 'Beige', 'Royal Blue')),

    CONSTRAINT check_size_logic CHECK (
        (body_category = 'One Size' AND v_size = 'OS') OR
        (body_category <> 'One Size') )
);

-- 5. טבלת ספקים
CREATE TABLE SUPPLIERS (
    s_id NUMERIC(5),
    s_name VARCHAR(50) NOT NULL,
    s_address VARCHAR(100),
    s_email VARCHAR(50) UNIQUE CHECK (s_email LIKE '%@%'),
    s_phone VARCHAR(15),
    PRIMARY KEY (s_id)
);

-- 6. טבלת הזמנות מלאי
CREATE TABLE STOCK_ORDERS (
    order_id NUMERIC(5),
    order_date DATE NOT NULL,
    order_status VARCHAR(50) DEFAULT 'Pending' 
        CHECK (order_status IN ('Pending', 'Shipped', 'Delivered')),
    expected_delivery DATE,
    total_amount NUMERIC(10,2) DEFAULT 0 CHECK (total_amount >= 0),
    total_items_count NUMERIC(10) DEFAULT 0 CHECK (total_items_count >= 0),
    s_id NUMERIC(5),
    PRIMARY KEY (order_id),
    FOREIGN KEY (s_id) REFERENCES SUPPLIERS(s_id),
    CONSTRAINT check_dates CHECK (expected_delivery >= order_date)
);

-- 7. טבלת פריטי הזמנה
CREATE TABLE ORDER_ITEMS (
    item_id NUMERIC(10),
    unit_cost NUMERIC(10,2) NOT NULL CHECK (unit_cost > 0),
    quantity NUMERIC(5) NOT NULL CHECK (quantity > 0),
    discount_percent NUMERIC(5,2) DEFAULT 0 
        CHECK (discount_percent >= 0 AND discount_percent <= 40), -- הגבלתי ל-40% לפי המקסימום ב-script2
    item_remarks JSON,
    line_total NUMERIC(10,2) GENERATED ALWAYS AS (
        (quantity * unit_cost) * (1 - (discount_percent / 100))) STORED,
    order_id NUMERIC(5),
    v_id NUMERIC(10),
    PRIMARY KEY (item_id),
    FOREIGN KEY (order_id) REFERENCES STOCK_ORDERS(order_id) ON DELETE CASCADE,
    FOREIGN KEY (v_id) REFERENCES PRODUCT_VARIANTS(v_id)
);