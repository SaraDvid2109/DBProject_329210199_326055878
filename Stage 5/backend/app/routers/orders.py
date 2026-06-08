from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel

from app.auth import get_current_user
from app.database import get_db

router = APIRouter(prefix="/orders", tags=["orders"], dependencies=[Depends(get_current_user)])


class SyncOrdersResponse(BaseModel):
    orders_updated: int
    units_received: int
    message: str


@router.post("/sync", response_model=SyncOrdersResponse)
def sync_delivered_orders() -> SyncOrdersResponse:
    """Run proc_sync_delivered_orders — marks overdue Shipped orders as Delivered."""
    try:
        with get_db() as conn:
            with conn.cursor() as cur:
                cur.execute("CALL proc_sync_delivered_orders(0, 0)")
                row = cur.fetchone()
        orders_updated = int(row[0]) if row else 0
        units_received = int(row[1]) if row else 0
    except Exception as exc:
        raise HTTPException(status_code=500, detail=str(exc)) from exc

    return SyncOrdersResponse(
        orders_updated=orders_updated,
        units_received=units_received,
        message=f"Updated {orders_updated} order(s), received {units_received} unit(s) into stock",
    )
