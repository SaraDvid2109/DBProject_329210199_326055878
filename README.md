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

- [Stage 3: Integration & Views](#stage-3-integration--views)
  - [Stage 3 Files](#stage-3-files)
  - [The Other Department - Reverse Engineering](#the-other-department--reverse-engineering)
  - [Integration Design Decisions](#integration-design-decisions)
  - [Integration SQL Commands](#integration-sql-commands)
  - [Views & Queries](#views--queries)
  - [Backup](#backup)

- [Stage 4: PL/pgSQL Programming](#stage-4-plpgsql-programming)
  - [Stage 4 Files](#stage-4-files)
  - [Installation Order](#installation-order)
  - [Schema Changes (AlterTable)](#schema-changes-altertable)
  - [Functions](#functions)
  - [Procedures](#procedures)
  - [Triggers](#triggers)
  - [Main Programs](#main-programs)
  - [Programming Elements Matrix](#programming-elements-matrix)

- [Stage 5: GUI Application (Web Interface)](#stage-5-gui-application-web-interface)
  - [Stage 5 Files](#stage-5-files)
  - [Overview](#overview)
  - [Tech Stack](#tech-stack)
  - [Project Structure](#project-structure)
  - [Installation & Setup](#installation--setup)
  - [Architecture & Data Flow](#architecture--data-flow)
  - [System Features](#system-features)
  - [Advanced SQL Integration](#advanced-sql-integration)
  - [API Reference](#api-reference)
  - [Screenshots & Demonstrations](#screenshots--demonstrations)
  - [Troubleshooting](#troubleshooting)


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
* **[View Backup File](./Stage%201/backup/clothing_store_backup.sql)**

---

# Stage 2: Queries, Constraints & Indexes

## Stage 2 Files

| File | Description |
|:-----|:------------|
| **[Queries.sql](./Stage%202/Queries.sql)** | 8 SELECT queries (4 in dual-form) + 3 DELETE + 3 UPDATE |
| **[Constraints.sql](./Stage%202/Constraints.sql)** | 3 new constraints via ALTER TABLE |
| **[RollbackCommit.sql](./Stage%202/RollbackCommit.sql)** | ROLLBACK & COMMIT demonstration |
| **[Index.sql](./Stage%202/Index.sql)** | 3 indexes with EXPLAIN ANALYZE before/after |
| **[Report.md](./Stage%202/Report.md)** | Explanations report — motivation and benefits for indexes and constraints |
| **[backup](./Stage%202/backup/clothing_store_backup.sql)** | Full database backup after Stage 2 changes |


## SELECT Queries (Dual-Form)
Each of the following 4 queries is written in **two forms**. 
An efficiency comparison is provided for each pair.

### Query 1 — ערך מלאי כולל לפי מחסן (Warehouse Stock Value)
**Description:** מחשבת את ערך המלאי הכולל בכל מחסן, מספר ווריאציות המוצרים המאוחסנות, ופרטי המנהל. מאפשרת לניהול לדעת אילו מחסנים מחזיקים סחורה בעלת ערך גבוה.
**GUI Module:** "Warehouse Dashboard" screen — inventory value summary table per warehouse.

**Form A — Direct JOIN:**
```sql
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
```

<img width="1600" height="818" alt="WhatsApp Image 2026-04-26 at 14 07 30 (3)" src="https://github.com/user-attachments/assets/c3a94b05-a291-4aa7-9151-6920e8630863" />

**Form B — Correlated Subquery:**
```sql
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
```

<img width="1600" height="916" alt="WhatsApp Image 2026-04-26 at 14 07 30 (2)" src="https://github.com/user-attachments/assets/2fe53287-bc20-4c89-9e3f-9f0b95dc1bf2" />

**Efficiency Comparison:**
| | Form A (JOIN) | Form B (Correlated Subquery) |
|:--|:--|:--|
| **Scans** | Single scan of all tables | N scans — one per warehouse |
| **Optimization** | PostgreSQL uses Hash Join + Group By | Runs a subquery per row |
| **More Efficient** | **Form A** | Expensive as warehouse count grows |


### Query 2 — ספקים פעילים רבעון נוכחי (Active Suppliers This Quarter)
**Description:** מציאת ספקים שביצעו לפחות הזמנה אחת ברבעון הנוכחי, כולל ספירת הזמנות, סכום כולל, ותאריך ההזמנה הראשונה.
**GUI Module:** "Supplier Management" screen — "Active This Quarter" panel for negotiation management.

**Form A — JOIN + HAVING:**
```sql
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
```

<img width="1600" height="827" alt="WhatsApp Image 2026-04-26 at 14 07 30 (1)" src="https://github.com/user-attachments/assets/aa4f669e-8834-46ba-9722-3d633e42803b" />

**Form B — IN with Subquery:**
```sql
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
```

<img width="1600" height="818" alt="WhatsApp Image 2026-04-26 at 14 07 30" src="https://github.com/user-attachments/assets/c636b4c7-a698-4b76-984d-9897f99eb806" />

**Efficiency Comparison:**
| | Form A (JOIN) | Form B (IN + Subquery) |
|:--|:--|:--|
| **Duplicate Scan** | Single scan of STOCK_ORDERS | STOCK_ORDERS scanned twice |
| **Materialization** | None | Subquery may be materialized |
| **More Efficient** | **Form A** | Duplicate work |


### Query 3 — התראת Low Stock לפי מוצר (Low Stock Alert)
**Description:** מוצרים שהכמות הממוצעת בכל ווריאציותיהם נמוכה מ-50, מפורטים לפי קטגוריה ומותג, עם תאריך עדכון אחרון מפוצל לפי יום/חודש/שנה.
**GUI Module:** "Inventory Alerts" screen — list of products requiring urgent replenishment.

**Form A — Direct GROUP BY + HAVING:**
```sql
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
HAVING AVG(pv.quantity_on_hand) < 60
ORDER BY avg_qty ASC;
```

<img width="1600" height="816" alt="WhatsApp Image 2026-04-26 at 14 07 32" src="https://github.com/user-attachments/assets/b52b7a6f-e338-4a4f-8af1-b595effec524" />

**Form B — Derived Table (subquery in FROM):**
```sql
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
    HAVING AVG(pv2.quantity_on_hand) < 60
) sub
JOIN CATEGORY c ON sub.c_id = c.c_id
ORDER BY sub.avg_qty ASC;
```

<img width="1600" height="815" alt="WhatsApp Image 2026-04-26 at 14 07 31 (2)" src="https://github.com/user-attachments/assets/ee23f6e9-3de9-4585-9b02-affe599f1ea3" />

**Efficiency Comparison:**
| | Form A (Direct GROUP BY) | Form B (Derived Table) |
|:--|:--|:--|
| **Temp Result** | None | Creates a temp result set in memory |
| **Push-down** | PostgreSQL performs HAVING push-down | Limited inside derived table context |
| **More Efficient** | **Form A** | Overhead of result materialization |


### Query 4 — דוח חודשי לפי ספק (Monthly BI Report)
**Description:** ניתוח הזמנות שנשלחו/נמסרו לפי חודש ושנה וספק: ספירת הזמנות, הכנסה, ממוצע ימי אספקה, וסה"כ פריטים. משמש לדוח BI לניהול בכיר.
**GUI Module:** "Executive Dashboard" screen — monthly purchasing trend chart.

**Form A — Direct GROUP BY:**
```sql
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
```

<img width="1600" height="827" alt="WhatsApp Image 2026-04-26 at 14 07 31 (1)" src="https://github.com/user-attachments/assets/22e6c110-f186-44dc-ba4a-15ca1ab1a548" />

**Form B — CTE (WITH clause):**
```sql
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
```

<img width="1600" height="812" alt="WhatsApp Image 2026-04-26 at 14 07 31" src="https://github.com/user-attachments/assets/3c199fbe-8303-46fb-b35e-62868face8bd" />

**Efficiency Comparison:**
| | Form A (GROUP BY) | Form B (CTE) |
|:--|:--|:--|
| **PostgreSQL Behavior** | Automatic optimization in a single query | Non-materialized CTE (v12+) — comparable |
| **Readability** | Less readable | Readable and maintainable |
| **More Efficient (runtime)** | **Form A** (slightly faster) | Comparable in v12+, but more flexible |


## SELECT Queries (Single-Form)

### Query 5 — ניתוח הנחות על פריטי הזמנה (Discount Analysis)
**Description:** מציאת פריטי הזמנות עם הנחה, חישוב הסכום שנחסך לעומת מחיר מלא, מפורט לפי מותג, צבע, גודל, ותאריך (יום/חודש/שנה).
**GUI Module:** "Order Items" screen — "Savings" column in order details.

```sql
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
```

<img width="1600" height="903" alt="WhatsApp Image 2026-04-26 at 14 07 31 (5)" src="https://github.com/user-attachments/assets/198ee75b-4928-40e2-aa4d-f4fb142b9c05" />


### Query 6 — ספקים רדומים (Dormant Suppliers)
**Description:** ספקים שלא ביצעו הזמנה מעל שנה (או בכלל), כולל תאריך ההזמנה האחרונה מפוצל לחודש ושנה.
**GUI Module:** "Supplier Management" screen — "Inactive Suppliers" tab.

```sql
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
HAVING MAX(so.order_date) < CURRENT_DATE - INTERVAL '60 days'
    OR MAX(so.order_date) IS NULL
ORDER BY last_order_date ASC NULLS FIRST;
```

<img width="1600" height="812" alt="WhatsApp Image 2026-04-26 at 14 07 31 (6)" src="https://github.com/user-attachments/assets/637c0926-52c0-4276-b4f1-e92904055c62" />


### Query 7 — TOP 5 ווריאציות פופולריות (Best Sellers)
**Description:** 5 הווריאציות (צבע+גודל) שהוזמנו הכי הרבה, עם סה"כ יחידות, הכנסה ותאריך הזמנה אחרון מפוצל.
**GUI Module:** "Inventory" screen — "Top 5 Best Sellers" widget.

```sql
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
```

<img width="1600" height="822" alt="WhatsApp Image 2026-04-26 at 14 07 31 (4)" src="https://github.com/user-attachments/assets/c07c13b1-09ed-4669-847a-cbb05e04dbff" />


### Query 8 — מלאי ילדים ישן (Stale Kids Inventory Alert)
**Description:** ווריאציות מוצרי ילדים/תינוקות שלא עודכנו מעל 6 חודשים, מפורטות לפי מחסן, מנהל, ותאריך עדכון אחרון (יום/חודש/שנה).
**GUI Module:** "Warehouse Dashboard" screen — "Stale Stock Alert" tab.

```sql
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
  AND pv.last_date < CURRENT_DATE - INTERVAL '1 year'
ORDER BY days_not_updated DESC, w.w_id;
```

<img width="1600" height="824" alt="WhatsApp Image 2026-04-26 at 14 07 31 (3)" src="https://github.com/user-attachments/assets/3882a559-5249-4222-8c81-c6fb9fa6e0a7" />


## DELETE Queries

### DELETE 1 — מחיקת פריטי הזמנה ישנים עם הנחות חריגות
**Description:** מוחק פריטי ORDER_ITEMS עם הנחה מעל 30% המשתייכים להזמנות שנמסרו לפני יותר משנתיים.

```sql
DELETE FROM ORDER_ITEMS
WHERE discount_percent > 30
  AND order_id IN (
      SELECT order_id
      FROM STOCK_ORDERS
      WHERE order_date < CURRENT_DATE - INTERVAL '2 years'
        AND order_status = 'Delivered'
  );
```

**Before:**

<img width="1600" height="1044" alt="WhatsApp Image 2026-04-26 at 14 55 01 (1)" src="https://github.com/user-attachments/assets/e5029673-d347-44c8-9646-f7aa087b75f6" />

**Confirmation:**

<img width="1600" height="939" alt="WhatsApp Image 2026-04-26 at 14 55 01 (3)" src="https://github.com/user-attachments/assets/7012b6b9-6015-4b3d-aad2-197f2ad7a8e9" />

**After:**

<img width="1600" height="865" alt="WhatsApp Image 2026-04-26 at 14 55 01 (2)" src="https://github.com/user-attachments/assets/0ce23b95-cef9-44c3-bdb1-76dd282ba604" />


### DELETE 2 — ניקוי ווריאציות מלאי ריק ללא היסטוריית הזמנות
**Description:** מוחק ווריאציות עם quantity_on_hand = 0 שמעולם לא הופיעו בפריטי הזמנה — "מלאי מת".


```sql
DELETE FROM PRODUCT_VARIANTS
WHERE quantity_on_hand = 0
  AND v_id NOT IN (
      SELECT DISTINCT v_id
      FROM ORDER_ITEMS
  );
```

**Before:**

<img width="1600" height="784" alt="WhatsApp Image 2026-04-26 at 14 55 01 (4)" src="https://github.com/user-attachments/assets/375c8185-0913-4e47-8b6c-265de27d3dce" />

**Confirmation:**

<img width="1600" height="848" alt="WhatsApp Image 2026-04-26 at 14 55 02 (1)" src="https://github.com/user-attachments/assets/b5471833-398b-4a06-ba73-570e7ea2a1a4" />

**After:**

<img width="1600" height="917" alt="WhatsApp Image 2026-04-26 at 14 55 02" src="https://github.com/user-attachments/assets/9a0a8a1f-9187-4d6d-a43d-be314ee993e2" />


### DELETE 3 — מחיקת ספקים לא פעילים
**Description:** מוחק ספקים ללא הזמנות פעילות (Pending/Shipped) שאחרון ההזמנות שלהם היה לפני יותר מ-3 שנים.

```sql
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
```

**Before:**

<img width="1600" height="1072" alt="WhatsApp Image 2026-04-26 at 14 55 00" src="https://github.com/user-attachments/assets/06bba8dd-aa1a-4ac7-b7ae-79f62c38e774" />

**Confirmation:**

<img width="1600" height="819" alt="WhatsApp Image 2026-04-26 at 14 55 00 (1)" src="https://github.com/user-attachments/assets/5a532495-5db1-418e-9f4d-d3afba6d610a" />

**After:**

<img width="1600" height="810" alt="WhatsApp Image 2026-04-26 at 14 55 01" src="https://github.com/user-attachments/assets/7fd5882b-8fb1-4bd5-a1bd-410965228882" />


## UPDATE Queries

### UPDATE 1 — סנכרון סטטוס הזמנות Shipped → Delivered
**Description:** מעדכן הזמנות מ-`Shipped` ל-`Delivered` כאשר תאריך האספקה הצפוי כבר עבר.

```sql
UPDATE STOCK_ORDERS
SET order_status = 'Delivered'
WHERE order_status = 'Shipped'
  AND expected_delivery < CURRENT_DATE;
```

**Before:**

<img width="1481" height="1231" alt="WhatsApp Image 2026-05-04 at 00 44 20" src="https://github.com/user-attachments/assets/f62f03b0-199b-4bef-8d45-7da41385bc43" />

**Confirmation:**

<img width="1600" height="812" alt="WhatsApp Image 2026-04-26 at 14 56 02 (2)" src="https://github.com/user-attachments/assets/7364c3c3-865f-4bd4-ad0c-dc43c80e654f" />

**After:**

<img width="1526" height="1036" alt="WhatsApp Image 2026-05-04 at 00 44 20 (1)" src="https://github.com/user-attachments/assets/7a3efe45-8598-4c58-9aa9-dc1a7a94e81f" />


### UPDATE 2 — הפחתת מחיר מוצרי H&M שלא הוזמנו
**Description:** מוריד 10% ממחיר מוצרי H&M שלא נכללו בשום הזמנה בחצי השנה האחרונה — מבצע "סחורה תקועה".

```sql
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
```

**Before:**

<img width="1478" height="1228" alt="WhatsApp Image 2026-05-04 at 00 44 20 (2)" src="https://github.com/user-attachments/assets/d08022d4-9ebf-4242-be78-8451504405db" />

**Confirmation:**

<img width="1600" height="817" alt="WhatsApp Image 2026-04-26 at 14 56 02 (1)" src="https://github.com/user-attachments/assets/59317cfc-161e-41c0-8e78-3942ce85b980" />

**After:**

<img width="1584" height="1240" alt="WhatsApp Image 2026-05-04 at 00 44 20 (3)" src="https://github.com/user-attachments/assets/9d325e33-f9b7-413b-97bd-ffc9eb12d8ed" />


### UPDATE 3 — עדכון כותרת מנהלי מחסנים פעילים
**Description:** מוסיף את הקידומת "Senior Manager - " לשם מנהלי מחסנים שקיבלו הזמנות אחרי ינואר 2024 ויש להם יותר מ-100 ווריאציות שונות.

```sql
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
```

**Before:**

<img width="1235" height="1237" alt="WhatsApp Image 2026-05-04 at 00 44 20 (4)" src="https://github.com/user-attachments/assets/1a3920d9-288f-4871-8ce4-fd0994a1c96e" />

**Confirmation:**

<img width="1600" height="823" alt="WhatsApp Image 2026-04-26 at 14 56 02" src="https://github.com/user-attachments/assets/f398d48c-f85e-4270-98d9-90b2cb612a9a" />

**After:**

<img width="1367" height="1238" alt="WhatsApp Image 2026-05-04 at 00 44 21" src="https://github.com/user-attachments/assets/7930b4cc-4b46-4910-a202-4dbacbbbd03b" />


## Rollback & Commit

### ROLLBACK

**Step 1 — Before price change (SELECT H&M prices):**
```sql
SELECT p_id, p_name, p_brand, p_price
FROM PRODUCTS
WHERE p_brand = 'H&M'
ORDER BY p_id;
```

<img width="1600" height="819" alt="WhatsApp Image 2026-05-03 at 00 02 59" src="https://github.com/user-attachments/assets/b1876297-a319-4734-8298-19aebb0c50aa" />

**Step 2 — Raising prices by 15% (UPDATE within transaction):**
```sql
BEGIN;

UPDATE PRODUCTS
SET p_price = ROUND(p_price * 1.15, 2)
WHERE p_brand = 'H&M';
```

<img width="1314" height="1225" alt="WhatsApp Image 2026-05-03 at 00 34 45" src="https://github.com/user-attachments/assets/6b952cc9-d0e9-4cfd-a0d0-8ecf40a65c3d" />

**Step 3 — Display table after the change (prices increased, not yet committed):**
```sql
SELECT p_id, p_name, p_brand, p_price
FROM PRODUCTS
WHERE p_brand = 'H&M'
ORDER BY p_id;
```

<img width="1289" height="1230" alt="WhatsApp Image 2026-05-03 at 00 34 45 (1)" src="https://github.com/user-attachments/assets/08a55611-2a47-48a1-9e76-6635cde439ae" />

**Step 4 — Running ROLLBACK to cancel the changes:**
```sql
ROLLBACK;
```

<img width="1315" height="1224" alt="WhatsApp Image 2026-05-03 at 00 34 46" src="https://github.com/user-attachments/assets/85cac715-024c-498c-b7a6-954837889c34" />

**Step 5 — Display table after ROLLBACK (original prices restored):**
```sql
SELECT p_id, p_name, p_brand, p_price
FROM PRODUCTS
WHERE p_brand = 'H&M'
ORDER BY p_id;
```

<img width="1412" height="1237" alt="WhatsApp Image 2026-05-03 at 00 34 46 (1)" src="https://github.com/user-attachments/assets/9b23c58b-a958-4d42-a877-78ce37981364" />


### COMMIT

**Step 1 — Before status change (SELECT Shipped orders past delivery date):**
```sql
SELECT order_id, order_date, order_status, expected_delivery, total_amount
FROM STOCK_ORDERS
WHERE order_status = 'Shipped'
  AND expected_delivery < CURRENT_DATE
ORDER BY expected_delivery;
```

<img width="1435" height="1216" alt="WhatsApp Image 2026-05-03 at 00 52 56" src="https://github.com/user-attachments/assets/b3ed9803-337f-49ea-879e-f3e4fa9282d6" />

**Step 2 — Updating status from Shipped to Delivered:**
```sql
BEGIN;

UPDATE STOCK_ORDERS
SET order_status = 'Delivered'
WHERE order_status = 'Shipped'
  AND expected_delivery < CURRENT_DATE;
```

<img width="1482" height="1218" alt="WhatsApp Image 2026-05-03 at 00 52 56 (1)" src="https://github.com/user-attachments/assets/184de525-a7c0-466f-ade2-0d607b954401" />

**Step 3 — Display data before COMMIT (380 rows — orders now shown as Delivered):**
```sql
SELECT order_id, order_date, order_status, expected_delivery, total_amount
FROM STOCK_ORDERS
WHERE order_status = 'Delivered'
  AND expected_delivery < CURRENT_DATE
ORDER BY expected_delivery;
```

<img width="1600" height="1183" alt="WhatsApp Image 2026-05-03 at 00 52 57" src="https://github.com/user-attachments/assets/c09d6f82-b972-476b-a207-0f296264b53a" />

**Step 4 — Running COMMIT to finalize the changes:**
```sql
COMMIT;
```

<img width="1600" height="1183" alt="WhatsApp Image 2026-05-03 at 00 52 57" src="https://github.com/user-attachments/assets/aa037eeb-c80f-41ca-b9fb-022a290a7fbd" />

**Step 5 — Display data after COMMIT (385 rows — changes are permanent):**
```sql
SELECT order_id, order_date, order_status, expected_delivery, total_amount
FROM STOCK_ORDERS
WHERE order_status = 'Delivered'
  AND expected_delivery < CURRENT_DATE
ORDER BY expected_delivery;
```

<img width="1600" height="1053" alt="WhatsApp Image 2026-05-03 at 00 52 57 (2)" src="https://github.com/user-attachments/assets/75d7adc7-cd20-412e-a6b8-9c92b6116be1" />


## Constraints

### Constraint 1 — `chk_luxury_min_price` on PRODUCTS
**Description:** כל מוצר שהוא ממותג Prada או Gucci חייב לעלות לפחות 100 שקל.
**Motivation:** Prevents entering a negligible price for luxury items, which could cause financial loss.

**ALTER TABLE Statement:**
```sql
ALTER TABLE PRODUCTS
ADD CONSTRAINT chk_luxury_min_price
CHECK (
    (p_brand NOT IN ('Gucci', 'Prada'))
    OR
    (p_brand IN ('Gucci', 'Prada') AND p_price >= 100)
);
```

<img width="1269" height="1222" alt="WhatsApp Image 2026-05-03 at 00 02 57" src="https://github.com/user-attachments/assets/6b64ed86-a184-4218-9229-1aebc02233c3" />

**Violation Test:**
```sql
INSERT INTO PRODUCTS (p_id, p_name, p_brand, p_price)
VALUES (99999, 'Classic Leather Wallet', 'Gucci', 50.00);
-- ERROR: new row for relation "products" violates check constraint "chk_luxury_min_price"
```

<img width="1600" height="1186" alt="WhatsApp Image 2026-05-03 at 00 02 58" src="https://github.com/user-attachments/assets/1257493a-f3e8-4573-abf9-ec41c17fa9e0" />


### Constraint 2 — `chk_max_delivery_gap` on STOCK_ORDERS
**Description:** הגבלת תאריך אספקה צפוי - לא יותר מ-365 יום קדימה.
**Motivation:** Prevents typing errors with wrong years in the delivery date.

**ALTER TABLE Statement:**
```sql
ALTER TABLE STOCK_ORDERS
ADD CONSTRAINT chk_max_delivery_gap
CHECK (expected_delivery <= order_date + INTERVAL '365 days');
```

<img width="1345" height="1223" alt="WhatsApp Image 2026-05-03 at 00 02 57 (1)" src="https://github.com/user-attachments/assets/30c253b8-63b5-4fe1-b7fa-f9c0cc3ce134" />

**Violation Test:**
```sql
INSERT INTO STOCK_ORDERS (order_id, s_id, order_date, expected_delivery, total_amount)
VALUES (88888, 1, CURRENT_DATE, CURRENT_DATE + INTERVAL '5 years', 1500);
-- ERROR: new row for relation "stock_orders" violates check constraint "chk_max_delivery_gap"
```

<img width="1514" height="1222" alt="WhatsApp Image 2026-05-03 at 00 02 58 (1)" src="https://github.com/user-attachments/assets/b0db8cc2-118e-4388-bbb0-1dc26c475c67" />


### Constraint 3 — `chk_quantity_range` on ORDER_ITEMS
**Description:** הגבלת כמות בפריט הזמנה - עסקת מינימום 1, מקסימום 10,000.
**Motivation:** Prevents inserting quantity 0 (logical failure) or unreasonable quantities like 1,000,000 (typing error).

**ALTER TABLE Statement:**
```sql
ALTER TABLE ORDER_ITEMS
ADD CONSTRAINT chk_quantity_range
CHECK (quantity BETWEEN 1 AND 10000);
```

<img width="1473" height="1234" alt="WhatsApp Image 2026-05-03 at 00 02 57 (2)" src="https://github.com/user-attachments/assets/4fbfba64-cbde-41cc-b9e2-f98d13ebbb81" />

**Violation Test:**
```sql
-- Quantity 0 — will cause an error:
INSERT INTO ORDER_ITEMS (item_id, unit_cost, quantity, discount_percent, order_id, v_id)
VALUES (99999, 100, 0, 0, 1, 1);
-- ERROR: new row for relation "order_items" violates check constraint "chk_quantity_range"

-- Quantity 15000 — will cause an error:
INSERT INTO ORDER_ITEMS (item_id, unit_cost, quantity, discount_percent, order_id, v_id)
VALUES (99999, 100, 15000, 0, 1, 1);
-- ERROR: new row for relation "order_items" violates check constraint "chk_quantity_range"
```

<img width="1494" height="1227" alt="WhatsApp Image 2026-05-03 at 00 02 58 (2)" src="https://github.com/user-attachments/assets/f81e75bb-e539-4f5d-971a-23032e4bc3be" />


**All Constraints — Verification Query:**
```sql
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
```

<img width="1600" height="819" alt="WhatsApp Image 2026-05-03 at 00 02 59" src="https://github.com/user-attachments/assets/409ba966-3998-41bd-826a-272e915f42bf" />


## Indexes

### Index 1 — `idx_stock_orders_supplier_date` on STOCK_ORDERS(s_id, order_date)
**Motivation:** Queries 2 and 4 join STOCK_ORDERS with SUPPLIERS and filter by date. Without an index, every date filter causes a full Sequential Scan.
**Benefit:** A composite index allows Index Range Scan — PostgreSQL jumps directly to the relevant date range.
**Expected Improvement:** In a table with 50,000 rows: from ~120ms to ~8ms.

**Before (EXPLAIN ANALYZE without index):**
```sql
EXPLAIN ANALYZE
SELECT
    s.s_id,
    s.s_name,
    COUNT(so.order_id)       AS orders_count,
    SUM(so.total_amount)     AS total_value,
    EXTRACT(YEAR  FROM MIN(so.order_date)) AS first_order_year,
    EXTRACT(MONTH FROM MIN(so.order_date)) AS first_order_month
FROM STOCK_ORDERS so
JOIN SUPPLIERS s ON so.s_id = s.s_id
WHERE so.order_date >= DATE_TRUNC('quarter', CURRENT_DATE)
GROUP BY s.s_id, s.s_name
ORDER BY total_value DESC;
```

<img width="1600" height="1145" alt="WhatsApp Image 2026-05-02 at 23 01 18" src="https://github.com/user-attachments/assets/72be408b-b11d-483e-831a-aac7c6d0ee13" />

**Index Creation:**
```sql
CREATE INDEX idx_stock_orders_supplier_date
ON STOCK_ORDERS(s_id, order_date);
```

<img width="1176" height="579" alt="WhatsApp Image 2026-05-02 at 23 01 19" src="https://github.com/user-attachments/assets/c6d9988b-89f7-4a70-810c-cac906e86f49" />

**After (EXPLAIN ANALYZE with index):**
```sql
EXPLAIN ANALYZE
SELECT
    s.s_id,
    s.s_name,
    COUNT(so.order_id)       AS orders_count,
    SUM(so.total_amount)     AS total_value,
    EXTRACT(YEAR  FROM MIN(so.order_date)) AS first_order_year,
    EXTRACT(MONTH FROM MIN(so.order_date)) AS first_order_month
FROM STOCK_ORDERS so
JOIN SUPPLIERS s ON so.s_id = s.s_id
WHERE so.order_date >= DATE_TRUNC('quarter', CURRENT_DATE)
GROUP BY s.s_id, s.s_name
ORDER BY total_value DESC;
```

<img width="1584" height="1172" alt="WhatsApp Image 2026-05-02 at 23 01 19 (3)" src="https://github.com/user-attachments/assets/161efcd1-5b54-47fe-bdd6-6b3c1a595a82" />


### Index 2 — `idx_variants_product_qty` on PRODUCT_VARIANTS(p_id, quantity_on_hand)
**Motivation:** The Low-Stock query (Query 3) calculates AVG and MIN on quantity_on_hand per p_id. Without an index: Seq Scan + Hash Aggregate on all PRODUCT_VARIANTS.
**Benefit:** Covering Index — p_id and quantity_on_hand values are available directly from the index without accessing the main table.
**Expected Improvement:** In a table with 200,000 variants: from ~300ms to ~25ms.

**Before (EXPLAIN ANALYZE without index):**
```sql
EXPLAIN ANALYZE
SELECT
    p.p_id,
    p.p_name,
    p.p_brand,
    ROUND(AVG(pv.quantity_on_hand), 2) AS avg_qty,
    MIN(pv.quantity_on_hand)           AS min_qty,
    COUNT(pv.v_id)                     AS variant_count
FROM PRODUCTS p
JOIN PRODUCT_VARIANTS pv ON p.p_id = pv.p_id
GROUP BY p.p_id, p.p_name, p.p_brand
HAVING AVG(pv.quantity_on_hand) < 50
ORDER BY avg_qty;
```

<img width="1521" height="1097" alt="WhatsApp Image 2026-05-02 at 23 01 19 (4)" src="https://github.com/user-attachments/assets/75942260-a7cd-4a9b-b384-9ce5518c0964" />

**Index Creation:**
```sql
CREATE INDEX idx_variants_product_qty
ON PRODUCT_VARIANTS(p_id, quantity_on_hand);
```

<img width="1026" height="614" alt="WhatsApp Image 2026-05-02 at 23 01 19 (2)" src="https://github.com/user-attachments/assets/18e8a7f1-e5a3-4cd3-b870-1b8d6b427cf4" />

**After (EXPLAIN ANALYZE with index):**
```sql
EXPLAIN ANALYZE
SELECT
    p.p_id,
    p.p_name,
    p.p_brand,
    ROUND(AVG(pv.quantity_on_hand), 2) AS avg_qty,
    MIN(pv.quantity_on_hand)           AS min_qty,
    COUNT(pv.v_id)                     AS variant_count
FROM PRODUCTS p
JOIN PRODUCT_VARIANTS pv ON p.p_id = pv.p_id
GROUP BY p.p_id, p.p_name, p.p_brand
HAVING AVG(pv.quantity_on_hand) < 50
ORDER BY avg_qty;
```

<img width="1567" height="1174" alt="WhatsApp Image 2026-05-02 at 23 01 19 (5)" src="https://github.com/user-attachments/assets/574bc4f5-e9f1-44ce-8f49-62ccc62af612" />


### Index 3 — `idx_order_items_variant_order` on ORDER_ITEMS(v_id, order_id)
**Motivation:** ORDER_ITEMS is the largest table. Queries 5 and 7 join it with PRODUCT_VARIANTS (v_id) and STOCK_ORDERS (order_id). Without an index: Nested Loop with double Seq Scan.
**Benefit:** Enables efficient Hash Join / Merge Join in both JOIN directions.
**Expected Improvement:** In a table with 500,000 rows: from ~800ms to ~60ms.

**Before (EXPLAIN ANALYZE without index):**
```sql
EXPLAIN ANALYZE
SELECT
    pv.v_id,
    p.p_name,
    p.p_brand,
    pv.v_color,
    pv.v_size,
    COUNT(oi.item_id)     AS times_ordered,
    SUM(oi.quantity)      AS total_units,
    SUM(oi.line_total)    AS total_revenue
FROM PRODUCT_VARIANTS pv
JOIN ORDER_ITEMS oi  ON pv.v_id = oi.v_id
JOIN STOCK_ORDERS so ON oi.order_id = so.order_id
JOIN PRODUCTS p      ON pv.p_id = p.p_id
GROUP BY pv.v_id, p.p_name, p.p_brand, pv.v_color, pv.v_size
ORDER BY total_units DESC
LIMIT 5;
```

<img width="1600" height="1060" alt="WhatsApp Image 2026-05-02 at 23 01 19 (6)" src="https://github.com/user-attachments/assets/6f593cfc-436f-49b8-9740-6f1231ab081c" />

**Index Creation:**
```sql
CREATE INDEX idx_order_items_variant_order
ON ORDER_ITEMS(v_id, order_id);
```

<img width="1056" height="576" alt="WhatsApp Image 2026-05-02 at 23 01 19 (1)" src="https://github.com/user-attachments/assets/c9e6d758-36e3-42a3-b5b0-bede62c9a8d7" />

**After (EXPLAIN ANALYZE with index):**
```sql
EXPLAIN ANALYZE
SELECT
    pv.v_id,
    p.p_name,
    p.p_brand,
    pv.v_color,
    pv.v_size,
    COUNT(oi.item_id)     AS times_ordered,
    SUM(oi.quantity)      AS total_units,
    SUM(oi.line_total)    AS total_revenue
FROM PRODUCT_VARIANTS pv
JOIN ORDER_ITEMS oi  ON pv.v_id = oi.v_id
JOIN STOCK_ORDERS so ON oi.order_id = so.order_id
JOIN PRODUCTS p      ON pv.p_id = p.p_id
GROUP BY pv.v_id, p.p_name, p.p_brand, pv.v_color, pv.v_size
ORDER BY total_units DESC
LIMIT 5;
```

<img width="1600" height="1099" alt="WhatsApp Image 2026-05-02 at 23 01 20" src="https://github.com/user-attachments/assets/126231f4-2084-4fe2-825c-fb7e02c41aa1" />


**All Created Indexes — Verification Query:**
```sql
SELECT
    schemaname,
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE tablename IN ('stock_orders', 'product_variants', 'order_items')
  AND indexname LIKE 'idx_%'
ORDER BY tablename, indexname;
```

<img width="1600" height="852" alt="WhatsApp Image 2026-05-02 at 23 01 20 (1)" src="https://github.com/user-attachments/assets/cb36aed3-f97a-4f86-9925-44298ddb12de" />


---

# Stage 3: Integration & Views

## Stage 3 Files

| File | Description |
|:-----|:------------|
| **[Integrate.sql](./Stage%203/Integrate.sql)** | ALTER TABLE + column renames + brand constraint + new junction tables |
| **[Views.sql](./Stage%203/Views.sql)** | 3 views + 2 queries per view |
| **[script.py](./Stage%203/script.py)** | Python script for data population (Nova products, material orders, junction tables) |
| **[backup3.sql](./Stage%203/backup3.sql)** | Full database backup after Stage 3 changes |
| **[DSD - Other Dept.](./Stage%203/ERDAndDSTFiles/clothing_design_DSD_1.png)** | DSD of the received (Clothing Design) department |
| **[ERD - Other Dept.](./Stage%203/ERDAndDSTFiles/clothing_design_ERD.png)** | ERD reconstructed via reverse engineering |
| **[ERD - Integrated](./Stage%203/ERDAndDSTFiles/integrated_ERD.png)** | Combined ERD after integration |
| **[DSD - Integrated](./Stage%203/ERDAndDSTFiles/integrated_DSD_1.png)** | Combined DSD after integration |


## The Other Department - Reverse Engineering

We received a backup from the **Clothing Design & Production** department.

The reverse engineering process was carried out in two stages: 

first rebuilding the DSD from the backup, then reconstructing the ERD from the DSD.

### Stage A - From Backup to DSD

Using the received `.sql` backup file, we restored the database and extracted the schema. 

The steps were:

1. **Restore the backup** using pgAdmin's Restore tool (or `psql` command) into a new local database.
2. **Extract table definitions** - Run `\d <table_name>` in psql (or use pgAdmin's table properties) to see each table's columns, data types, and constraints.
3. **Identify Primary Keys** from the `PRIMARY KEY` constraints listed in each table.
4. **Identify Foreign Keys** from the `FOREIGN KEY ... REFERENCES` clauses - these define the connections between tables.
5. **Draw the DSD** - Each table becomes a box; lines are drawn between boxes based on Foreign Key relationships. PK columns are underlined in the DSD.

### DSD of the Received Department

| Page | Diagram |
| :--- | :--- |
| **DSD (1)** | ![DSD Other Dept 1](./Stage%203/ERDAndDSTFiles/clothing_design_DSD_1.png) |
| **DSD (2)** | ![DSD Other Dept 2](./Stage%203/ERDAndDSTFiles/clothing_design_DSD_2.png) |

### Stage B - From DSD to ERD (Reverse Engineering Algorithm)
To reconstruct the ERD from the DSD (schema), we applied the following reverse-engineering steps:

1. **Identify Entities** - Each table in the DSD becomes an Entity in the ERD. The Primary Key columns become the entity's identifier attribute (underlined in the ERD).
2. **Identify Attributes** - Non-key columns of each table become regular attributes of the corresponding entity.
3. **Reconstruct Relationships from Foreign Keys** - Each Foreign Key in a table points to another table, indicating a relationship. The cardinality is inferred from whether the FK column is `NOT NULL` (mandatory / total participation) or nullable (optional / partial participation), and whether it's part of the PK.
4. **Identify Junction Tables (Many-to-Many)** - A table whose Primary Key is a composite of two (or more) Foreign Keys represents a Many-to-Many relationship and is translated to a relationship diamond with attributes (if any extra columns exist).
5. **Handle Weak Entities** - A table whose PK includes a FK to another table and that cannot exist independently is modeled as a weak entity with a double-rectangle in the ERD.

### ERD of the Received Department

| Type | Diagram |
| :--- | :--- |
| **ERD** | ![ERD Other Dept](./Stage%203/ERDAndDSTFiles/clothing_design_ERD.png) |



## Integration Design Decisions

With two ERDs in hand - our **Inventory & Procurement** system and the received **Clothing Design & Production** system - we designed a unified ERD. 

The following decisions were made during the integration process:

| Decision | Rationale |
|:---------|:----------|
| **Merged `SUPPLIER`/`PRODUCT` from the other dept into our `SUPPLIERS`/`PRODUCTS`** | Both departments shared the concepts of suppliers and products. Rather than maintaining two separate tables, we extended our existing tables with the additional attributes (`rating`, `type`, `season`, `year`) to avoid redundancy. |
| **Dropped junction tables `supplied_by`, `PRODUCT` (other dept), `model`, `collection`** | These tables were intermediate structures used only in the other department's schema. Their data and relationships were absorbed into the integrated schema. |
| **Added `WORKS_ON` junction table** | The other department had employees working on specific product variants. We created a new `WORKS_ON` table linking `EMPLOYEE` and `PRODUCT_VARIANTS` with an `hours` attribute. |
| **Added `REQUIRED` junction table** | The other department tracked which raw materials (`MATERIAL`) are required for each product variant. We created a `REQUIRED` table linking `MATERIAL` and `PRODUCT_VARIANTS` with an `amount` attribute. |
| **Added `m_id` FK to `ORDER_ITEMS`** | To connect procurement orders to specific raw materials used in production, enabling traceability from an order line item to its material. |
| **Renamed `material_id` → `m_id`, `material_name` → `m_name` in `MATERIAL`** | Standardized column naming to align with our schema convention (`s_id`, `p_id`, `w_id`, etc.). |
| **Renamed `employee_id` → `e_id`, `employee_phone` → `e_phone` in `EMPLOYEE`** | Same naming convention standardization for the Employee table. |
| **Merged `first_name` + `last_name` → `e_name` in `EMPLOYEE`** | Unified the employee's name into a single column for simplicity, since we only display the full name. |
| **Added `work_time` to `PRODUCT_VARIANTS`** | Captured the production work time per variant, bridging manufacturing data from the other department's scope into our inventory records. |
| **Updated brand constraint to include `Nova`** | The new Nova brand (introduced via the other department's products) required the existing `p_brand` CHECK constraint to be updated. |

### Integrated ERD & DSD

| Type | Diagram |
| :--- | :--- |
| **Integrated ERD** | ![Integrated ERD](./Stage%203/ERDAndDSTFiles/integrated_ERD.png) |
| **Integrated DSD (1)** | ![Integrated DSD](./Stage%203/ERDAndDSTFiles/integrated_DSD_1.png) |
| **Integrated DSD (2)** | ![Integrated DSD](./Stage%203/ERDAndDSTFiles/integrated_DSD_2.png) |




## Integration SQL Commands

**[View Integrate.sql](./Stage%203/Integrate.sql)**

All integration changes were made using `ALTER TABLE` and `CREATE TABLE` commands on the **existing** tables. 

No table was dropped and recreated from scratch.

### Step 0 - Drop Redundant Tables from the Other Department
```sql
DROP TABLE IF EXISTS required;
DROP TABLE IF EXISTS works_on;
DROP TABLE IF EXISTS supplied_by;
DROP TABLE IF EXISTS PRODUCT;
DROP TABLE IF EXISTS SUPPLIER;
DROP TABLE IF EXISTS model;
DROP TABLE IF EXISTS collection;
```

<img width="1326" height="777" alt="image" src="https://github.com/user-attachments/assets/91cfa748-398a-42cd-9e64-993b4b908afd" />

### Step 1 - Extend Existing Tables (ALTER TABLE)
```sql
-- Add collection-related fields to PRODUCTS
ALTER TABLE PRODUCTS
ADD COLUMN season VARCHAR(50),
ADD COLUMN year   NUMERIC(4);

-- Add production work time to PRODUCT_VARIANTS
ALTER TABLE PRODUCT_VARIANTS
ADD COLUMN work_time NUMERIC(10,2);

-- Add supplier classification fields to SUPPLIERS
ALTER TABLE SUPPLIERS
ADD COLUMN rating NUMERIC(2),
ADD COLUMN type   VARCHAR(50);
```

<img width="1329" height="772" alt="image" src="https://github.com/user-attachments/assets/158a8b29-f4fc-412a-a36b-b4bf36584111" />

### Step 2 - Standardize Column Names in MATERIAL
```sql
-- Rename to match our naming convention
ALTER TABLE MATERIAL RENAME COLUMN material_id   TO m_id;
ALTER TABLE MATERIAL RENAME COLUMN material_name TO m_name;
```

<img width="1310" height="796" alt="image" src="https://github.com/user-attachments/assets/2f6fc2fa-36db-4687-9319-15f9dbcd3bac" />

### Step 3 - Standardize Column Names in EMPLOYEE
```sql
-- Rename ID and phone
ALTER TABLE EMPLOYEE RENAME COLUMN employee_id    TO e_id;
ALTER TABLE EMPLOYEE RENAME COLUMN employee_phone TO e_phone;

-- Merge first_name + last_name into a single e_name column
ALTER TABLE EMPLOYEE ADD COLUMN e_name VARCHAR(100);
UPDATE EMPLOYEE SET e_name = first_name || ' ' || last_name;
ALTER TABLE EMPLOYEE DROP COLUMN first_name;
ALTER TABLE EMPLOYEE DROP COLUMN last_name;
```

<img width="1344" height="797" alt="image" src="https://github.com/user-attachments/assets/05259d54-822c-4bb6-a214-62e6a4491e14" />

### Step 4 - Add Foreign Key: ORDER_ITEMS → MATERIAL
```sql
-- Link ORDER_ITEMS to MATERIAL
ALTER TABLE ORDER_ITEMS
ADD COLUMN m_id INTEGER;

ALTER TABLE ORDER_ITEMS
ADD CONSTRAINT fk_order_material
    FOREIGN KEY (m_id) REFERENCES MATERIAL(m_id) ON DELETE SET NULL;
```

<img width="1329" height="809" alt="image" src="https://github.com/user-attachments/assets/8b3b5ef9-0ebd-4663-b82a-0a5f54420537" />

### Step 5 - Update Brand Constraint to Include Nova
```sql
ALTER TABLE PRODUCTS DROP CONSTRAINT IF EXISTS products_p_brand_check;
ALTER TABLE PRODUCTS DROP CONSTRAINT IF EXISTS check_p_brand;

ALTER TABLE PRODUCTS
ADD CONSTRAINT products_p_brand_check
CHECK (p_brand IN ('Zara', 'Nike', 'Levi s', 'Adidas', 'H&M', 'Gucci', 'Prada', 'Uniqlo', 'Diesel', 'Gap', 'Nova'));
```

<img width="1329" height="820" alt="image" src="https://github.com/user-attachments/assets/62e65ff4-6750-42f3-81ae-d0ebf2a784fe" />

### Step 6 - Create New Junction Tables
```sql
CREATE TABLE WORKS_ON (
    e_id  INTEGER,
    v_id  NUMERIC(10),
    hours NUMERIC(5,2) DEFAULT 0 CHECK (hours >= 0),
    PRIMARY KEY (e_id, v_id),
    FOREIGN KEY (e_id) REFERENCES EMPLOYEE(e_id)              ON DELETE CASCADE,
    FOREIGN KEY (v_id) REFERENCES PRODUCT_VARIANTS(v_id)      ON DELETE CASCADE
);

CREATE TABLE REQUIRED (
    m_id   INTEGER,
    v_id   NUMERIC(10),
    amount NUMERIC(10,2) NOT NULL CHECK (amount > 0),
    PRIMARY KEY (m_id, v_id),
    FOREIGN KEY (m_id) REFERENCES MATERIAL(m_id)              ON DELETE CASCADE,
    FOREIGN KEY (v_id) REFERENCES PRODUCT_VARIANTS(v_id)      ON DELETE CASCADE
);
```

<img width="1356" height="833" alt="image" src="https://github.com/user-attachments/assets/5fe2c876-5c7e-4dc9-9009-a262fbd0b5a5" />



## Data Population Script

**[View script.py](./Stage%203/script.py)**

The Python script handles all **data population** for the integrated system. 

It runs **after** `Integrate.sql` has been applied.

### Step 1 - Update Season & Year for Existing Products
**Description:** עדכון שדות `season` ו-`year` לכל המוצרים הקיימים שנוספו בשלבים קודמים, לפי שם המוצר (חורף/קיץ/כל-עונה).

### Step 2 - Create Warehouse 16 (Seattle)
**Description:** יצירת מחסן חדש (מחסן 16, סיאטל) שישמש לאחסון מוצרי Nova של אגף העיצוב.

### Step 3 - Generate Nova Products & Variants
**Description:** יצירת 15 מוצרי תיקים ממותג Nova (מוצרי האגף המשולב) עם וריאציות צבע שונות, ושיבוצם במחסן 16.

### Step 4 - Update Suppliers (Type & Rating)
**Description:** עדכון כל הספקים עם `type = 'PRODUCT'` כברירת מחדל, וסימון ספקי חומרי גלם (901-904) כ-`type = 'MATERIAL'`. הוספת דירוג אקראי לכל ספק.

### Step 5 - Generate Material Orders
**Description:** יצירת הזמנות רכש לחומרי גלם עבור כל סוג חומר, עם פריטי הזמנה שמקושרים לטבלת MATERIAL.

### Step 6 - Populate Junction Tables (WORKS_ON & REQUIRED)
**Description:** מילוי טבלאות הקשרים: שיוך עובדים לוריאציות מוצר (WORKS_ON עם הקצאת שעות), וציון כמויות חומרי גלם לכל וריאציה (REQUIRED).

<img width="855" height="857" alt="image" src="https://github.com/user-attachments/assets/dc7479d2-cef9-47ae-a01b-e6d5813cb597" />



## Views & Queries

**[View Views.sql](./Stage%203/Views.sql)**

### View 1 - `vw_supplier_orders` (Procurement Department Perspective)
**Description:** מבט זה מאחד את טבלת הספקים וטבלת הזמנות המלאי. הוא נועד להציג למנהלי הרכש תמונה מלאה ונגישה הכוללת את שם הספק, סוג הפעילות שלו (מוצר או חומר), ותאריכי וסטטוס ההזמנות - כל זאת ללא צורך לבצע JOIN בכל פעם.

**GUI Module:** "Procurement Management" screen - supplier activity overview panel.

```sql
CREATE VIEW vw_supplier_orders AS
SELECT
    s.s_name       AS supplier_name,
    s.type         AS supplier_type,
    so.order_id,
    so.order_date,
    so.order_status,
    so.total_amount
FROM SUPPLIERS s
JOIN STOCK_ORDERS so ON s.s_id = so.s_id;
```

<img width="1319" height="816" alt="image" src="https://github.com/user-attachments/assets/9c0a589d-1875-45b0-9ef3-1735570d6018" />

**Sample Data (`SELECT * FROM vw_supplier_orders LIMIT 10;`):**
```sql
SELECT * FROM vw_supplier_orders LIMIT 10;
```

<img width="1078" height="639" alt="image" src="https://github.com/user-attachments/assets/f521bd44-5b49-4258-9aa1-443909c17ee6" />

#### Query 1 on View - Total Spending per Supplier (Budget Analysis)
**Description:** מחשבת את סך ההוצאות לכל ספק, ממוינת מהגבוה לנמוך. משמשת לניתוח תקציבי ולזיהוי הספקים בעלי ההשפעה הגדולה ביותר על עלויות הרכש.

```sql
SELECT supplier_name, SUM(total_amount) AS total_spent
FROM vw_supplier_orders
GROUP BY supplier_name
ORDER BY total_spent DESC;
```

<img width="1335" height="773" alt="image" src="https://github.com/user-attachments/assets/75a459fc-4c8e-4102-837d-76c5c02b72e1" />

#### Query 2 on View - Suppliers with Open (Pending) Orders (Logistics Tracking)
**Description:** מזהה ספקים שיש להם הזמנות פתוחות (Pending), כולל ספירת ההזמנות. קריטי למעקב לוגיסטי ולתיאום עם הספקים לגבי זמני אספקה.

```sql
SELECT supplier_name, COUNT(order_id) AS pending_orders_count
FROM vw_supplier_orders
WHERE order_status = 'Pending'
GROUP BY supplier_name;
```

<img width="1322" height="830" alt="image" src="https://github.com/user-attachments/assets/415e0ceb-e482-420e-b9ba-61e276744683" />


### View 2 - `vw_production_team` (Clothing Design & Production Perspective)
**Description:** מבט זה מספק ניתוח מעמיק של תהליך הייצור הפנימי. הוא משלב את טבלת העובדים, הקשר שלהם למשימות (`WORKS_ON`), והמוצרים המיוצרים ממותג Nova. המבט מאפשר למנהלי הייצור לראות אילו עובדים מושקעים בייצור ובהקצאת השעות לכל וריאציה ספציפית.

**GUI Module:** "Production Planning" screen - employee workload allocation per product variant.

```sql
CREATE VIEW vw_production_team AS
SELECT
    e.e_name       AS employee_name,
    e.role         AS employee_role,
    p.p_name       AS product_name,
    v.v_color      AS color,
    w.hours        AS allocated_hours
FROM EMPLOYEE e
JOIN WORKS_ON w        ON e.e_id = w.e_id
JOIN PRODUCT_VARIANTS v ON w.v_id = v.v_id
JOIN PRODUCTS p        ON v.p_id = p.p_id
WHERE p.p_brand = 'Nova';
```

<img width="1351" height="826" alt="image" src="https://github.com/user-attachments/assets/a720e04f-4674-4bf7-a690-6c484b54109b" />

**Sample Data (`SELECT * FROM vw_production_team LIMIT 10;`):**
```sql
SELECT * FROM vw_production_team LIMIT 10;
```
<img width="1003" height="603" alt="image" src="https://github.com/user-attachments/assets/835c7052-2cd3-4193-97ca-ccb7da65fcf9" />

#### Query 1 on View - Workload Analysis per Employee (HR Planning)
**Description:** מחשבת את סך שעות הייצור שהוקצו לכל עובד, ממוינת מהגבוה לנמוך. מאפשרת לזהות עובדים עמוסים ולאזן את עומסי העבודה.

```sql
SELECT employee_name, SUM(allocated_hours) AS total_production_hours
FROM vw_production_team
GROUP BY employee_name
ORDER BY total_production_hours DESC;
```

<img width="1034" height="643" alt="image" src="https://github.com/user-attachments/assets/87bc7ef5-36bc-439c-84e3-799bb036274a" />

#### Query 2 on View - Team Size per Product & Color (Group Efficiency Check)
**Description:** מציגה כמה עובדים מוקצים לכל שילוב של מוצר וצבע. מאפשרת לזהות אם יש וריאציות עם צוות גדול מדי או קטן מדי - ולנהל את הייצור ביעילות.

```sql
SELECT product_name, color, COUNT(employee_name) AS team_size
FROM vw_production_team
GROUP BY product_name, color
ORDER BY team_size DESC;
```

<img width="989" height="637" alt="image" src="https://github.com/user-attachments/assets/1377f140-cc49-492a-86c8-611e7e906e5d" />


### View 3 - `vw_warehouse_stock` (Logistics & Inventory Perspective)
**Description:** מבט לוגיסטי המשלב את המחסנים, המוצרים והווריאציות. הוא מעניק למנהלים תמונת מצב של המלאי הקיים, המיקום הפיזי של המוצרים, מי המנהל האחראי על המחסן, ומהן כמויות המלאי בפועל - תוך שילוב נתונים משני האגפים.

**GUI Module:** "Warehouse Dashboard" screen - physical stock status per location.

```sql
CREATE VIEW vw_warehouse_stock AS
SELECT
    wh.w_location      AS location,
    wh.manager_name,
    p.p_brand          AS brand,
    p.p_name           AS product_name,
    v.v_color          AS color,
    v.quantity_on_hand
FROM WAREHOUSES wh
JOIN PRODUCT_VARIANTS v ON wh.w_id = v.w_id
JOIN PRODUCTS p         ON v.p_id = p.p_id;
```

<img width="1330" height="818" alt="image" src="https://github.com/user-attachments/assets/3258c27b-5bb3-4cda-a1e0-974e2c44c55f" />

**Sample Data (`SELECT * FROM vw_warehouse_stock LIMIT 10;`):**
```sql
SELECT * FROM vw_warehouse_stock LIMIT 10;
```

<img width="1334" height="758" alt="image" src="https://github.com/user-attachments/assets/270fbbe5-f763-48ab-9bf2-dd9dea2b4000" />

#### Query 1 on View - Stock Report for Seattle (Available Inventory)
**Description:** שליפת כל הווריאציות של מוצרי Nova במחסן סיאטל, ממוינות לפי כמות מלאי עולה. מאפשרת לזהות במהירות פריטים בסכנת מחסור בנקודת חלוקה ספציפית.

```sql
SELECT product_name, color, quantity_on_hand
FROM vw_warehouse_stock
WHERE location = 'Seattle' AND brand = 'Nova'
ORDER BY quantity_on_hand ASC;
```

<img width="1033" height="634" alt="image" src="https://github.com/user-attachments/assets/50a83262-70b9-46fb-9665-41b1c94fb8c0" />

#### Query 2 on View - Total Stock Volume per Warehouse (Logistics Load Summary)
**Description:** מחשבת את סך הפריטים המאוחסנים בכל מחסן, ממוינת מהעמוס ביותר לפחות עמוס. מסייעת לזהות עומסים לוגיסטיים ולתכנן העברות מלאי בין מחסנים.

```sql
SELECT location, manager_name, SUM(quantity_on_hand) AS total_items_stored
FROM vw_warehouse_stock
GROUP BY location, manager_name
ORDER BY total_items_stored DESC;
```

<img width="1036" height="643" alt="image" src="https://github.com/user-attachments/assets/5a257433-8c95-4f4e-9113-bfa4ac1ce624" />


## Backup
Ensuring data safety after integration is complete.

* **Data Backup:** A full "Plain Text" SQL backup was taken after all integration changes and view creation, capturing the new unified schema and all data.
* **Data Recovery:** The system can be fully restored using the pgAdmin Restore tool or by executing the `.sql` script in the Query Tool.
* **[View Backup File](./Stage%203/backup3.sql)**


---

# Stage 4: PL/pgSQL Programming

בשלב זה נכתבו תוכניות **PL/pgSQL** על בסיס הנתונים **המשולב** (שלב 3): פונקציות, פרוצדורות, טריגרים ותוכניות ראשית. כל התוכניות אינן טריוויאליות ומשלבות מספר אלמנטי תכנות (cursors, REF CURSOR, DML, לולאות, הסתעפויות, exceptions, records).

## Stage 4 Files

| File | Description |
|:-----|:------------|
| **[AlterTable.sql](./Stage%204/AlterTable.sql)** | טבלאות לוג: `variant_audit_log`, `replenishment_log`, `production_hours_log` |
| **[fn_get_low_stock_report.sql](./Stage%204/fn_get_low_stock_report.sql)** | פונקציה 1 - מחזירה REF CURSOR של מלאי נמוך (כולל `REQUIRED`) |
| **[fn_restock_low_inventory.sql](./Stage%204/fn_restock_low_inventory.sql)** | פונקציה 2 - מילוי מלאי אוטומטי + רישום ב -`replenishment_log` |
| **[proc_sync_delivered_orders.sql](./Stage%204/proc_sync_delivered_orders.sql)** | פרוצדורה 1 - `Shipped`→`Delivered` + קליטת מלאי מהזמנה |
| **[proc_balance_nova_production_hours.sql](./Stage%204/proc_balance_nova_production_hours.sql)** | פרוצדורה 2 - איזון שעות `WORKS_ON` למותג Nova |
| **[trg_product_variant_audit.sql](./Stage%204/trg_product_variant_audit.sql)** | טריגר **UPDATE** על `PRODUCT_VARIANTS` → `variant_audit_log` |
| **[trg_stock_order_status_guard.sql](./Stage%204/trg_stock_order_status_guard.sql)** | טריגר **INSERT/UPDATE** על `STOCK_ORDERS` – ולידציית סטטוס |
| **[main_inventory_operations.sql](./Stage%204/main_inventory_operations.sql)** | תוכנית ראשית 1 - קוראת לפונקציה 2 + פרוצדורה 1 |
| **[main_production_and_report.sql](./Stage%204/main_production_and_report.sql)** | תוכנית ראשית 2 - קוראת לפונקציה 1 (REF CURSOR) + פרוצדורה 2 |
| **[install_stage4.sql](./Stage%204/install_stage4.sql)** | סקריפט התקנה מרוכז (psql `\i`) |
| **[backup4](./Stage%204/backup4/)** | גיבוי מעודכן (`backup4.sql`) + הוראות |


## Installation Order

הריצו את הקבצים **בסדר הבא** (pgAdmin Query Tool - קובץ אחר קובץ, או `psql` עם `install_stage4.sql`):

1. `AlterTable.sql`
2. `fn_get_low_stock_report.sql`
3. `fn_restock_low_inventory.sql`
4. `proc_sync_delivered_orders.sql`
5. `proc_balance_nova_production_hours.sql`
6. `trg_product_variant_audit.sql`
7. `trg_stock_order_status_guard.sql`
8. `main_inventory_operations.sql`
9. `main_production_and_report.sql`

**דרישות:** מסד משולב (שלב 3), כולל `EMPLOYEE`, `MATERIAL`, `WORKS_ON`, `REQUIRED`, מוצרי Nova.


## Schema Changes (AlterTable)

נוספו שלוש טבלאות לוג לתמיכה ב-DML ובטריגרים. אין שינוי בטבלאות הקיימות.

| Table | Populated By | Purpose |
|:------|:-------------|:--------|
| `variant_audit_log` | Trigger 1 | תיעוד כל שינוי ב-`quantity_on_hand` / `last_date` |
| `replenishment_log` | Function 2 | תיעוד כל מילוי מלאי אוטומטי |
| `production_hours_log` | Procedure 2 | תיעוד כל שינוי שעות ייצור ב-Nova |

```sql
CREATE TABLE IF NOT EXISTS variant_audit_log (
    audit_id      SERIAL PRIMARY KEY,
    v_id          NUMERIC(10) NOT NULL,
    old_qty       NUMERIC(5),
    new_qty       NUMERIC(5),
    old_date      DATE,
    new_date      DATE,
    changed_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    change_reason VARCHAR(200)
);
```

<img width="1730" height="833" alt="image" src="https://github.com/user-attachments/assets/e76cf458-688a-44aa-8a77-996171e7d4f9" />

```sql
CREATE TABLE IF NOT EXISTS replenishment_log (
    log_id     SERIAL PRIMARY KEY,
    v_id       NUMERIC(10) NOT NULL,
    qty_before NUMERIC(5),
    qty_added  NUMERIC(5) NOT NULL,
    qty_after  NUMERIC(5),
    logged_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

<img width="1595" height="689" alt="image" src="https://github.com/user-attachments/assets/0ca3a453-9db9-4e58-86e5-a5b6b73e9b7c" />

```sql
CREATE TABLE IF NOT EXISTS production_hours_log (
    log_id      SERIAL PRIMARY KEY,
    e_id        INTEGER NOT NULL,
    v_id        NUMERIC(10) NOT NULL,
    old_hours   NUMERIC(5,2),
    new_hours   NUMERIC(5,2),
    adjusted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

<img width="1690" height="715" alt="image" src="https://github.com/user-attachments/assets/22eda8f8-4e77-4582-87ea-71ab6542331b" />

**[View AlterTable.sql](./Stage%204/AlterTable.sql)**


## Functions

### Function 1 - `fn_get_low_stock_report(p_threshold, p_w_id)`

**תיאור מילולי:**
פונקציה זו סורקת את טבלת `PRODUCT_VARIANTS` ומחזירה **REF CURSOR** בשם `low_stock_cur` המכיל את כל הווריאציות שכמותן במלאי נמוכה מסף (`p_threshold`) שהועבר כפרמטר. ניתן לסנן תוצאות למחסן ספציפי באמצעות `p_w_id` (ערך NULL = כל המחסנים).

לפני פתיחת ה-REFCURSOR, הפונקציה משתמשת ב**cursor מפורש** כדי לספור כמה ווריאציות עומדות בקריטריון ולהדפיס הודעה. בנוסף, היא מצרפת לכל שורה את סך חומרי הגלם הנדרשים מטבלת `REQUIRED`.

**אלמנטי תכנות:** REF CURSOR · Explicit Cursor · RECORD · IF/ELSE · EXCEPTION · LOOP

**קוד הפונקציה:**
```sql
CREATE OR REPLACE FUNCTION fn_get_low_stock_report(
    p_threshold  NUMERIC(5)   DEFAULT 50,
    p_w_id       NUMERIC(5)   DEFAULT NULL
)
RETURNS refcursor
LANGUAGE plpgsql
AS $$
DECLARE
    v_ref        refcursor := 'low_stock_cur';
    CURSOR c_count IS
        SELECT pv.v_id
        FROM   PRODUCT_VARIANTS pv
        WHERE  pv.quantity_on_hand < p_threshold
          AND  (p_w_id IS NULL OR pv.w_id = p_w_id);
    v_row        RECORD;
    v_count      INTEGER := 0;
    v_wh_exists  INTEGER;
BEGIN
    IF p_threshold <= 0 THEN
        RAISE EXCEPTION 'Threshold must be a positive number, got: %', p_threshold
            USING ERRCODE = 'invalid_parameter_value';
    END IF;
    IF p_w_id IS NOT NULL THEN
        SELECT COUNT(*) INTO v_wh_exists FROM WAREHOUSES WHERE w_id = p_w_id;
        IF v_wh_exists = 0 THEN
            RAISE EXCEPTION 'Warehouse with w_id=% does not exist.', p_w_id
                USING ERRCODE = 'no_data_found';
        END IF;
    END IF;
    OPEN c_count;
    LOOP
        FETCH c_count INTO v_row;
        EXIT WHEN NOT FOUND;
        v_count := v_count + 1;
    END LOOP;
    CLOSE c_count;
    RAISE NOTICE 'fn_get_low_stock_report: found % variant(s) below threshold % (warehouse: %)',
        v_count, p_threshold, COALESCE(p_w_id::TEXT, 'ALL');
    OPEN v_ref FOR
        SELECT
            pv.v_id, p.p_name AS product_name, p.p_brand,
            pv.v_color, pv.v_size, pv.body_category,
            pv.quantity_on_hand, pv.last_date AS last_stock_update,
            wh.w_location AS warehouse_location, wh.manager_name,
            p.p_price,
            COALESCE(req.total_materials_needed, 0) AS total_materials_needed,
            p_threshold AS alert_threshold,
            (p_threshold - pv.quantity_on_hand) AS units_short
        FROM   PRODUCT_VARIANTS pv
        JOIN   PRODUCTS p   ON pv.p_id = p.p_id
        JOIN   WAREHOUSES wh ON pv.w_id = wh.w_id
        LEFT JOIN (
            SELECT r.v_id, SUM(r.amount) AS total_materials_needed
            FROM   REQUIRED r GROUP BY r.v_id
        ) req ON req.v_id = pv.v_id
        WHERE  pv.quantity_on_hand < p_threshold
          AND  (p_w_id IS NULL OR pv.w_id = p_w_id)
        ORDER BY pv.quantity_on_hand ASC, p.p_brand, p.p_name;
    RETURN v_ref;
EXCEPTION
    WHEN invalid_parameter_value THEN RAISE;
    WHEN no_data_found THEN RAISE;
    WHEN OTHERS THEN
        RAISE EXCEPTION 'fn_get_low_stock_report: unexpected error – %', SQLERRM;
END;
$$;
```

<img width="1981" height="1206" alt="image" src="https://github.com/user-attachments/assets/929b56c9-b33d-4a17-b094-43de167e2696" />

**שימוש (חובה באותה transaction):**
```sql
BEGIN;
SELECT fn_get_low_stock_report(50, NULL);   -- כל המחסנים
FETCH ALL FROM low_stock_cur;
COMMIT;
```

<img width="1581" height="649" alt="image" src="https://github.com/user-attachments/assets/c83b9ddd-b284-4679-81e2-a2c377863bb6" />

**GUI:** מסך "Inventory Alerts" - דוח מלאי נמוך לפי מחסן.

**[View fn_get_low_stock_report.sql](./Stage%204/fn_get_low_stock_report.sql)**


### Function 2 - `fn_restock_low_inventory(p_threshold, p_add_qty, p_max_updates, p_brand)`

**תיאור מילולי:**
פונקציה זו סורקת את `PRODUCT_VARIANTS` ומוצאת כל ווריאציה שכמות המלאי שלה נמוכה מ-`p_threshold`. לכל ווריאציה כזו היא מוסיפה `p_add_qty` יחידות (עד לתקרת `p_max_updates`), מעדכנת את `last_date` להיום, ומתעדת כל שינוי ב-`replenishment_log`. הפונקציה מחזירה את מספר הווריאציות שעודכנו.

**אלמנטי תכנות:** Implicit Cursor (FOR loop) · RECORD · DML (UPDATE + INSERT) · IF/ELSIF/ELSE · EXCEPTION · Counter variable

**קוד הפונקציה:**
```sql
CREATE OR REPLACE FUNCTION fn_restock_low_inventory(
    p_threshold    NUMERIC(5)   DEFAULT 40,
    p_add_qty      NUMERIC(5)   DEFAULT 20,
    p_max_updates  INTEGER      DEFAULT 100,
    p_brand        VARCHAR(50)  DEFAULT NULL
)
RETURNS INTEGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_rec          RECORD;
    v_updated      INTEGER := 0;
    v_old_qty      NUMERIC(5);
    v_new_qty      NUMERIC(5);
BEGIN
    IF p_threshold <= 0 THEN
        RAISE EXCEPTION 'p_threshold must be positive, got %', p_threshold;
    END IF;
    IF p_add_qty <= 0 THEN
        RAISE EXCEPTION 'p_add_qty must be positive, got %', p_add_qty;
    END IF;
    IF p_max_updates <= 0 THEN
        RAISE EXCEPTION 'p_max_updates must be positive, got %', p_max_updates;
    END IF;
    FOR v_rec IN
        SELECT pv.v_id, pv.quantity_on_hand, p.p_id, p.p_brand, p.p_name
        FROM   PRODUCT_VARIANTS pv
        JOIN   PRODUCTS p ON pv.p_id = p.p_id
        WHERE  pv.quantity_on_hand < p_threshold
          AND  (fn_restock_low_inventory.p_brand IS NULL OR p.p_brand = fn_restock_low_inventory.p_brand)
        ORDER BY pv.quantity_on_hand ASC
    LOOP
        EXIT WHEN v_updated >= p_max_updates;
        v_old_qty := v_rec.quantity_on_hand;
        v_new_qty := v_old_qty + p_add_qty;
        UPDATE PRODUCT_VARIANTS
        SET    quantity_on_hand = v_new_qty,
               last_date        = CURRENT_DATE
        WHERE  v_id = v_rec.v_id;
        INSERT INTO replenishment_log (v_id, qty_before, qty_added, qty_after)
        VALUES (v_rec.v_id, v_old_qty, p_add_qty, v_new_qty);
        v_updated := v_updated + 1;
        IF v_updated % 10 = 0 THEN
            RAISE NOTICE 'fn_restock_low_inventory: % variants restocked so far...', v_updated;
        END IF;
    END LOOP;
    IF v_updated = 0 THEN
        RAISE NOTICE 'No variants below threshold % found (brand: %).',
            p_threshold, COALESCE(p_brand, 'ALL');
    ELSE
        RAISE NOTICE 'Done – % variant(s) restocked (+% units each).', v_updated, p_add_qty;
    END IF;
    RETURN v_updated;
EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION 'fn_restock_low_inventory: unexpected error – %', SQLERRM;
END;
$$;
```

<img width="1963" height="1194" alt="image" src="https://github.com/user-attachments/assets/55551232-f26b-4b2e-9584-dd448ff65e1d" />

**הוכחת הרצה - Function 2:**

**שלב 1 - לפני ההרצה** (ספירת ווריאציות Nova מתחת ל-40 יחידות):
```sql
SELECT COUNT(*) AS low_stock_nova
FROM product_variants pv
JOIN products p ON pv.p_id = p.p_id
WHERE p.p_brand = 'Nova'
  AND pv.quantity_on_hand < 40;
```

**שלב 2 - הרצת הפונקציה:**
```sql
SELECT fn_restock_low_inventory(40, 15, 100, 'Nova');
```

<img width="1462" height="615" alt="image" src="https://github.com/user-attachments/assets/29a83317-eed3-46dc-9fcc-7b164e48cb8c" />

**שלב 3 - אחרי ההרצה** (וידוא שהלוג נכתב ושהמלאי עלה)
```sql
SELECT * FROM replenishment_log ORDER BY logged_at DESC LIMIT 5;
```

<img width="990" height="516" alt="image" src="https://github.com/user-attachments/assets/cf1103df-7345-43f9-9305-4f4dead5bc60" />

**GUI:** מילוי מלאי אוטומטי לאחר התראת Low Stock.

**[View fn_restock_low_inventory.sql](./Stage%204/fn_restock_low_inventory.sql)**


## Procedures

### Procedure 1 - `proc_sync_delivered_orders(INOUT p_orders_updated, INOUT p_units_received)`

**תיאור מילולי:**
פרוצדורה זו מטפלת בסנכרון לוגיסטי: היא מוצאת כל הזמנה בסטטוס `Shipped` שתאריך האספקה הצפוי שלה כבר עבר, מעדכנת אותה ל-`Delivered`, ומוסיפה את כמויות פריטי ההזמנה למלאי ה-`PRODUCT_VARIANTS`. הפרמטרים INOUT מחזירים למבצע הקריאה את מספר ההזמנות ומספר היחידות שנוספו.

**אלמנטי תכנות:** Explicit Cursor (FOR UPDATE) · Implicit Cursor (FOR loop) · RECORD · DML (UPDATE ×2) · IF/ELSE · EXCEPTION · LOOP עם EXIT WHEN

**קוד הפרוצדורה:**
```sql
CREATE OR REPLACE PROCEDURE proc_sync_delivered_orders(
    INOUT p_orders_updated  INTEGER DEFAULT 0,
    INOUT p_units_received  INTEGER DEFAULT 0
)
LANGUAGE plpgsql
AS $$
DECLARE
    CURSOR c_shipped IS
        SELECT order_id, s_id, total_items_count
        FROM   STOCK_ORDERS
        WHERE  order_status      = 'Shipped'
          AND  expected_delivery < CURRENT_DATE
        FOR UPDATE OF order_status;
    v_order     RECORD;
    v_item      RECORD;
BEGIN
    p_orders_updated := 0;
    p_units_received := 0;
    OPEN c_shipped;
    LOOP
        FETCH c_shipped INTO v_order;
        EXIT WHEN NOT FOUND;
        UPDATE STOCK_ORDERS
        SET    order_status = 'Delivered'
        WHERE  CURRENT OF c_shipped;
        p_orders_updated := p_orders_updated + 1;
        FOR v_item IN
            SELECT oi.v_id, oi.quantity
            FROM   ORDER_ITEMS oi
            WHERE  oi.order_id = v_order.order_id
        LOOP
            IF v_item.quantity IS NULL OR v_item.quantity <= 0 THEN
                RAISE NOTICE 'Skipping invalid quantity for order %', v_order.order_id;
                CONTINUE;
            END IF;
            UPDATE PRODUCT_VARIANTS
            SET    quantity_on_hand = quantity_on_hand + v_item.quantity,
                   last_date        = CURRENT_DATE
            WHERE  v_id = v_item.v_id;
            IF FOUND THEN
                p_units_received := p_units_received + v_item.quantity;
            END IF;
        END LOOP;
    END LOOP;
    CLOSE c_shipped;
    IF p_orders_updated = 0 THEN
        RAISE NOTICE 'proc_sync_delivered_orders: No overdue Shipped orders found.';
    ELSE
        RAISE NOTICE '% order(s) → Delivered, % unit(s) added to inventory.',
            p_orders_updated, p_units_received;
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION 'proc_sync_delivered_orders: unexpected error – %', SQLERRM;
END;
$$;
```

<img width="1339" height="817" alt="image" src="https://github.com/user-attachments/assets/5899705c-0956-4b1e-8656-1a4cc1d0dbda" />

**הוכחת הרצה - Procedure 1:**

**שלב 1 - לפני ההרצה (הזמנות Shipped שעבר מועד האספקה שלהן):**
```sql
SELECT order_id, order_status, expected_delivery
FROM stock_orders
WHERE order_status = 'Shipped'
  AND expected_delivery < CURRENT_DATE
ORDER BY expected_delivery
LIMIT 10;
```

<img width="1448" height="822" alt="image" src="https://github.com/user-attachments/assets/f08502bf-28b1-4e85-967a-bb4a3e697d96" />

**שלב 2 - הרצת הפרוצדורה:**
```sql
DO $$
DECLARE
    v_orders INTEGER := 0;
    v_units  INTEGER := 0;
BEGIN
    CALL proc_sync_delivered_orders(v_orders, v_units);
    RAISE NOTICE 'Result: orders=%, units=%', v_orders, v_units;
END;
$$;
```

<img width="1451" height="829" alt="image" src="https://github.com/user-attachments/assets/69308dd6-a36f-4e39-9b84-3f27be65fef8" />

**שלב 3 - אחרי ההרצה(הזמנות Delivered):**
```sql
SELECT order_id, order_status, expected_delivery
FROM stock_orders
WHERE order_status = 'Delivered'
ORDER BY order_id DESC
LIMIT 10;
```

<img width="1467" height="827" alt="image" src="https://github.com/user-attachments/assets/441ec8c8-dbc1-40b9-a800-04af58862546" />

**GUI:** סנכרון לוגיסטי אחרי אספקה.

**[View proc_sync_delivered_orders.sql](./Stage%204/proc_sync_delivered_orders.sql)**


### Procedure 2 - `proc_balance_nova_production_hours(p_target_hours_per_variant, INOUT p_rows_adjusted)`

**תיאור מילולי:**
פרוצדורה זו עוברת על כל שורות `WORKS_ON` של ווריאציות מותג **Nova**. לכל הקצאת (עובד, ווריאציה) שסטיית השעות מהיעד עולה על 10%, היא מעדכנת את השעות ל-`p_target_hours_per_variant`, מעדכנת את `work_time` המצטבר ב-`PRODUCT_VARIANTS`, ומתעדת את השינוי ב-`production_hours_log`.

**אלמנטי תכנות:** Explicit Cursor (FOR UPDATE) · RECORD · DML (UPDATE ×2 + INSERT) · IF/ELSIF/ELSE · EXCEPTION · FORMAT() · CONTINUE

**קוד הפרוצדורה:**
```sql
CREATE OR REPLACE PROCEDURE proc_balance_nova_production_hours(
    IN  p_target_hours_per_variant NUMERIC DEFAULT 8.0,
    INOUT p_rows_adjusted INTEGER DEFAULT 0
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_link        RECORD;
    v_new_hours   NUMERIC(5,2);
    v_nova_cnt    INTEGER;
    v_assign_cur  CURSOR FOR
        SELECT
            w.e_id,
            w.v_id,
            w.hours AS current_hours,
            e.e_name,
            p.p_name,
            v.work_time
        FROM works_on w
        JOIN employee e          ON w.e_id = e.e_id
        JOIN product_variants v  ON w.v_id = v.v_id
        JOIN products p          ON v.p_id = p.p_id
        WHERE p.p_brand = 'Nova';

BEGIN
    IF p_target_hours_per_variant IS NULL OR p_target_hours_per_variant <= 0 THEN
        RAISE EXCEPTION 'p_target_hours_per_variant must be positive';
    END IF;

    SELECT COUNT(*) INTO v_nova_cnt
    FROM works_on w
    JOIN product_variants v ON w.v_id = v.v_id
    JOIN products p ON v.p_id = p.p_id
    WHERE p.p_brand = 'Nova';

    IF v_nova_cnt = 0 THEN
        RAISE NOTICE 'proc_balance_nova_production_hours: no Nova WORKS_ON rows';
        RETURN;
    END IF;

    p_rows_adjusted := 0;

    OPEN v_assign_cur;
    LOOP
        FETCH v_assign_cur INTO v_link;
        EXIT WHEN NOT FOUND;

        IF v_link.work_time IS NOT NULL AND v_link.work_time > 0 THEN
            v_new_hours := ROUND(
                LEAST(p_target_hours_per_variant * (v_link.work_time / 10.0), 40.0),
                2
            );
        ELSE
            v_new_hours := p_target_hours_per_variant;
        END IF;

        IF v_link.current_hours IS DISTINCT FROM v_new_hours THEN
            INSERT INTO production_hours_log (e_id, v_id, old_hours, new_hours)
            VALUES (v_link.e_id, v_link.v_id, v_link.current_hours, v_new_hours);

            UPDATE works_on
            SET hours = v_new_hours
            WHERE e_id = v_link.e_id
              AND v_id = v_link.v_id;

            p_rows_adjusted := p_rows_adjusted + 1;
        END IF;
    END LOOP;
    CLOSE v_assign_cur;

    -- Sync aggregated work_time on variants (implicit cursor aggregate + DML)
    FOR v_link IN
        SELECT v.v_id, SUM(w.hours) AS total_hours
        FROM product_variants v
        JOIN works_on w ON v.v_id = w.v_id
        JOIN products p ON v.p_id = p.p_id
        WHERE p.p_brand = 'Nova'
        GROUP BY v.v_id
    LOOP
        UPDATE product_variants
        SET work_time = ROUND(v_link.total_hours, 2)
        WHERE v_id = v_link.v_id;
    END LOOP;

    RAISE NOTICE 'proc_balance_nova_production_hours: adjusted % assignment(s)', p_rows_adjusted;

EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'proc_balance_nova_production_hours error: %', SQLERRM;
        RAISE;
END;
$$;
```

<img width="1460" height="838" alt="image" src="https://github.com/user-attachments/assets/58b10d1d-7a84-4a82-9ea1-ed037a3e3a37" />

**הוכחת הרצה - Procedure 2:**

**שלב 1 - לפני ההרצה (שעות עובדים ב-Nova לפני האיזון):**
```sql
SELECT w.e_id, e.e_name, w.v_id, w.hours
FROM works_on w
JOIN employee e ON w.e_id = e.e_id
JOIN product_variants v ON w.v_id = v.v_id
JOIN products p ON v.p_id = p.p_id
WHERE p.p_brand = 'Nova'
ORDER BY w.e_id, w.v_id
LIMIT 15;
```

<img width="859" height="837" alt="image" src="https://github.com/user-attachments/assets/b847bb94-b9c5-41a9-8518-4a11beb87762" />

**שלב 2 - הרצת הפרוצדורה:**
```sql
DO $$
DECLARE v_adj INTEGER := 0;
BEGIN
    CALL proc_balance_nova_production_hours(8.0, v_adj);
    RAISE NOTICE 'Rows adjusted: %', v_adj;
END;
$$;
```

<img width="1460" height="840" alt="image" src="https://github.com/user-attachments/assets/49a1dfbf-f521-4e35-9d25-ff471f1b828c" />

**שלב 3 - אחרי ההרצה (שעות לאחר האיזון):**
```sql
SELECT w.e_id, e.e_name, w.v_id, w.hours
FROM works_on w
JOIN employee e ON w.e_id = e.e_id
JOIN product_variants v ON w.v_id = v.v_id
JOIN products p ON v.p_id = p.p_id
WHERE p.p_brand = 'Nova'
ORDER BY w.e_id, w.v_id
LIMIT 15;
```

<img width="1456" height="833" alt="image" src="https://github.com/user-attachments/assets/ccdd2108-2854-43ad-b1eb-ea7fd9ce2892" />

**שלב 4 - לוג השינויים:**
```sql
SELECT * FROM production_hours_log ORDER BY log_id DESC LIMIT 10;
```

<img width="1462" height="846" alt="image" src="https://github.com/user-attachments/assets/f1234b7f-1c4e-4ba5-9a18-5862b40205c2" />

**[proc_balance_nova_production_hours.sql](./Stage%204/proc_balance_nova_production_hours.sql)**


## Triggers

### Trigger 1 (UPDATE) - `trg_audit_variant_stock_change` on `PRODUCT_VARIANTS`

**תיאור מילולי:**
טריגר זה מופעל **לאחר** (AFTER) כל `UPDATE` על עמודות `quantity_on_hand` או `last_date` בטבלת `PRODUCT_VARIANTS`. הוא קובע את סיבת השינוי (`Stock increase` / `Stock decrease` / `Date update`) ומוסיף שורת תיעוד לטבלת `variant_audit_log`. במקרה של שגיאה, הטריגר מדפיס אזהרה מבלי לחסום את ה-UPDATE המקורי.

**אלמנטי תכנות:** BEFORE/AFTER Trigger · NEW/OLD records · IF/ELSIF/ELSE · DML (INSERT) · EXCEPTION (WARNING)

**קוד הטריגר:**
```sql
CREATE OR REPLACE FUNCTION trg_audit_variant_stock_change()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_reason VARCHAR(200);
BEGIN
    IF TG_OP <> 'UPDATE' THEN
        RETURN NEW;
    END IF;

    IF NEW.quantity_on_hand IS NOT DISTINCT FROM OLD.quantity_on_hand
       AND NEW.last_date IS NOT DISTINCT FROM OLD.last_date THEN
        RETURN NEW;
    END IF;

    IF NEW.quantity_on_hand < OLD.quantity_on_hand THEN
        v_reason := 'Stock decrease';
    ELSIF NEW.quantity_on_hand > OLD.quantity_on_hand THEN
        v_reason := 'Stock increase';
    ELSE
        v_reason := 'Date-only update';
    END IF;

    INSERT INTO variant_audit_log (
        v_id, old_qty, new_qty, old_date, new_date, change_reason
    ) VALUES (
        OLD.v_id,
        OLD.quantity_on_hand,
        NEW.quantity_on_hand,
        OLD.last_date,
        NEW.last_date,
        v_reason
    );

    RETURN NEW;

EXCEPTION
    WHEN OTHERS THEN
        RAISE WARNING 'Audit trigger failed for v_id=%: %', OLD.v_id, SQLERRM;
        RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_audit_variant_stock_change ON product_variants;

CREATE TRIGGER trg_audit_variant_stock_change
    AFTER UPDATE OF quantity_on_hand, last_date
    ON product_variants
    FOR EACH ROW
    EXECUTE FUNCTION trg_audit_variant_stock_change();
```

<img width="1464" height="832" alt="image" src="https://github.com/user-attachments/assets/1f000483-dda8-4e90-8455-6dcbd9540d74" />

**הוכחת הרצה - בדיקת Trigger 1:**

**שלב 1 - לפני ה-UPDATE (הכמות הנוכחית):**
```sql
SELECT v_id, quantity_on_hand, last_date
FROM product_variants
WHERE v_id = (SELECT v_id FROM product_variants LIMIT 1);
```

<img width="1461" height="837" alt="image" src="https://github.com/user-attachments/assets/88da7b75-72ff-41f7-abb6-1f3cc7fa7317" />

**שלב 2 - ביצוע ה-UPDATE (מפעיל את הטריגר):**
```sql
UPDATE product_variants
SET quantity_on_hand = quantity_on_hand + 5
WHERE v_id = (SELECT v_id FROM product_variants LIMIT 1);
```

<img width="1465" height="837" alt="image" src="https://github.com/user-attachments/assets/856a6e2c-b5e8-45d1-a4de-53f0f8715223" />

**שלב 3 - אחרי ה-UPDATE (הטריגר רשם ב-audit_log):**
```sql
SELECT * FROM variant_audit_log ORDER BY changed_at DESC LIMIT 3;
```

<img width="1468" height="841" alt="image" src="https://github.com/user-attachments/assets/04c168a4-c610-457a-af7c-9e8a8a15ad98" />

**[View trg_product_variant_audit.sql](./Stage%204/trg_product_variant_audit.sql)**


### Trigger 2 (INSERT + UPDATE) - `trg_guard_stock_order_status` on `STOCK_ORDERS`

**תיאור מילולי:**
טריגר זה מופעל **לפני** (BEFORE) כל `INSERT` או `UPDATE` על `STOCK_ORDERS`.
- **INSERT:** אם `order_status` הושאר NULL – ממלא אוטומטית `Pending`. אם `expected_delivery` הושאר NULL – ממלא ל-14 ימים מתאריך ההזמנה. אם `expected_delivery` לפני `order_date` – זורק EXCEPTION.
- **UPDATE:** מוודא שמעברי הסטטוס חוקיים: חוסם `Delivered → כל סטטוס אחר`, חוסם `Pending → Delivered` ישירות. מדפיס WARNING אם הזמנה מסומנת Delivered לפני תאריך האספקה הצפוי.

**אלמנטי תכנות:** BEFORE Trigger · TG_OP · NEW/OLD records · IF/ELSIF/ELSE · EXCEPTION · WARNING

**קוד הטריגר:**
```sql
CREATE OR REPLACE FUNCTION trg_guard_stock_order_status()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        IF NEW.order_status IS NULL THEN
            NEW.order_status := 'Pending';
        END IF;

        IF NEW.expected_delivery IS NULL THEN
            NEW.expected_delivery := NEW.order_date + INTERVAL '14 days';
        END IF;

        IF NEW.expected_delivery < NEW.order_date THEN
            RAISE EXCEPTION 'expected_delivery (%) cannot be before order_date (%)',
                NEW.expected_delivery, NEW.order_date
                USING ERRCODE = '23514';
        END IF;

        RETURN NEW;
    END IF;

    IF TG_OP = 'UPDATE' THEN
        IF OLD.order_status = 'Delivered' AND NEW.order_status <> 'Delivered' THEN
            RAISE EXCEPTION 'Cannot change status from Delivered back to %', NEW.order_status
                USING ERRCODE = '23514';
        END IF;

        IF OLD.order_status = 'Pending' AND NEW.order_status = 'Delivered' THEN
            RAISE EXCEPTION 'Order % must be Shipped before Delivered', NEW.order_id
                USING ERRCODE = '23514';
        END IF;

        IF NEW.order_status = 'Delivered' AND NEW.expected_delivery > CURRENT_DATE THEN
            RAISE WARNING 'Order % marked Delivered before expected_delivery (%)',
                NEW.order_id, NEW.expected_delivery;
        END IF;

        RETURN NEW;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_guard_stock_order_status ON stock_orders;

CREATE TRIGGER trg_guard_stock_order_status
    BEFORE INSERT OR UPDATE OF order_status, expected_delivery, order_date
    ON stock_orders
    FOR EACH ROW
    EXECUTE FUNCTION trg_guard_stock_order_status();
```

<img width="1463" height="830" alt="image" src="https://github.com/user-attachments/assets/e3a71995-43b3-416b-81eb-0c517d932d5c" />

**הוכחת הרצה - בדיקת Trigger 2:**

**שלב 1 - בדיקת חריגה: מעבר פסול (Pending → Delivered ישירות):**
```sql
UPDATE stock_orders
SET order_status = 'Delivered'
WHERE order_id = (SELECT order_id FROM stock_orders WHERE order_status = 'Pending' LIMIT 1);
-- ERROR: Order X must be Shipped before it can be Delivered.
```

<img width="1186" height="350" alt="image" src="https://github.com/user-attachments/assets/2c76feee-171f-4894-a5d3-0e36ab2025bd" />

**שלב 2 - מעבר חוקי (Pending → Shipped):**
```sql
UPDATE stock_orders
SET order_status = 'Shipped'
WHERE order_id = (SELECT order_id FROM stock_orders WHERE order_status = 'Pending' LIMIT 1);
```

<img width="1093" height="303" alt="image" src="https://github.com/user-attachments/assets/bad198a9-87d6-4930-9755-aabf556548ee" />

**שלב 3 - וידוא השינוי:**
```sql
SELECT order_id, order_status
FROM stock_orders
WHERE order_status = 'Shipped'
ORDER BY order_id DESC
LIMIT 5;
```

<img width="1445" height="839" alt="image" src="https://github.com/user-attachments/assets/0b70ed3f-837f-4bef-8827-63acd2aa0312" />

**[View trg_stock_order_status_guard.sql](./Stage%204/trg_stock_order_status_guard.sql)**


## Main Programs

### Main Program 1 - `main_inventory_operations.sql`

**תיאור:** קוראת ל-**Function 2** (`fn_restock_low_inventory`) ול-**Procedure 1** (`proc_sync_delivered_orders`), ואז מציגה סיכום של `replenishment_log` ו-`variant_audit_log`.

| Step | Call | Purpose |
|:-----|:-----|:--------|
| Before | `COUNT` low-stock Nova variants | מצב לפני |
| 1 | `fn_restock_low_inventory(40, 15, 100, 'Nova')` | ממלאת ווריאציות Nova מתחת ל-40 יחידות |
| 2 | `proc_sync_delivered_orders(v_orders, v_units)` | מסנכרנת הזמנות Shipped שאחר מועד האספקה |
| After | `replenishment_log` + `variant_audit_log` | מציגה תוצאות |

```sql
-- Main Program 1: Inventory operations
-- Invokes: fn_restock_low_inventory + proc_sync_delivered_orders

-- --- Before: sample low-stock count (Nova / warehouse 16) ---
SELECT COUNT(*) AS low_stock_nova_seattle
FROM product_variants pv
JOIN products p ON pv.p_id = p.p_id
WHERE p.p_brand = 'Nova'
  AND pv.w_id = 16
  AND pv.quantity_on_hand < 40;

-- --- Function: restock low Nova inventory ---
SELECT fn_restock_low_inventory(
    p_threshold   := 40,
    p_add_qty     := 15,
    p_max_updates := 100,
    p_brand       := 'Nova'
) AS variants_restocked;

-- --- Procedure: sync overdue Shipped → Delivered + receive stock ---
DO $$
DECLARE
    v_orders INTEGER := 0;
    v_units  INTEGER := 0;
BEGIN
    CALL proc_sync_delivered_orders(v_orders, v_units);
    RAISE NOTICE 'proc_sync_delivered_orders: orders=%, units received=%', v_orders, v_units;
END;
$$;

-- --- After: replenishment log tail ---
SELECT *
FROM replenishment_log
ORDER BY log_id DESC
LIMIT 10;

-- --- Audit log (trigger fires on UPDATE above) ---
SELECT *
FROM variant_audit_log
ORDER BY audit_id DESC
LIMIT 10;
```

<img width="1268" height="844" alt="image" src="https://github.com/user-attachments/assets/c1a601c7-d03e-4ae2-9968-979d719cada4" />

**הוכחת הרצה - Main Program 1:**

**שלב 1 - לפני ההרצה (ספירת ווריאציות מתחת ל-40):**
```sql
SELECT COUNT(*) AS low_stock_count
FROM product_variants
WHERE quantity_on_hand < 40;
```

<img width="1455" height="833" alt="image" src="https://github.com/user-attachments/assets/ad7e7570-47e9-4026-a213-1e2b53a17db7" />

**שלב 2 - הרצת תוכנית ראשית 1:**
```sql
DO $$
DECLARE
    v_restocked       INTEGER;
    v_orders_updated  INTEGER := 0;
    v_units_received  INTEGER := 0;
    v_rec             RECORD;
BEGIN
    RAISE NOTICE '=== MAIN PROGRAM 1 – Inventory Operations ===';
    SELECT fn_restock_low_inventory(40, 15, 200, NULL) INTO v_restocked;
    RAISE NOTICE 'Restocked: % variants', v_restocked;
    CALL proc_sync_delivered_orders(v_orders_updated, v_units_received);
    RAISE NOTICE 'Delivered: % orders, % units', v_orders_updated, v_units_received;
    FOR v_rec IN
        SELECT log_id, v_id, qty_before, qty_after
        FROM replenishment_log ORDER BY logged_at DESC LIMIT 10
    LOOP
        RAISE NOTICE '  log=% v_id=% %->%',
            v_rec.log_id, v_rec.v_id,
            v_rec.qty_before, v_rec.qty_after;
    END LOOP;
    RAISE NOTICE '=== Done ===';
END;
$$;
```

<img width="1472" height="854" alt="image" src="https://github.com/user-attachments/assets/2f210b5a-6388-4071-bcb2-66118fa73a08" />

**שלב 3 - אחרי ההרצה (בדיקת replenishment_log):**
```sql
SELECT * FROM replenishment_log ORDER BY logged_at DESC LIMIT 5;
```

<img width="1456" height="831" alt="image" src="https://github.com/user-attachments/assets/1bd424be-b020-40f3-9cc8-60eeddfecb2a" />

**[View main_inventory_operations.sql](./Stage%204/main_inventory_operations.sql)**


### Main Program 2 - `main_production_and_report.sql`

**תיאור:** קוראת ל-**Function 1** (`fn_get_low_stock_report` דרך REF CURSOR) ול-**Procedure 2** (`proc_balance_nova_production_hours`), ומציגה סיכום.

| Step | Call | Purpose |
|:-----|:-----|:--------|
| A | `fn_get_low_stock_report(50, 16)` + `FETCH ALL` | דוח מלאי נמוך למחסן 16 מ-REF CURSOR |
| B | `proc_balance_nova_production_hours(8.0, v_adjusted)` | מאזנת שעות Nova ל-8 שעות |
| After | `production_hours_log` + `WORKS_ON` sample | לוג ופירוט שעות אחרי האיזון |

```sql
-- Main Program 2: Production sync + low-stock report
-- Invokes: fn_get_low_stock_report (REF CURSOR) + proc_balance_nova_production_hours

BEGIN;

-- --- REF CURSOR function (must FETCH in same transaction) ---
SELECT fn_get_low_stock_report(50, 16);

FETCH ALL FROM low_stock_cur;

-- --- Procedure: balance Nova production hours ---
DO $$
DECLARE
    v_adjusted INTEGER := 0;
BEGIN
    CALL proc_balance_nova_production_hours(8.0, v_adjusted);
    RAISE NOTICE 'Nova hours adjusted: %', v_adjusted;
END;
$$;

COMMIT;

-- --- Production hours log ---
SELECT *
FROM production_hours_log
ORDER BY log_id DESC
LIMIT 10;

-- --- WORKS_ON sample after balance ---
SELECT e.e_name, p.p_name, v.v_color, w.hours, v.work_time
FROM works_on w
JOIN employee e ON w.e_id = e.e_id
JOIN product_variants v ON w.v_id = v.v_id
JOIN products p ON v.p_id = p.p_id
WHERE p.p_brand = 'Nova'
ORDER BY w.hours DESC
LIMIT 10;
```

<img width="1472" height="825" alt="image" src="https://github.com/user-attachments/assets/ecb7bd84-2152-4d7a-9434-4263f4aa9abe" />

**הוכחת הרצה - Main Program 2:**

**שלב 1 - לפני ההרצה (שעות Nova לפני האיזון):**
```sql
SELECT w.e_id, w.v_id, w.hours
FROM works_on w
JOIN product_variants v ON w.v_id = v.v_id
JOIN products p ON v.p_id = p.p_id
WHERE p.p_brand = 'Nova'
LIMIT 10;
```

<img width="1459" height="838" alt="image" src="https://github.com/user-attachments/assets/7b457a3b-0d8b-448d-bc7d-e66859684188" />

**שלב 2 - הרצת Part A (REF CURSOR):**
```sql
BEGIN;
SELECT fn_get_low_stock_report(50, NULL);
FETCH ALL FROM low_stock_cur;
COMMIT;
```

<img width="1471" height="826" alt="image" src="https://github.com/user-attachments/assets/703ac35e-54d1-4bcb-8202-3dbf6ea58074" />

**שלב 3 - הרצת Part B (Procedure + סיכום):**
```sql
DO $$
DECLARE v_adj INTEGER := 0; v_rec RECORD;
BEGIN
    RAISE NOTICE '=== MAIN PROGRAM 2 – Production & Report ===';
    CALL proc_balance_nova_production_hours(8.0, v_adj);
    RAISE NOTICE 'Production rows rebalanced: %', v_adj;
    FOR v_rec IN
        SELECT log_id, e_id, v_id, old_hours, new_hours
        FROM production_hours_log ORDER BY log_id DESC LIMIT 10
    LOOP
        RAISE NOTICE '  log=% e=% v=% old=% new=%',
            v_rec.log_id, v_rec.e_id, v_rec.v_id,
            v_rec.old_hours, v_rec.new_hours;
    END LOOP;
    RAISE NOTICE '=== Done ===';
END;
$$;
```

<img width="1458" height="843" alt="image" src="https://github.com/user-attachments/assets/826893d7-c643-46ef-b7fd-8f522792efbc" />

**שלב 4 - אחרי ההרצה (לוג השינויים):**
```sql
SELECT * FROM production_hours_log ORDER BY log_id DESC LIMIT 10;
```

<img width="1462" height="833" alt="image" src="https://github.com/user-attachments/assets/382511a6-246a-4faf-806b-08a65b34baa8" />

**[View main_production_and_report.sql](./Stage%204/main_production_and_report.sql)**


## Programming Elements Matrix

| Element | fn_get_low_stock | fn_restock | proc_sync | proc_balance | Trigger audit | Trigger status |
|:--------|:----------------:|:----------:|:---------:|:------------:|:-------------:|:--------------:|
| Explicit cursor | ✓ | | ✓ | ✓ | | |
| Implicit cursor (FOR) | | ✓ | ✓ | ✓ | | |
| REF CURSOR | ✓ | | | | | |
| DML (INSERT/UPDATE) | | ✓ | ✓ | ✓ | ✓ | |
| IF / branches | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| Loops | ✓ | ✓ | ✓ | ✓ | | |
| EXCEPTION | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| RECORD | ✓ | ✓ | ✓ | ✓ | | |


---

# Stage 5: GUI Application (Web Interface)

## Stage 5 Files

| File | Description |
|:-----|:------------|
| **[README.md](./Stage%205/README.md)** | Stage 5 standalone documentation |
| **[backend/app/main.py](./Stage%205/backend/app/main.py)** | FastAPI entry point — CORS, routers, global error handler |
| **[backend/app/config.py](./Stage%205/backend/app/config.py)** | Environment settings (DB credentials, JWT secret) |
| **[backend/app/database.py](./Stage%205/backend/app/database.py)** | PostgreSQL connection manager (psycopg2, context manager) |
| **[backend/app/auth.py](./Stage%205/backend/app/auth.py)** | JWT creation & verification, route protection dependency |
| **[backend/app/table_metadata.py](./Stage%205/backend/app/table_metadata.py)** | Central schema registry — PKs, FKs, read-only flags per table |
| **[backend/app/sql_fragments.py](./Stage%205/backend/app/sql_fragments.py)** | Reusable JOIN/SELECT fragments per table for FK resolution |
| **[backend/app/routers/auth.py](./Stage%205/backend/app/routers/auth.py)** | `POST /api/auth/login` — validates credentials, returns JWT |
| **[backend/app/routers/tables.py](./Stage%205/backend/app/routers/tables.py)** | Generic CRUD + Smart Update + FK options for all tables |
| **[backend/app/routers/works_on.py](./Stage%205/backend/app/routers/works_on.py)** | `GET /api/works-on` — employee–variant assignments with JOINs |
| **[backend/app/routers/required.py](./Stage%205/backend/app/routers/required.py)** | `GET /api/required` — material requirements per variant |
| **[backend/app/routers/orders.py](./Stage%205/backend/app/routers/orders.py)** | Stock orders with sync procedure button |
| **[backend/app/routers/order_items.py](./Stage%205/backend/app/routers/order_items.py)** | Order line items with human-readable variant descriptions |
| **[backend/app/routers/dashboard.py](./Stage%205/backend/app/routers/dashboard.py)** | Dashboard endpoints — Stage 2 queries + Stage 4 functions |
| **[backend/run_tests.py](./Stage%205/backend/run_tests.py)** | Full API test suite — 187 tests covering Auth, CRUD, monkey tests |
| **[frontend/src/pages/Dashboard.tsx](./Stage%205/frontend/src/pages/Dashboard.tsx)** | Dashboard page — KPI cards, stock alerts, active suppliers |
| **[frontend/src/pages/TableCrud.tsx](./Stage%205/frontend/src/pages/TableCrud.tsx)** | Generic CRUD table page — works for all 14 database tables |
| **[frontend/src/pages/Employee.tsx](./Stage%205/frontend/src/pages/Employee.tsx)** | Employee management (e_id, e_name, role, salary) |
| **[frontend/src/pages/Material.tsx](./Stage%205/frontend/src/pages/Material.tsx)** | Raw material management (m_id, m_name, weight_per_meter) |
| **[frontend/src/pages/OrderItems.tsx](./Stage%205/frontend/src/pages/OrderItems.tsx)** | Order items with readable variant names (JOIN) |
| **[frontend/src/pages/ProductionHours.tsx](./Stage%205/frontend/src/pages/ProductionHours.tsx)** | Works-on & production hours with employee + variant JOIN |


## Overview
בשלב זה פיתחנו ממשק ווב מלא לניהול מסד הנתונים **ClothoHub**. הממשק מחליף את העבודה הישירה ב-pgAdmin ומספק לספקים, מנהלי לוגיסטיקה ומנהלי ייצור סביבה נוחה, מאובטחת וידידותית למשתמש.

The application provides:
- **Login Screen** — JWT-secured gateway to the entire system
- **Dashboard** — KPI cards with real-time stock value, active suppliers, and low-stock alerts
- **Full CRUD** — Create, Read, Update, Delete for all 14 database tables
- **Smart Update** — entering a primary key auto-fills all other fields from the server
- **Human-Readable Foreign Keys** — `JOIN` queries replace raw IDs with meaningful names on every screen
- **Organic SQL Integration** — Stage 2 queries and Stage 4 functions/procedures are embedded directly into business screens, not in a separate "technical" page


## Tech Stack

| Layer | Technology | Role |
|:------|:-----------|:-----|
| **Database** | PostgreSQL | Data storage, functions, triggers from Stages 1–4 |
| **Backend** | FastAPI + psycopg2 | REST API, PostgreSQL connection |
| **Auth** | JWT (python-jose) | Route protection, stateless sessions |
| **Frontend** | React 18 + TypeScript | User interface |
| **Styling** | Tailwind CSS | Glassmorphism design system |
| **Build Tool** | Vite | Fast dev server and production bundler |


## Project Structure

```
Stage 5/
├── README.md
├── backend/
│   ├── requirements.txt           ← Python dependencies
│   ├── run_tests.py               ← Full API test suite (187 tests)
│   └── app/
│       ├── main.py                ← FastAPI app, CORS, global error handler
│       ├── config.py              ← Reads .env (DB credentials, JWT secret)
│       ├── database.py            ← psycopg2 connection context manager
│       ├── auth.py                ← JWT encode/decode, Bearer dependency
│       ├── table_metadata.py      ← PK/FK/read-only registry for all 14 tables
│       ├── sql_fragments.py       ← Per-table JOIN/SELECT fragments
│       └── routers/
│           ├── auth.py            ← POST /api/auth/login
│           ├── tables.py          ← Generic CRUD (all tables)
│           ├── works_on.py        ← GET /api/works-on
│           ├── required.py        ← GET /api/required
│           ├── orders.py          ← Stock orders + sync button
│           ├── order_items.py     ← Order items with variant JOINs
│           └── dashboard.py       ← Stage 2 queries + Stage 4 functions
└── frontend/
    ├── package.json
    ├── vite.config.ts
    └── src/
        ├── api/client.ts          ← Axios HTTP client with JWT header
        ├── context/AuthContext.tsx ← Global auth state
        ├── components/
        │   ├── Login.tsx
        │   ├── Layout.tsx         ← Sidebar navigation
        │   └── ProtectedRoute.tsx
        └── pages/
            ├── Dashboard.tsx
            ├── TableCrud.tsx      ← Generic CRUD page
            ├── Employee.tsx
            ├── Material.tsx
            ├── OrderItems.tsx
            └── ProductionHours.tsx
```


## Installation & Setup

### Prerequisites
1. **PostgreSQL** installed and running (port 5433)
2. Database `stage 4` created and populated through Stages 1–4:
   - Stage 1: `createTables.sql` + data population scripts
   - Stage 2: `Queries.sql`, constraints, indexes
   - Stage 3: `Integrate.sql` (schema integration)
   - Stage 4: `install_stage4.sql` (functions, procedures, triggers)
3. **Python 3.11+**
4. **Node.js 18+** and **npm**

### 1. Environment Variables

וודאו שקיים קובץ `.env` בתיקיית השורש של הפרויקט:

```env
DB_NAME=stage 4
DB_USER=postgres
DB_PASSWORD=your_password
DB_HOST=localhost
DB_PORT=5433

APP_USERNAME=admin
APP_PASSWORD=clothohub2025
JWT_SECRET=your-secret-key-here
```

### 2. Backend Setup

```bash
# From the project root directory:
cd "Stage 5/backend"

# Activate the shared virtual environment:
..\..\venv\Scripts\activate        # Windows
source ../../venv/bin/activate     # Linux/Mac

# Start the server:
uvicorn app.main:app --reload --port 8000
```

Verify the server is running: open `http://127.0.0.1:8000/docs` to access the Swagger UI.

### 3. Frontend Setup

```bash
cd "Stage 5/frontend"
npm install
npm run dev
```

Open: `http://localhost:5173`

**Default Login:** `admin` / `clothohub2025`

### 4. Run the API Test Suite

```bash
# With backend running on port 8000:
cd "Stage 5/backend"
python run_tests.py
# Expected result: 187/187 passed (100%)
```


## Architecture & Data Flow

```
┌─────────────────┐      JWT Bearer      ┌──────────────────┐      SQL      ┌───────────────┐
│   Browser       │  ──────────────────► │  FastAPI         │  ──────────► │  PostgreSQL   │
│   React + TS    │  ◄────────────────── │  Port 8000       │  ◄────────── │  stage 4 DB   │
│   Port 5173     │      JSON            └──────────────────┘   rows       └───────────────┘
└─────────────────┘
```

1. המשתמש מתחבר דרך **מסך ההתחברות** → השרת מאמת פרטים ומחזיר טוקן JWT
2. כל בקשה ל-API כוללת `Authorization: Bearer <token>` ← מוגן מצד שרת
3. **לוח הבקרה** טוען נתונים אמיתיים: שאילתות Stage 2 + פונקציות Stage 4
4. **דפי טבלה** מבצעים CRUD גנרי דרך `/api/tables/{table_name}`
5. **Smart Update:** `GET /api/tables/{table}/record?pk=X` מחזיר רשומה קיימת לטופס העריכה
6. **FK Options:** `GET /api/tables/{table}/fk-options/{column}` מספק רשימת dropdown קריאה


## System Features

### Full CRUD Capabilities
The system provides a **Login screen** as the main gateway. Once authenticated, the sidebar navigation grants access to all **14 database tables**, including junction tables (`WORKS_ON`, `REQUIRED`) and read-only audit log tables.

Every editable table fully supports the 4 CRUD operations:

| Operation | HTTP Method | Endpoint | Notes |
|:----------|:------------|:---------|:------|
| **Create** | `POST` | `/api/tables/{name}` | Provide all required fields including PK |
| **Read All** | `GET` | `/api/tables/{name}?limit=&offset=` | Paginated, FK-resolved |
| **Read One** | `GET` | `/api/tables/{name}/record?pk=` | Smart Update fetch |
| **Update** | `PUT` | `/api/tables/{name}` | Partial update (only changed fields) |
| **Delete** | `DELETE` | `/api/tables/{name}?pk=` | With confirmation dialog |

### Smart Update
בעת בחירת רשומה לעדכון, המערכת מזהה את המפתח הראשי ומושכת אוטומטית את כל שאר השדות מהשרת לתוך טופס העריכה. המשתמש רואה את הנתונים הקיימים ויכול לשנות רק את הנחוץ.

### Human-Readable Foreign Keys (JOINs)
בהתאם לדרישות הפרויקט, מזהים גולמיים אינם מוצגים לעולם בממשק. בכל המסכים (כגון `Order Items` ו-`Production Hours`), SQL `JOIN` מבוצע ברקע ומציג מידע משמעותי — למשל `"Gap Sporty Socks – Forest Green, Size M"` במקום Variant ID 4.

### Read-Only Protection
טבלאות לוג שמתעדכנות אוטומטית דרך טריגרים (`variant_audit_log`, `replenishment_log`, `production_hours_log`) מוגנות ב-**403 Forbidden** לכל ניסיון כתיבה מהממשק.


## Advanced SQL Integration

השילוב נעשה **בתוך המסכים העסקיים הרגילים** — ללא לשונית "שאילתות טכניות" נפרדת:

| Source | Integration in App | Location |
|:-------|:-------------------|:---------|
| Query 1 (Stage 2) | Warehouse stock value per warehouse | Dashboard — KPI card |
| Query 2 (Stage 2) | Active suppliers this quarter | Dashboard — suppliers panel |
| `fn_get_low_stock_report` (Stage 4) | Low stock alerts below threshold | Dashboard — alerts list |
| `proc_sync_delivered_orders` (Stage 4) | "Sync Delivered Orders" action button | Stock Orders screen |
| `proc_balance_nova_production_hours` (Stage 4) | "Balance Nova Hours" action button | Production Hours screen |


## API Reference

| Method | Endpoint | Description |
|:-------|:---------|:------------|
| `POST` | `/api/auth/login` | Authenticate and receive JWT token |
| `GET` | `/api/tables` | List all 14 tables with metadata |
| `GET` | `/api/tables/{name}/schema` | Get table schema (PK, columns, FK info) |
| `GET` | `/api/tables/{name}` | Get paginated rows (FK-resolved) |
| `GET` | `/api/tables/{name}/record?pk=` | Smart Update — fetch single record |
| `GET` | `/api/tables/{name}/fk-options/{col}` | FK dropdown options (value + label) |
| `POST` | `/api/tables/{name}` | Insert new row |
| `PUT` | `/api/tables/{name}` | Update existing row |
| `DELETE` | `/api/tables/{name}?pk=` | Delete row by primary key |
| `GET` | `/api/works-on` | Employee–variant assignments (with JOINs) |
| `GET` | `/api/required` | Material requirements per variant |
| `GET` | `/api/dashboard/warehouse-stock-value` | Stage 2 Query 1 |
| `GET` | `/api/dashboard/active-suppliers-quarter` | Stage 2 Query 2 |
| `GET` | `/api/dashboard/low-stock-alerts?threshold=` | Stage 4 `fn_get_low_stock_report` |
| `GET` | `/api/health` | Server health check |


## Screenshots & Demonstrations

### 1. System Login Screen
![Login Screen](./Stage%205/pages_img/image.png)

### 2. Main Dashboard — Stage 2 Queries & KPI Cards
![Dashboard](./Stage%205/pages_img/image-1.png)

### 3. Human-Readable Foreign Keys (JOINs)
![Foreign Keys](./Stage%205/pages_img/image-2.png)

### 4. Table Management & Smart Update
![Smart Update](./Stage%205/pages_img/image-3.png)

### 5. Executing a Stage 4 Procedure
![Stage 4 Procedure](./Stage%205/pages_img/image-4.png)


## Troubleshooting

| Problem | Solution |
|:--------|:---------|
| `connection refused` to PostgreSQL | Ensure PostgreSQL is running; verify `.env` credentials (host, port, dbname) |
| `401 Unauthorized` on every request | Re-login; check JWT has not expired (default: 30 min) |
| Stage 4 functions not found | Run `Stage 4/install_stage4.sql` in pgAdmin before starting the backend |
| Stage 3 tables missing | Run `Stage 3/Integrate.sql` before Stage 4 scripts |
| CORS errors in browser | Ensure backend runs on port **8000** and frontend on **5173** |
| `500` on POST/PUT | Check that you are providing the Primary Key — columns have no auto-increment (SERIAL) |
| Module not found (Python) | Activate the virtual environment: `venv\Scripts\activate` |
