
CREATE OR REPLACE FUNCTION update_order_header_totals()
RETURNS TRIGGER AS $$
DECLARE
    target_order_id NUMERIC(5);
BEGIN
   
    IF (TG_OP = 'DELETE') THEN
        target_order_id := OLD.order_id;
    ELSE
        target_order_id := NEW.order_id;
    END IF;

    UPDATE stock_orders
    SET 
        total_amount = (
            SELECT COALESCE(SUM(line_total), 0)
            FROM order_items
            WHERE order_id = target_order_id
        ),

        total_items_count = (
            SELECT COALESCE(SUM(quantity), 0)
            FROM order_items
            WHERE order_id = target_order_id
        )
    WHERE order_id = target_order_id;

    RETURN NULL; 
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_refresh_stock_order_totals ON order_items;

CREATE TRIGGER trg_refresh_stock_order_totals
AFTER INSERT OR UPDATE OR DELETE ON order_items
FOR EACH ROW
EXECUTE FUNCTION update_order_header_totals();