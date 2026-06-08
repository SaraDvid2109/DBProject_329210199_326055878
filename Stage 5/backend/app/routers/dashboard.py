"""Dashboard endpoints – organic integration of Stage 2 queries & Stage 4 functions."""

from typing import Any

from fastapi import APIRouter, Depends, Query
from pydantic import BaseModel

from app.auth import get_current_user
from app.database import fetch_all, get_db

router = APIRouter(prefix="/dashboard", tags=["dashboard"], dependencies=[Depends(get_current_user)])


class BalanceHoursResponse(BaseModel):
    rows_adjusted: int
    message: str


@router.get("/warehouse-stock-value")
def warehouse_stock_value() -> list[dict[str, Any]]:
    """Stage 2 Query 1 – inventory value per warehouse (JOIN form)."""
    sql = """
        SELECT
            w.w_id,
            w.manager_name,
            w.w_location,
            w.w_phone,
            COUNT(DISTINCT pv.v_id)              AS variant_count,
            ROUND(SUM(pv.quantity_on_hand * p.p_price)::numeric, 2) AS total_stock_value
        FROM warehouses w
        JOIN product_variants pv ON w.w_id = pv.w_id
        JOIN products p ON pv.p_id = p.p_id
        GROUP BY w.w_id, w.manager_name, w.w_location, w.w_phone
        ORDER BY total_stock_value DESC
    """
    with get_db() as conn:
        return fetch_all(conn, sql)


@router.get("/active-suppliers-quarter")
def active_suppliers_this_quarter() -> list[dict[str, Any]]:
    """Stage 2 Query 2 – suppliers with orders in current quarter."""
    sql = """
        SELECT
            s.s_id,
            s.s_name,
            s.s_email,
            s.s_phone,
            COUNT(so.order_id)     AS orders_this_quarter,
            ROUND(SUM(so.total_amount)::numeric, 2) AS total_value
        FROM suppliers s
        JOIN stock_orders so ON s.s_id = so.s_id
        WHERE so.order_date >= DATE_TRUNC('quarter', CURRENT_DATE)
        GROUP BY s.s_id, s.s_name, s.s_email, s.s_phone
        HAVING COUNT(so.order_id) >= 1
        ORDER BY total_value DESC
    """
    with get_db() as conn:
        return fetch_all(conn, sql)


@router.get("/low-stock-alerts")
def low_stock_alerts(
    threshold: float = Query(50, ge=0),
    warehouse_id: float | None = Query(None),
) -> list[dict[str, Any]]:
    """Stage 4 fn_get_low_stock_report – shown on Dashboard."""
    with get_db() as conn:
        with conn.cursor() as cur:
            cur.execute(
                "SELECT fn_get_low_stock_report(%s, %s)",
                (threshold, warehouse_id),
            )
            cursor_name = cur.fetchone()[0]
            cur.execute(f'FETCH ALL IN "{cursor_name}"')
            columns = [desc[0] for desc in cur.description]
            rows = [dict(zip(columns, row)) for row in cur.fetchall()]
    return rows


@router.post("/balance-nova-hours", response_model=BalanceHoursResponse)
def balance_nova_production_hours(
    target_hours: float = Query(8.0, gt=0),
) -> BalanceHoursResponse:
    """Stage 4 proc_balance_nova_production_hours – callable from Variants page."""
    with get_db() as conn:
        with conn.cursor() as cur:
            cur.execute(
                "CALL proc_balance_nova_production_hours(%s, %s)",
                (target_hours, 0),
            )
            rows_adjusted = cur.fetchone()[0]
    return BalanceHoursResponse(
        rows_adjusted=rows_adjusted,
        message=f"Updated {rows_adjusted} Nova production assignment(s)",
    )

