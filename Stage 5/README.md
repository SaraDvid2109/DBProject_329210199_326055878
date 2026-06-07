# Stage 5 – Inventory Pro GUI

A full-featured desktop application built with **Python + CustomTkinter** that connects to the PostgreSQL `temp` database (port 5433) and provides a modern dark-mode graphical interface for all CRUD operations plus advanced queries, functions and procedures from Stages 2 and 4.

---

## Requirements

- Python 3.10+
- PostgreSQL running on `localhost:5433` with database `temp`
- The `.env` file in the project root (already configured)

## Installation

```bash
pip install -r requirements.txt
```

## Running

```bash
python app.py
```

---

## Screens

| Screen | Description |
|---|---|
| **Login** | Connect to DB – fields pre-filled from `.env` |
| **Dashboard** | 4 KPI cards + Top-5 Best Sellers table |
| **Products** | Full CRUD – shows category name (no raw IDs) |
| **Variants** | Full CRUD – shows product name & warehouse location |
| **Warehouses** | Full CRUD |
| **Suppliers** | Full CRUD |
| **Orders** | Full CRUD + Order Items sub-table |
| **Employees** | Full CRUD + WORKS_ON assignments sub-table |
| **Materials** | Full CRUD + REQUIRED usage sub-table |
| **Advanced** | Stage 2 Queries + Stage 4 Functions/Procedures |

## Advanced Operations

### Queries (Stage 2)
- **Q1** – Warehouse Stock Value (JOIN)
- **Q3** – Low Stock Products (avg qty < 60)
- **Q6** – Inactive Suppliers (60+ days)
- **Q7** – Top 5 Best-Selling Variants

### Functions (Stage 4)
- **`fn_get_low_stock_report(threshold, w_id)`** – Returns variants below stock threshold via REFCURSOR
- **`fn_restock_low_inventory(threshold, add_qty, max_updates, brand)`** – Restocks low variants, returns count

### Procedures (Stage 4)
- **`proc_sync_delivered_orders()`** – Marks overdue Shipped→Delivered, updates stock
- **`proc_balance_nova_production_hours(target_hours)`** – Normalizes Nova WORKS_ON hours

---

## Project Structure

```
Stage 5/
├── app.py               # Entry point – Login + Main window
├── db.py                # DB connection manager (reads ../.env)
├── pages/
│   ├── __init__.py
│   ├── _base_crud.py    # Shared CRUD frame base class
│   ├── dashboard.py
│   ├── products.py
│   ├── variants.py
│   ├── warehouses.py
│   ├── suppliers.py
│   ├── orders.py
│   ├── employees.py
│   ├── materials.py
│   └── advanced.py
├── requirements.txt
└── README.md
```

## Student IDs
329210199 | 326055878
