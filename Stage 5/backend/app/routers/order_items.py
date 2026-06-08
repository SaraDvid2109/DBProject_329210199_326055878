from typing import Any

from fastapi import APIRouter, Depends, Query

from app.auth import get_current_user
from app.database import fetch_all, fetch_one, get_db

router = APIRouter(prefix="/order-items", tags=["order-items"], dependencies=[Depends(get_current_user)])

LIST_SQL = """
    SELECT
        oi.item_id,
        oi.order_id,
        oi.quantity,
        oi.line_total,
        TRIM(
            COALESCE(p.p_brand, '') || ' ' || COALESCE(p.p_name, 'Unknown Product')
            || ' - ' || COALESCE(pv.v_color, '?')
            || ', Size ' || COALESCE(pv.v_size, '?')
        ) AS variant_details
    FROM order_items oi
    LEFT JOIN product_variants pv ON oi.v_id = pv.v_id
    LEFT JOIN products p ON pv.p_id = p.p_id
    ORDER BY oi.item_id
    LIMIT %s OFFSET %s
"""

COUNT_SQL = "SELECT COUNT(*) AS total FROM order_items"


def fetch_order_items(limit: int, offset: int) -> dict[str, Any]:
    with get_db() as conn:
        rows = fetch_all(conn, LIST_SQL, (limit, offset))
        count_row = fetch_one(conn, COUNT_SQL)
    return {"rows": rows, "total": count_row["total"] if count_row else 0}


@router.get("")
def list_order_items(
    limit: int = Query(100, ge=1, le=500),
    offset: int = Query(0, ge=0),
) -> dict[str, Any]:
    return fetch_order_items(limit, offset)
