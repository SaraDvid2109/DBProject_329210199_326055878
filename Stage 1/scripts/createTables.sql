CREATE TABLE WAREHOUSES
(
  w_id NUMERIC(5),
  capacity NUMERIC(15) CHECK (capacity >= 0),
  w_location VARCHAR(100),
  w_phone VARCHAR(15),
  manager_name VARCHAR(50),
  PRIMARY KEY (w_id)
);

CREATE TABLE CATEGORY
(
  c_id NUMERIC(5),
  c_name VARCHAR(50),
  PRIMARY KEY (c_id)
);

CREATE TABLE PRODUCTS
(
  p_id NUMERIC(5),
  p_name VARCHAR(50),
  p_brand VARCHAR(50),
  p_description JSON,
  p_price NUMERIC(10,2) NOT NULL CHECK (p_price > 0),
  c_id NUMERIC(5),
  PRIMARY KEY (p_id),
  FOREIGN KEY (c_id) REFERENCES CATEGORY(c_id) ON DELETE SET NULL
);

CREATE TABLE PRODUCT_VARIANTS
(
  v_id NUMERIC(5),
  v_size CHAR(5),
  v_color VARCHAR(50),
  body_category VARCHAR(50),
  fit_type VARCHAR(50),
  quantity_on_hand NUMERIC(5) CHECK (quantity_on_hand >= 0),
  last_date DATE,
  p_id NUMERIC(5),
  w_id NUMERIC(5),
  PRIMARY KEY (v_id),
  FOREIGN KEY (p_id) REFERENCES PRODUCTS(p_id) ON DELETE CASCADE,
  FOREIGN KEY (w_id) REFERENCES WAREHOUSES(w_id)
);

CREATE TABLE SUPPLIERS
(
  s_id NUMERIC(5),
  s_name VARCHAR(50),
  s_address VARCHAR(100),
  s_email VARCHAR(50),
  s_phone VARCHAR(15),
  PRIMARY KEY (s_id)
);

CREATE TABLE STOCK_ORDERS
(
  order_id NUMERIC(5),
  order_date DATE,
  order_status VARCHAR(50),
  expected_delivery DATE,
  total_amount NUMERIC(10,2) CHECK (total_amount > 0),
  total_itmes_count NUMERIC(5) CHECK (total_itmes_count > 0),
  s_id NUMERIC(5),
  PRIMARY KEY (order_id),
  FOREIGN KEY (s_id) REFERENCES SUPPLIERS(s_id),
  CONSTRAINT check_dates CHECK (expected_delivery >= order_date)
);

CREATE TABLE ORDER_ITEMS
(
  item_id NUMERIC(5),
  unit_cost NUMERIC(10,2) CHECK (unit_cost > 0),
  quantity NUMERIC(5) CHECK (quantity > 0),
  discount_percent NUMERIC(5,2) DEFAULT 0 CHECK (discount_percent BETWEEN 0 AND 100),
  item_remarks JSON,
  line_total NUMERIC(10,2) CHECK (line_total > 0),
  order_id NUMERIC(5),
  v_id NUMERIC(5),
  PRIMARY KEY (item_id),
  FOREIGN KEY (order_id) REFERENCES STOCK_ORDERS(order_id) ON DELETE CASCADE,
  FOREIGN KEY (v_id) REFERENCES PRODUCT_VARIANTS(v_id)
);
