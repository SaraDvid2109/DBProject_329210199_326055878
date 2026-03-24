# Clothing Store Inventory & Procurement System 👗

## 📌 Project Overview
This project focuses on the design and implementation of a relational database for a clothing store. It manages warehouses, product categories, specific product items with variations (color, size), and the procurement process from suppliers.

## 🏗️ Logical Design (ERD & DSD)
[cite_start]The system architecture is designed to handle complex retail data, including JSON fields for dynamic descriptions and full tracking of stock movements.

### Entities & Key Attributes
* **Warehouses**: Tracks physical locations, capacity, and management (`w_id`, `w_location`, `capacity`, `w_phone`, `manager_name`).
* **Category**: Organizes products into logical groups (`c_id`, `c_name`).
* [cite_start]**Products**: Base product definitions (`p_id`, `p_name`, `p_brand`, `p_price`) with dynamic descriptions stored in **JSON**.
* **Product_Variants**: Specific stock items tracking color, size, and quantity on hand (`v_id`, `v_size`, `v_color`, `quantity_on_hand`, `last_date`).
* **Suppliers**: Vendor details (`s_id`, `s_name`, `s_email`, `s_address`, `s_phone`).
* **Stock_Orders**: Procurement headers tracking dates and status (`order_id`, `order_date`, `order_status`, `expected_delivery`).
* [cite_start]**Order_Items**: Detailed line items for each order, including `unit_cost` and `item_remarks` in **JSON** format.

## 📉 Normalization & Functional Dependencies
[cite_start]The database is normalized to **3NF (Third Normal Form)** to ensure data integrity and minimize redundancy.

### Normalization Rationale:
* **1NF**: All attributes are atomic; for example, product descriptions are handled via JSON or separate fields, and each cell contains a single value.
* **2NF**: There are no partial dependencies; all non-key attributes (like `p_name` or `s_name`) depend entirely on the whole primary key.
* **3NF**: There are no transitive dependencies; for instance, a supplier's phone number depends on the `s_id`, not on an order ID.

### Functional Dependencies (Examples):
* `p_id` → `p_name`, `p_brand`, `p_price`, `c_id`
* `s_id` → `s_name`, `s_email`, `s_phone`, `s_address`
* `v_id` → `v_size`, `v_color`, `p_id`, `w_id`

## 📥 Data Population Methods
[cite_start]To meet the project requirements, data will be populated using three distinct methods[cite: 269]:
1. [cite_start]**Python Scripts**: Using the `Faker` library to generate 500+ realistic records for central tables like `Products` and `Variants`[cite: 270, 274].
2. [cite_start]**External Tools**: Generating static data for `Category` and `Suppliers` via Mockaroo/GenerateData[cite: 271].
3. [cite_start]**CSV/Excel Import**: Bulk loading warehouse and initial order data directly into pgAdmin[cite: 272].

## 💾 Backup & Recovery
[cite_start]A full database backup is maintained to allow for a 1:1 restoration of both schema and data[cite: 277, 278].
