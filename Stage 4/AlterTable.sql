-- ==========================================
-- Stage 4 – Schema changes for PL/pgSQL programs
-- Run AFTER Stage 3 (Integrate.sql + data population)
-- ==========================================

-- Audit trail for PRODUCT_VARIANTS quantity/date changes (UPDATE trigger)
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

-- Log rows written by fn_restock_low_inventory
CREATE TABLE IF NOT EXISTS replenishment_log (
    log_id     SERIAL PRIMARY KEY,
    v_id       NUMERIC(10) NOT NULL,
    qty_before NUMERIC(5),
    qty_added  NUMERIC(5) NOT NULL,
    qty_after  NUMERIC(5),
    logged_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Log hours adjustments from proc_balance_nova_production_hours
CREATE TABLE IF NOT EXISTS production_hours_log (
    log_id      SERIAL PRIMARY KEY,
    e_id        INTEGER NOT NULL,
    v_id        NUMERIC(10) NOT NULL,
    old_hours   NUMERIC(5,2),
    new_hours   NUMERIC(5,2),
    adjusted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Optional index for audit queries
CREATE INDEX IF NOT EXISTS idx_variant_audit_v_id
    ON variant_audit_log(v_id);
