# ClothoHub: Inventory & Procurement System

## Project Information
* **Prepared by:** Ayala Biton, Sara David
* **System Name:** ClothoHub
* **Module:** Inventory & Supplier Procurement Management


## Table of Contents
- [Stage 1: Design and Build the Database](#stage-1-design-and-build-the-database)
  - [Introduction](#introduction)
  - [AI-Generated Prototype](#ai-generated-prototype)
  - [Logical Design](#logical-design)
  - [Data Dictionary](#data-dictionary)
  - [SQL Scripts](#sql-scripts)
  - [Data Population Methods](#data-population-methods)
  - [Backup & Recovery](#backup--recovery)
- [Stage 2: Queries, Constraints & Indexes](#stage-2-queries-constraints--indexes)
  - [SELECT Queries (Dual-Form)](#select-queries-dual-form)
  - [SELECT Queries (Single-Form)](#select-queries-single-form)
  - [DELETE Queries](#delete-queries)
  - [UPDATE Queries](#update-queries)
  - [Rollback & Commit](#rollback--commit)
  - [Constraints](#constraints)
  - [Indexes](#indexes)


## Introduction
The **ClothoHub Database** is a comprehensive procurement and inventory management system for fashion retailers. 
It ensures a seamless connection between global suppliers, central warehouses, and individual product variants, 
enabling real-time stock tracking and efficient purchase order management.

#### Purpose of the Database
This database serves as a reliable solution for fashion enterprises to:
- **Manage Product Variants:** Track complex combinations of sizes and colors across multiple locations.
- **Optimize Procurement:** Bridge the gap between retailers and manufacturers by managing supplier data and multi-item stock orders.
- **Coordinate Warehousing:** Monitor storage capacity and location data for strategic distribution.
- **Maintain Financial Records:** Store historical unit costs within orders to ensure data accuracy despite price fluctuations.

#### Potential Use Cases
- **Logistics Managers** can monitor stock levels, receive "Low Stock" alerts, and manage warehouse capacity.
- **Procurement Officers** can generate stock orders, select specific variants for replenishment, and track supplier deliveries.
- **Executive Management** can gain high-level insights into total stock value and recent business activity through a centralized dashboard.


## AI-Generated Prototype
### System Screens
Based on our Top-Down analysis, we designed main UI screens using Google AI Studio to visualize the system's final interface.

* **[View Characterization](./Stage%201/AI_Studio_Characterization.pdf)**
* **[Live Demo (AI Studio Link)](https://ai.studio/apps/cb8ad709-f7b1-437a-82e3-774b19282ca4)**


## Logical Design
###  ERD (Entity-Relationship Diagram) & DSD (Data Structure Diagram)
Our database is designed to **3NF (Third Normal Form)** to ensure data integrity and zero redundancy.

| Type | Diagram |
| :--- | :--- |
| **ERD** | ![ERD](./Stage%201/ERDAndDSTFiles/ERD_Diagram.png) |
| **DSD** | ![DSD](./Stage%201/ERDAndDSTFiles/DSD_Schema1.png) |


## Data Dictionary
Detailed specification of the database tables, fields, and constraints.

#### 1. WAREHOUSES Table
**Role:** Manages the storage locations and inventory capacities across the chain.
| Column Name | Data Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| **w_id** | NUMERIC(5) | PRIMARY KEY | Unique identifier for the warehouse. |
| **capacity** | NUMERIC(15) | CHECK (>= 0) | Maximum storage volume capacity. |
| **w_location** | VARCHAR(100) | - | Physical address or city of the warehouse. |
| **w_phone** | VARCHAR(15) | - | Contact phone number for the location. |
| **manager_name**| VARCHAR(50) | - | Name of the person managing the warehouse. |

#### 2. CATEGORY Table
**Role:** Defines the main product departments (e.g., Men's Wear, Shoes).
| Column Name | Data Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| **c_id** | NUMERIC(5) | PRIMARY KEY | Unique identifier for the category. |
| **c_name** | VARCHAR(50) | NOT NULL | Name of the department. |

#### 3. PRODUCTS Table
**Role:** Stores the core product catalog, including branding and base pricing.
| Column Name | Data Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| **p_id** | NUMERIC(5) | PRIMARY KEY | Unique identifier for the base product. |
| **p_name** | VARCHAR(50) | NOT NULL | Marketing name of the product. |
| **p_brand** | VARCHAR(50) | CHECK (List) | Brand name (Zara, Nike, Levi's, Adidas, etc.). |
| **p_description**| JSON | - | Metadata and technical specifications in JSON format. |
| **p_price** | NUMERIC(10,2)| NOT NULL, >0 | Base retail price of the product. |
| **c_id** | NUMERIC(5) | FOREIGN KEY | Reference to the CATEGORY table. |

#### 4. PRODUCT_VARIANTS Table
**Role:** The stock matrix, connecting specific sizes, colors, and fit types to warehouses.
| Column Name | Data Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| **v_id** | NUMERIC(10) | PRIMARY KEY | Unique SKU for a specific size/color combination. |
| **v_size** | VARCHAR(10) | - | Size value (e.g., S, M, XL or numeric values). |
| **v_color** | VARCHAR(50) | CHECK (List) | Color name (Restricted to core color list). |
| **body_category**| VARCHAR(50) | CHECK (List) | Target audience (Adults, Men, Kids, Infants, etc.). |
| **fit_type** | VARCHAR(50) | CHECK (List) | Style of fit (Slim, Regular, Oversized, etc.). |
| **quantity_on_hand**| NUMERIC(5) | CHECK (>= 0) | Current stock level available in the warehouse. |
| **last_date** | DATE | DEFAULT TODAY | Last update date for the stock level. |
| **p_id** | NUMERIC(5) | FOREIGN KEY | Reference to the parent product. |
| **w_id** | NUMERIC(5) | FOREIGN KEY | Reference to the storage warehouse. |

#### 5. SUPPLIERS Table
**Role:** Stores contact information for manufacturers and third-party vendors.
| Column Name | Data Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| **s_id** | NUMERIC(5) | PRIMARY KEY | Unique identifier for the supplier. |
| **s_name** | VARCHAR(50) | NOT NULL | Official company name of the supplier. |
| **s_address** | VARCHAR(100) | - | Office or factory physical address. |
| **s_email** | VARCHAR(50) | UNIQUE, CHECK | Verified email address containing '@'. |
| **s_phone** | VARCHAR(15) | - | Professional contact phone number. |

#### 6. STOCK_ORDERS Table
**Role:** Purchase order headers for tracking inventory replenishment requests.
| Column Name | Data Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| **order_id** | NUMERIC(5) | PRIMARY KEY | Unique identifier for the purchase order. |
| **order_date** | DATE | NOT NULL | Date when the order was placed. |
| **order_status** | VARCHAR(50) | CHECK (List) | Current status (Pending, Shipped, Delivered). |
| **expected_delivery**| DATE | CHECK (>=Date)| Anticipated delivery date from the supplier. |
| **total_amount** | NUMERIC(10,2)| DEFAULT 0 | Total financial cost of the entire order. |
| **total_items_count**| NUMERIC(10) | DEFAULT 0 | Total quantity sum of all items in the order. |
| **s_id** | NUMERIC(5) | FOREIGN KEY | Link to the providing SUPPLIER. |

#### 7. ORDER_ITEMS Table
**Role:** Detailed line items within a stock order, linking orders to product variants.
| Column Name | Data Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| **item_id** | NUMERIC(10) | PRIMARY KEY | Unique identifier for the specific line item. |
| **unit_cost** | NUMERIC(10,2)| NOT NULL, >0 | Purchase price per unit at the time of order. |
| **quantity** | NUMERIC(5) | NOT NULL, >0 | Number of units ordered for this variant. |
| **discount_percent**| NUMERIC(5,2)| CHECK (0-40) | Discount rate applied (Max 40%). |
| **item_remarks** | JSON | - | Specific notes or technical details for the item. |
| **line_total** | NUMERIC(10,2)| GENERATED | Automated total: (Qty * Cost) * (1 - Discount). |
| **order_id** | NUMERIC(5) | FOREIGN KEY | Reference to the parent STOCK_ORDER. |
| **v_id** | NUMERIC(10) | FOREIGN KEY | Reference to the specific variant ordered. |


## SQL Scripts
Provide the following SQL scripts:

- **Create Tables Script** - The SQL script for creating the database tables is available in the repository:                                   
  **[View Create Tables](./Stage%201/scripts/createTables.sql)**

- **Drop Tables Script** - The SQL script for droping all tables is available in the repository:  
  **[View Drop Tables](./Stage%201/scripts/dropTables.sql)**
  
- **Insert Data Script** - The SQL script for insert data to the database tables is available in the repository:  
  **[View Insert Data](./Stage%201/scripts/insertTables.sql)**

- **Select All Data Script**  - The SQL script for selectAll tables is available in the repository:  
   **[View Select All](./Stage%201/scripts/selectAll.sql)**

  
## Data Population Methods

#### First tool: using [Mockaroo](https://www.mockaroo.com/) to create csv files
Used for generating standardized data for logistical entities.
##### Entering data to **Warehouses** table:
  
- **Configuring data on Mockaroo:**
![Mockaroo Config](./Stage%201/mockarooFiles/warehouses_data_MOCK_DATA_WEB.png)

- **Importing csv to Database:**
![pgAdmin Import](./Stage%201/mockarooFiles/warehouses_data_IMPORT.png)

- **Results for `SELECT COUNT(*) FROM Warehouses;`:**
  
![Warehouse Count](./Stage%201/mockarooFiles/warehouses.png)

**[View warehouses_data](./Stage%201/mockarooFiles/warehouses_data.csv)**


#### Second tool: CSV / Direct Data Import
Used for importing business entities from prepared datasets.
##### Entering data to **Suppliers** table:
- **Method:** Manually verified csv records imported via pgAdmin Import tool.
  
- **Data Source (Excel/CSV):**
![Suppliers Excel](./Stage%201/DataImportFiles/suppliers_EXCEL_CSV.png)

- **Import Process:**
![Suppliers Import](./Stage%201/DataImportFiles/suppliers_IMPORT.png)

- **Results in Database:**
![Suppliers Table](./Stage%201/DataImportFiles/suppliers.png)

**[View suppliers_data](./Stage%201/DataImportFiles/suppliers_data.csv)**


#### Third tool: Python Scripts (Advanced Logic)
Used for large-scale tables requiring complex dependencies and the `Faker` library.
##### Generating Data for Core Tables:
- **Products & Variants:** Ensuring every product has a full size/color matrix.
- **Orders & Items:** Automated generation of stock orders with randomized logic.

**Execution Results (Database Counts):**

**Execution Results:**
- **Products:**
![Products Count](./Stage%201/Programing/products.png)

- **Product Variants:**
![Variants Count](./Stage%201/Programing/product_variants.png)

- **Stock Orders:**
![Stock Orders Count](./Stage%201/Programing/stock_orders.png)

- **Order Items:**
![Order Items Count](./Stage%201/Programing/order_items.png)

**[View script1](./Stage%201/Programing/script1.py)** | **[View script2](./Stage%201/Programing/script2.py)**


#### Fourth method: Direct SQL `INSERT` Commands
Used for fixed, pre-defined business categories where manual control over the data was required.
##### Entering data to **Category** table:
- **Method:** Executing a series of SQL `INSERT` statements to define the store's departments.
  
- **SQL Implementation:**
![Category SQL](./Stage%201/SQLInsert/Category_SQL_INSERT%20.png)

- **Results in Database:**
![Category Results](./Stage%201/SQLInsert/Category.png)

**[View category_data](./Stage%201/SQLInsert/category_data.sql)** 



## Backup & Recovery
Ensuring data safety is a core part of the system's maintenance.

* **Data Backup:** We performed a full "Plain Text" SQL backup, exporting both the schema (tables, triggers) and the populated data.
* **Data Recovery:** The system can be fully restored using the pgAdmin Restore tool or by executing the generated `.sql` script in the Query Tool.
* **[View Backup File](./Stage%201/backup/stage1_full_backup.sql)**


---

# Stage 2: Queries, Constraints & Indexes

## Stage 2 Files
> All files are located in the **`שלב ב/`** folder (submission folder) and mirrored in `Stage 2/`.

| File | Description |
|:-----|:------------|
| **[Queries.sql](./שלב%20ב/Queries.sql)** | 8 SELECT (4 בשתי צורות) + 3 DELETE + 3 UPDATE |
| **[Constraints.sql](./שלב%20ב/Constraints.sql)** | 3 אילוצים חדשים via ALTER TABLE |
| **[RollbackCommit.sql](./שלב%20ב/RollbackCommit.sql)** | הדגמת ROLLBACK & COMMIT |
| **[Index.sql](./שלב%20ב/Index.sql)** | 3 אינדקסים עם EXPLAIN ANALYZE לפני/אחרי |
| **[Report.md](./שלב%20ב/Report.md)** | דוח הסברים — מוטיבציה ותועלת לאינדקסים ואילוצים |
| **backup2** | Full database backup after Stage 2 changes |

---

## SELECT Queries (Dual-Form)
> Each of the following 4 queries is written in **two forms**. An efficiency comparison is provided for each pair.

---

### Query 1 — ערך מלאי כולל לפי מחסן (Warehouse Stock Value)

**תיאור:** מחשבת את ערך המלאי הכולל בכל מחסן, מספר ווריאציות המוצרים המאוחסנות, ופרטי המנהל. מאפשרת לניהול לדעת אילו מחסנים מחזיקים סחורה בעלת ערך גבוה.

**שימוש בממשק:** מסך "Warehouse Dashboard" — טבלת סיכום ערך מלאי לפי מחסן.

**צורה א' — JOIN ישיר:**
```sql
SELECT
    w.w_id, w.manager_name, w.w_location,
    COUNT(DISTINCT pv.v_id)             AS variant_count,
    SUM(pv.quantity_on_hand * p.p_price) AS total_stock_value
FROM WAREHOUSES w
JOIN PRODUCT_VARIANTS pv ON w.w_id = pv.w_id
JOIN PRODUCTS p           ON pv.p_id = p.p_id
GROUP BY w.w_id, w.manager_name, w.w_location
ORDER BY total_stock_value DESC;
```

**צורה ב' — Correlated Subquery:**
```sql
SELECT
    w.w_id, w.manager_name, w.w_location,
    (SELECT COUNT(DISTINCT pv2.v_id) FROM PRODUCT_VARIANTS pv2
     WHERE pv2.w_id = w.w_id)                    AS variant_count,
    (SELECT COALESCE(SUM(pv3.quantity_on_hand * p2.p_price), 0)
     FROM PRODUCT_VARIANTS pv3
     JOIN PRODUCTS p2 ON pv3.p_id = p2.p_id
     WHERE pv3.w_id = w.w_id)                    AS total_stock_value
FROM WAREHOUSES w
ORDER BY total_stock_value DESC;
```

**השוואת יעילות:**
| | צורה א' (JOIN) | צורה ב' (Correlated Subquery) |
|:--|:--|:--|
| **מספר סריקות** | סריקה אחת של כל הטבלאות | N סריקות — אחת לכל מחסן |
| **אופטמיזציה** | PostgreSQL מבצע Hash Join + Group By | מריצה תת-שאילתה לכל שורה |
| **יעיל יותר** | ✅ **צורה א'** | ❌ יקר עם הגדלת מחסנים |

---

### Query 2 — ספקים פעילים רבעון נוכחי (Active Suppliers This Quarter)

**תיאור:** מציאת ספקים שביצעו לפחות הזמנה אחת ברבעון הנוכחי, כולל ספירת הזמנות, סכום כולל, ותאריך ההזמנה הראשונה.

**שימוש בממשק:** מסך "Supplier Management" — פאנל "Active This Quarter" לצורך ניהול משא ומתן.

**צורה א' — JOIN + HAVING:**
```sql
SELECT s.s_id, s.s_name, s.s_email,
    COUNT(so.order_id)  AS orders_this_quarter,
    SUM(so.total_amount) AS total_value,
    EXTRACT(YEAR  FROM MIN(so.order_date)) AS first_order_year,
    EXTRACT(MONTH FROM MIN(so.order_date)) AS first_order_month
FROM SUPPLIERS s
JOIN STOCK_ORDERS so ON s.s_id = so.s_id
WHERE so.order_date >= DATE_TRUNC('quarter', CURRENT_DATE)
GROUP BY s.s_id, s.s_name, s.s_email
HAVING COUNT(so.order_id) >= 1
ORDER BY total_value DESC;
```

**צורה ב' — IN עם Subquery:**
```sql
SELECT s.s_id, s.s_name, s.s_email, ...
FROM SUPPLIERS s
JOIN STOCK_ORDERS so ON s.s_id = so.s_id
WHERE s.s_id IN (
    SELECT DISTINCT s2.s_id FROM SUPPLIERS s2
    JOIN STOCK_ORDERS so2 ON s2.s_id = so2.s_id
    WHERE so2.order_date >= DATE_TRUNC('quarter', CURRENT_DATE)
)
GROUP BY s.s_id, s.s_name, s.s_email;
```

**השוואת יעילות:**
| | צורה א' (JOIN) | צורה ב' (IN + Subquery) |
|:--|:--|:--|
| **כפל סריקה** | סריקה אחת של STOCK_ORDERS | STOCK_ORDERS נסרקת פעמיים |
| **Materialization** | אין | תת-השאילתה עלולה להיות materialized |
| **יעיל יותר** | ✅ **צורה א'** | ❌ כפל עבודה |

---

### Query 3 — התראת Low Stock לפי מוצר (Low Stock Alert)

**תיאור:** מוצרים שהכמות הממוצעת בכל ווריאציותיהם נמוכה מ-50, מפורטים לפי קטגוריה ומותג, עם תאריך עדכון אחרון מפוצל לפי יום/חודש/שנה.

**שימוש בממשק:** מסך "Inventory Alerts" — רשימת מוצרים לרכישה דחופה.

**צורה א' — GROUP BY + HAVING ישיר:**
```sql
SELECT p.p_id, p.p_name, p.p_brand, c.c_name AS category,
    COUNT(pv.v_id)                      AS variant_count,
    ROUND(AVG(pv.quantity_on_hand), 2)  AS avg_qty,
    MIN(pv.quantity_on_hand)            AS min_qty,
    EXTRACT(YEAR  FROM MAX(pv.last_date)) AS last_update_year,
    EXTRACT(MONTH FROM MAX(pv.last_date)) AS last_update_month,
    EXTRACT(DAY   FROM MAX(pv.last_date)) AS last_update_day
FROM PRODUCTS p
JOIN PRODUCT_VARIANTS pv ON p.p_id = pv.p_id
JOIN CATEGORY c          ON p.c_id = c.c_id
GROUP BY p.p_id, p.p_name, p.p_brand, c.c_name
HAVING AVG(pv.quantity_on_hand) < 50
ORDER BY avg_qty ASC;
```

**צורה ב' — Derived Table (subquery in FROM):**
```sql
SELECT sub.p_id, sub.p_name, sub.p_brand, c.c_name AS category, ...
FROM (
    SELECT p2.p_id, p2.p_name, p2.p_brand, p2.c_id,
        COUNT(pv2.v_id)                     AS variant_count,
        ROUND(AVG(pv2.quantity_on_hand), 2) AS avg_qty, ...
    FROM PRODUCTS p2 JOIN PRODUCT_VARIANTS pv2 ON p2.p_id = pv2.p_id
    GROUP BY p2.p_id, p2.p_name, p2.p_brand, p2.c_id
    HAVING AVG(pv2.quantity_on_hand) < 50
) sub
JOIN CATEGORY c ON sub.c_id = c.c_id;
```

**השוואת יעילות:**
| | צורה א' (GROUP BY ישיר) | צורה ב' (Derived Table) |
|:--|:--|:--|
| **Temp Result** | אין | יוצרת temp result set בזיכרון |
| **Push-down** | PostgreSQL מבצע HAVING push-down | מוגבל בסביבת derived table |
| **יעיל יותר** | ✅ **צורה א'** | ❌ overhead של result materialization |

---

### Query 4 — דוח חודשי לפי ספק (Monthly BI Report)

**תיאור:** ניתוח הזמנות שנשלחו/נמסרו לפי חודש ושנה וספק: ספירת הזמנות, הכנסה, ממוצע ימי אספקה, וסה"כ פריטים. משמש לדוח BI לניהול בכיר.

**שימוש בממשק:** מסך "Executive Dashboard" — גרף מגמות רכישה חודשיות.

**צורה א' — GROUP BY ישיר:**
```sql
SELECT
    EXTRACT(YEAR  FROM so.order_date) AS order_year,
    EXTRACT(MONTH FROM so.order_date) AS order_month,
    s.s_name,
    COUNT(so.order_id)                     AS orders_count,
    SUM(so.total_amount)                   AS monthly_revenue,
    ROUND(AVG(so.expected_delivery - so.order_date), 1) AS avg_delivery_days
FROM STOCK_ORDERS so
JOIN SUPPLIERS s ON so.s_id = s.s_id
WHERE so.order_status IN ('Shipped', 'Delivered')
GROUP BY EXTRACT(YEAR FROM so.order_date), EXTRACT(MONTH FROM so.order_date), s.s_name
ORDER BY order_year DESC, order_month DESC, monthly_revenue DESC;
```

**צורה ב' — CTE (WITH clause):**
```sql
WITH monthly_orders AS (
    SELECT EXTRACT(YEAR FROM so.order_date) AS order_year,
           EXTRACT(MONTH FROM so.order_date) AS order_month,
           so.s_id, COUNT(so.order_id) AS orders_count, ...
    FROM STOCK_ORDERS so
    WHERE so.order_status IN ('Shipped', 'Delivered')
    GROUP BY EXTRACT(YEAR FROM so.order_date), EXTRACT(MONTH FROM so.order_date), so.s_id
)
SELECT mo.order_year, mo.order_month, s.s_name, ...
FROM monthly_orders mo
JOIN SUPPLIERS s ON mo.s_id = s.s_id;
```

**השוואת יעילות:**
| | צורה א' (GROUP BY) | צורה ב' (CTE) |
|:--|:--|:--|
| **PostgreSQL Behavior** | אופטמיזציה אוטומטית בשאילתה אחת | CTE לא-materialized (v12+) — שקול |
| **קריאות** | פחות קריאה | ✅ קריאה וניתנת לתחזוקה |
| **יעיל יותר (runtime)** | ✅ **צורה א'** (קמעונאית יותר) | שקול ב-v12+, אך גמיש יותר |

---

## SELECT Queries (Single-Form)

### Query 5 — ניתוח הנחות על פריטי הזמנה (Discount Analysis)
**תיאור:** מציאת פריטי הזמנות עם הנחה, חישוב הסכום שנחסך לעומת מחיר מלא, מפורט לפי מותג, צבע, גודל, ותאריך (יום/חודש/שנה).
**שימוש בממשק:** מסך "Order Items" — עמודת "Savings" בפירוט הזמנה.

**[View Full Query](./Stage%202/Queries.sql)**

---

### Query 6 — ספקים רדומים (Dormant Suppliers)
**תיאור:** ספקים שלא ביצעו הזמנה מעל שנה (או בכלל), כולל תאריך ההזמנה האחרונה מפוצל לחודש ושנה.
**שימוש בממשק:** מסך "Supplier Management" — כרטיסיית "Inactive Suppliers".

**[View Full Query](./Stage%202/Queries.sql)**

---

### Query 7 — TOP 5 ווריאציות פופולריות (Best Sellers)
**תיאור:** 5 הווריאציות (צבע+גודל) שהוזמנו הכי הרבה, עם סה"כ יחידות, הכנסה ותאריך הזמנה אחרון מפוצל.
**שימוש בממשק:** מסך "Inventory" — ווידג'ט "Top 5 Best Sellers".

**[View Full Query](./Stage%202/Queries.sql)**

---

### Query 8 — מלאי ילדים ישן (Stale Kids Inventory Alert)
**תיאור:** ווריאציות מוצרי ילדים/תינוקות שלא עודכנו מעל 6 חודשים, מפורטות לפי מחסן, מנהל, ותאריך עדכון אחרון (יום/חודש/שנה).
**שימוש בממשק:** מסך "Warehouse Dashboard" — לשונית "Stale Stock Alert".

**[View Full Query](./Stage%202/Queries.sql)**

---

## DELETE Queries

### DELETE 1 — מחיקת פריטי הזמנה ישנים עם הנחות חריגות
**תיאור:** מוחק פריטי ORDER_ITEMS עם הנחה מעל 30% המשתייכים להזמנות שנמסרו לפני יותר משנתיים.
> **לפני:** מוצגים פריטים עם discount_percent > 30 והזמנות ישנות  
> **אחרי:** אותם פריטים הוסרו מהמערכת

**[View DELETE 1](./Stage%202/Queries.sql)**

---

### DELETE 2 — ניקוי ווריאציות מלאי ריק ללא היסטוריית הזמנות
**תיאור:** מוחק ווריאציות עם quantity_on_hand = 0 שמעולם לא הופיעו בפריטי הזמנה — "מלאי מת".

**[View DELETE 2](./Stage%202/Queries.sql)**

---

### DELETE 3 — מחיקת ספקים לא פעילים
**תיאור:** מוחק ספקים ללא הזמנות פעילות (Pending/Shipped) שאחרון ההזמנות שלהם היה לפני יותר מ-3 שנים.

**[View DELETE 3](./Stage%202/Queries.sql)**

---

## UPDATE Queries

### UPDATE 1 — סנכרון סטטוס הזמנות Shipped → Delivered
**תיאור:** מעדכן הזמנות מ-`Shipped` ל-`Delivered` כאשר תאריך האספקה הצפוי כבר עבר.
> **לפני:** הזמנות בסטטוס Shipped עם expected_delivery < CURRENT_DATE  
> **אחרי:** אותן הזמנות עדכנו לסטטוס Delivered

**[View UPDATE 1](./Stage%202/Queries.sql)**

---

### UPDATE 2 — הפחתת מחיר מוצרי H&M שלא הוזמנו
**תיאור:** מוריד 10% ממחיר מוצרי H&M שלא נכללו בשום הזמנה בחצי השנה האחרונה — מבצע "סחורה תקועה".
> **לפני:** מחיר מוצרי H&M המקוריים  
> **אחרי:** מחיר מופחת ב-10% למוצרים הרלוונטיים

**[View UPDATE 2](./Stage%202/Queries.sql)**

---

### UPDATE 3 — עדכון כותרת מנהלי מחסנים פעילים
**תיאור:** מוסיף את הקידומת "Senior Manager - " לשם מנהלי מחסנים שקיבלו הזמנות אחרי ינואר 2024 ויש להם יותר מ-100 ווריאציות שונות.
> **לפני:** manager_name = "John Smith"  
> **אחרי:** manager_name = "Senior Manager - John Smith"

**[View UPDATE 3](./Stage%202/Queries.sql)**

---

## Rollback & Commit

**[View Full RollbackCommit.sql](./Stage%202/RollbackCommit.sql)**

### Demo A — ROLLBACK
| שלב | תיאור | מצב ה-DB |
|:----|:-------|:---------|
| **לפני** | SELECT מחירי H&M לפני העדכון | מחירים מקוריים |
| **תוך Transaction** | UPDATE מחיר ב-+15% | מחירים מוגדלים (עדיין לא committed) |
| **אחרי ROLLBACK** | DB חזר למצב הקודם | מחירים מקוריים בדיוק כמו לפני |

### Demo B — COMMIT
| שלב | תיאור | מצב ה-DB |
|:----|:-------|:---------|
| **לפני** | SELECT הזמנות Shipped שעברו תאריך אספקה | הזמנות בסטטוס Shipped |
| **תוך Transaction** | UPDATE → Delivered | הזמנות בסטטוס Delivered (לא committed) |
| **אחרי COMMIT** | שינויים קבועים | הזמנות נשארות Delivered גם לאחר סגירת חיבור |

---

## Constraints

**[View Full Constraints.sql](./Stage%202/Constraints.sql)**

### Constraint 1 — `chk_luxury_min_price` על PRODUCTS
**תיאור:** מוצרי Gucci ו-Prada חייבים לעלות לפחות 50 ש"ח.  
**מוטיבציה:** מניעת טעות הזנת מחיר זניח לפריטי יוקרה שעלולה לגרום להפסד עסקי.  
**בדיקת הפרה:** הכנסת מוצר Gucci במחיר 10 ← `ERROR: violates check constraint "chk_luxury_min_price"`

### Constraint 2 — `chk_max_delivery_gap` על STOCK_ORDERS
**תיאור:** תאריך אספקה צפוי לא יכול להיות יותר מ-365 יום מתאריך ההזמנה.  
**מוטיבציה:** מניעת טעות הקשה של שנים שגויות בתאריך האספקה.  
**בדיקת הפרה:** הכנסת הזמנה עם expected_delivery = today + 400 ← שגיאה.

### Constraint 3 — `chk_quantity_range` על ORDER_ITEMS
**תיאור:** כמות בפריט הזמנה חייבת להיות בין 1 ל-10,000.  
**מוטיבציה:** מניעת הכנסת כמות 0 (כשל לוגי) או כמות בלתי סבירה כמו 1,000,000 (טעות הקשה).  
**בדיקת הפרה:** quantity = 0 ← שגיאה. quantity = 15000 ← שגיאה.

---

## Indexes

**[View Full Index.sql](./Stage%202/Index.sql)**

### Index 1 — `idx_stock_orders_supplier_date` על STOCK_ORDERS(s_id, order_date)
**מוטיבציה:** שאילתות 2 ו-4 מחברות STOCK_ORDERS ← SUPPLIERS ומסננות לפי תאריך. ללא אינדקס, כל סינון תאריכים גורם ל-Sequential Scan מלא.  
**תועלת:** אינדקס מורכב מאפשר Index Range Scan — PostgreSQL ישירות יקפוץ לטווח התאריכים המתאים.  
**ציפיית שיפור:** קיצור משמעותי בשאילתות סינון חודשי/רבעוני. בטבלה עם 50,000 שורות: מ-~120ms ל-~8ms.

### Index 2 — `idx_variants_product_qty` על PRODUCT_VARIANTS(p_id, quantity_on_hand)
**מוטיבציה:** שאילתת Low-Stock (Query 3) מחשבת AVG ו-MIN על quantity_on_hand לכל p_id. ללא אינדקס: Seq Scan + Hash Aggregate על כל PRODUCT_VARIANTS.  
**תועלת:** Covering Index — הערכים p_id ו-quantity_on_hand זמינים ישירות מהאינדקס ללא גישה לטבלה הראשית.  
**ציפיית שיפור:** בטבלה עם 200,000 ווריאציות: מ-~300ms ל-~25ms.

### Index 3 — `idx_order_items_variant_order` על ORDER_ITEMS(v_id, order_id)
**מוטיבציה:** ORDER_ITEMS היא הטבלה הגדולה ביותר. שאילתות 5 ו-7 מחברות אותה עם PRODUCT_VARIANTS (v_id) ועם STOCK_ORDERS (order_id). ללא אינדקס: Nested Loop עם Seq Scan כפול.  
**תועלת:** מאפשר Hash Join / Merge Join יעיל בשני כיוונים של JOIN.  
**ציפיית שיפור:** בטבלה עם 500,000 שורות: מ-~800ms ל-~60ms.

