# Clothing Store Procurement & Inventory Management System

## 📌 Project Overview
This project presents a robust relational database schema designed for a retail clothing store's procurement and inventory operations. The system manages the end-to-end supply chain process, from maintaining supplier relationships and detailed product catalogs to handling purchase orders and real-time inventory tracking.

The architecture is normalized to **3NF** to ensure data integrity and eliminate redundancy, making it suitable for scalable retail management.

## 🏗️ Core Entities & Attributes
The system is built around 7 core entities, each containing essential attributes for comprehensive data management:

* **Suppliers**: Stores vendor contact information (`s_id`, `s_name`, `s_email`, `s_phone`, `s_city`).
* **Products**: The high-level product catalog (`p_id`, `p_name`, `p_category`, `p_brand`, `p_description`).
* **Product_Variants**: A **Weak Entity** representing specific items by size and color (`v_id`, `v_color`, `v_size`).
* **Price_Lists**: Manages supplier-specific pricing, including effective dates and lead times (`pr_id`, `unit_cost`, `effective_date`, `min_order_qty`, `lead_time`).
* **Purchase_Orders**: Tracks procurement transactions with vendors (`o_id`, `order_date`, `total_amount`, `order_status`, `expected_delivery`).
* **Order_Items**: Detailed breakdown of items within each purchase order, tracking specific quantities and historical costs (`item_id`, `unit_cost`, `quantity`, `line_total`, `discount_percent`).
* **Inventory**: Monitors stock levels and physical warehouse locations (`inv_id`, `quantity_on_hand`, `last_stock_check`, `warehouse_location`, `reorder_level`).

## 🔗 Relationships & Business Logic

### Identifying Relationship (Weak Entity)
The link between **Products** and **Product_Variants** is an identifying relationship (1:N). A variant (e.g., Blue, Size L) cannot exist without its parent product (e.g., Polo Shirt).

### Procurement Workflow
* **Suppliers to Orders**: A 1:N relationship (`Issues_To`) where a supplier is mandatory for every order, but a supplier can exist without existing orders (Optional Min Cardinality).
* **Orders to Items**: A 1:N relationship (`Contains`) ensures that one purchase order can include multiple line items. Both sides are mandatory, as an order must contain items to be valid.

### Pricing & Inventory
* **Pricing**: A Many-to-Many relationship between Suppliers and Variants is resolved via the **Price_Lists** junction table.
* **Inventory**: A **1:1 relationship** (`Stored_In`) links each unique variant to a specific inventory record for precise stock management.

## 🛠️ Key Design Decisions
* **Data Consistency**: Used `unit_cost` within `Order_Items` to freeze the price at the time of purchase, protecting historical financial data from future price list changes.
* **Integrity Constraints**: Implementation of Mandatory/Optional Min Cardinality rules to prevent "orphan" records.
* **Scalability**: The separation of `Products` and `Variants` allows for easy addition of new sizes or colors without duplicating general product data.
