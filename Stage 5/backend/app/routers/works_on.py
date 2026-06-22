from typing import Any

# pyrefly: ignore [missing-import]
from fastapi import APIRouter, Depends, Query

from app.auth import get_current_user
from app.database import fetch_all, fetch_one, get_db
from app.sql_fragments import EMPLOYEE_NAME_EXPR, VARIANT_DETAILS_EXPR

router = APIRouter(prefix="/works-on", tags=["works-on"], dependencies=[Depends(get_current_user)])

LIST_SQL = f"""
    SELECT
        wo.e_id,
        wo.v_id,
        wo.hours,
        {EMPLOYEE_NAME_EXPR} AS employee_name,
        {VARIANT_DETAILS_EXPR} AS variant_details
    FROM works_on wo
    LEFT JOIN employee e ON wo.e_id = e.e_id
    LEFT JOIN product_variants pv ON wo.v_id = pv.v_id
    LEFT JOIN products p ON pv.p_id = p.p_id
    ORDER BY wo.e_id, wo.v_id
    LIMIT %s OFFSET %s
"""

COUNT_SQL = "SELECT COUNT(*) AS total FROM works_on"


def fetch_works_on(limit: int, offset: int) -> dict[str, Any]:
    with get_db() as conn:
        rows = fetch_all(conn, LIST_SQL, (limit, offset))
        count_row = fetch_one(conn, COUNT_SQL)
    return {"rows": rows, "total": count_row["total"] if count_row else 0}


@router.get("")
def list_works_on(
    limit: int = Query(100, ge=1, le=500),
    offset: int = Query(0, ge=0),
) -> dict[str, Any]:
    return fetch_works_on(limit, offset)
