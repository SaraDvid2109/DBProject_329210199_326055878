-- ==========================================
-- Stage 4 – Full install (run in pgAdmin Query Tool or psql)
-- Prerequisites: Stage 1–3 applied, backup3 restored or current DB
-- ==========================================

\i AlterTable.sql
\i fn_get_low_stock_report.sql
\i fn_restock_low_inventory.sql
\i proc_sync_delivered_orders.sql
\i proc_balance_nova_production_hours.sql
\i trg_product_variant_audit.sql
\i trg_stock_order_status_guard.sql

-- Optional: run main programs after install
-- \i main_inventory_operations.sql
-- \i main_production_and_report.sql
