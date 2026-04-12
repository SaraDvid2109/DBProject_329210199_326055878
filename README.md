# ClothoHub: Inventory & Procurement System

## Project Information
* **Prepared by:** Ayala Biton, Sara David
* **System Name:** ClothoHub
* **Module:** Inventory & Supplier Procurement Management


## Table of Contents
- [Phase 1: Design and Build the Database](#phase-1-design-and-build-the-database)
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
To ensure a robust dataset of **5,000+ records** (with core tables exceeding **20,000+**), three methods were utilized:

### 1. Python Scripts (Advanced Logic)
Used for complex dependencies between brands and suppliers using the `Faker` library.
* **Source:** `Stage 1/Programing/script1.py`
* ![Python Screenshot](INSERT_PATH_TO_SCREENSHOT_HERE)

### 2. External Generation Tools (Mockaroo)
Used for static entities like Categories and Suppliers to ensure standardized naming conventions.
* **Source:** `Stage 1/mockarooFiles/suppliers_data_MOCK_DATA.csv`
* ![Mockaroo Screenshot](INSERT_PATH_TO_SCREENSHOT_HERE)

### 3. CSV/Direct SQL Import
Initial warehouse locations and historical order headers were imported directly via the pgAdmin Import tool.
* **Source:** `Stage 1/DataImportFiles/warehouses_data.csv`
* ![Import Screenshot](INSERT_PATH_TO_SCREENSHOT_HERE)


## Backup & Recovery
Ensuring data safety is a core part of the system's maintenance.

* **Data Backup:** We performed a full "Plain Text" SQL backup, exporting both the schema (tables, triggers) and the populated data.
    * **[View Backup File](./Stage%201/backup/stage1_full_backup.sql)**
    * ![Backup Screenshot](INSERT_PATH_TO_SCREENSHOT_HERE)
* **Data Recovery:** The system can be fully restored using the pgAdmin Restore tool or by executing the generated `.sql` script in the Query Tool.
    * ![Recovery Screenshot](INSERT_PATH_TO_SCREENSHOT_HERE)
