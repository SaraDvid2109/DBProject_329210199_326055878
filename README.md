# ClothoHub: Inventory & Procurement System

## Project Information
* **Prepared by:** Ayala Biton, Sara David
* **System Name:** ClothoHub
* **Module:** Inventory & Supplier Procurement Management


## Table of Contents
- [Stage 1: Design and Build the Database](#stage-1-design-and-build-the-database)
  - [Introduction](#-introduction)
  - [AI-Generated Prototypes](#-ai-generated-prototypes)
  - [ERD (Entity-Relationship Diagram)](#-erd-entity-relationship-diagram)
  - [DSD (Data Structure Diagram)](#-dsd-data-structure-diagram)
  - [SQL Scripts](#-sql-scripts)
  - [Data Population Methods](#-data-population-methods)
  - [Backup & Recovery](#-backup--recovery)
- [Phase 2: Integration](#phase-2-integration)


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

**[View category_data](./Stage%201/DataImportFiles/category_data.sql)**



## Backup & Recovery
Ensuring data safety is a core part of the system's maintenance.

* **Data Backup:** We performed a full "Plain Text" SQL backup, exporting both the schema (tables, triggers) and the populated data.
* **Data Recovery:** The system can be fully restored using the pgAdmin Restore tool or by executing the generated `.sql` script in the Query Tool.
* **[View Backup File](./Stage%201/backup/stage1_full_backup.sql)**
