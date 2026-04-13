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
