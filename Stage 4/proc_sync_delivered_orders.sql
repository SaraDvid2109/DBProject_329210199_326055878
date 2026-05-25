-- ==========================================
-- Procedure 1: proc_sync_delivered_orders
-- Marks overdue Shipped orders as Delivered and bumps related stock
-- Elements: explicit cursor, RECORD, IF, LOOP, DML, EXCEPTION
-- ==========================================

CREATE OR REPLACE PROCEDURE proc_sync_delivered_orders(
    INOUT p_orders_updated INTEGER DEFAULT 0,
    INOUT p_units_received  INTEGER DEFAULT 0
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_order       RECORD;
    v_item        RECORD;
    v_order_cur   CURSOR FOR
        SELECT order_id, order_date, expected_delivery, s_id, total_items_count
        FROM stock_orders
        WHERE order_status = 'Shipped'
          AND expected_delivery < CURRENT_DATE
        ORDER BY expected_delivery;

    v_pending_cnt INTEGER;
BEGIN
    p_orders_updated := 0;
    p_units_received  := 0;

    SELECT COUNT(*) INTO v_pending_cnt
    FROM stock_orders
    WHERE order_status = 'Shipped'
      AND expected_delivery < CURRENT_DATE;

    IF v_pending_cnt = 0 THEN
        RAISE NOTICE 'proc_sync_delivered_orders: no overdue Shipped orders';
        RETURN;
    END IF;

    RAISE NOTICE 'Processing % overdue Shipped order(s)...', v_pending_cnt;

    OPEN v_order_cur;
    LOOP
        FETCH v_order_cur INTO v_order;
        EXIT WHEN NOT FOUND;

        BEGIN
            UPDATE stock_orders
            SET order_status = 'Delivered'
            WHERE order_id = v_order.order_id
              AND order_status = 'Shipped';

            IF NOT FOUND THEN
                CONTINUE;
            END IF;

            p_orders_updated := p_orders_updated + 1;

            -- Per line item: increase warehouse stock (product variants)
            FOR v_item IN
                SELECT oi.v_id, oi.quantity, oi.m_id
                FROM order_items oi
                WHERE oi.order_id = v_order.order_id
                  AND oi.v_id IS NOT NULL
            LOOP
                UPDATE product_variants
                SET quantity_on_hand = quantity_on_hand + v_item.quantity,
                    last_date        = CURRENT_DATE
                WHERE v_id = v_item.v_id;

                IF FOUND THEN
                    p_units_received := p_units_received + v_item.quantity;
                END IF;
            END LOOP;

        EXCEPTION
            WHEN OTHERS THEN
                RAISE NOTICE 'Skipped order % due to error: %', v_order.order_id, SQLERRM;
        END;
    END LOOP;
    CLOSE v_order_cur;

    RAISE NOTICE 'proc_sync_delivered_orders done: % orders, % units added to stock',
        p_orders_updated, p_units_received;

EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'proc_sync_delivered_orders failed: %', SQLERRM;
        RAISE;
END;
$$;
