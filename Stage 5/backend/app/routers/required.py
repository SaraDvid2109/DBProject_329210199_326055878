from typing import Any

# pyrefly: ignore [missing-import]
from fastapi import APIRouter, Depends, Query

from app.auth import get_current_user
from app.database import fetch_all, fetch_one, get_db
from app.sql_fragments import VARIANT_DETAILS_EXPR

router = APIRouter(prefix="/required", tags=["required"], dependencies=[Depends(get_current_user)])

LIST_SQL = f"""
    SELECT
        r.m_id,
        r.v_id,
        r.amount,
        COALESCE(m.m_name, 'Unknown Material') AS material_name,
        {VARIANT_DETAILS_EXPR} AS variant_details
    FROM required r
    LEFT JOIN material m ON r.m_id = m.m_id
    LEFT JOIN product_variants pv ON r.v_id = pv.v_id
    LEFT JOIN products p ON pv.p_id = p.p_id
    ORDER BY r.m_id, r.v_id
    LIMIT %s OFFSET %s
"""

COUNT_SQL = "SELECT COUNT(*) AS total FROM required"


def fetch_required(limit: int, offset: int) -> dict[str, Any]:
    with get_db() as conn:
        rows = fetch_all(conn, LIST_SQL, (limit, offset))
        count_row = fetch_one(conn, COUNT_SQL)
    return {"rows": rows, "total": count_row["total"] if count_row else 0}


@router.get("")
def list_required(
    limit: int = Query(100, ge=1, le=500),
    offset: int = Query(0, ge=0),
) -> dict[str, Any]:
    return fetch_required(limit, offset)
