from typing import Any
    
# pyrefly: ignore [missing-import]
from fastapi import APIRouter, Depends, HTTPException, Query
# pyrefly: ignore [missing-import]
from pydantic import BaseModel

from app.auth import get_current_user
from app.database import execute, fetch_all, fetch_one, get_db
from app.table_metadata import (
    ForeignKeyMeta,
    TableMeta,
    build_dynamic_select,
    get_table,
    is_composite_pk,
    list_tables,
)

router = APIRouter(prefix="/tables", tags=["tables"], dependencies=[Depends(get_current_user)])


class TableInfo(BaseModel):
    name: str
    label: str
    primary_key: str | list[str]
    read_only: bool
    columns: list[dict[str, Any]]
    foreign_keys: list[dict[str, Any]]


class RowPayload(BaseModel):
    data: dict[str, Any]


def _get_columns(conn, table_name: str) -> list[dict[str, Any]]:
    sql = """
        SELECT column_name, data_type, is_nullable, column_default
        FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = %s
        ORDER BY ordinal_position
    """
    return fetch_all(conn, sql, (table_name,))


def _serialize_fk(fk: ForeignKeyMeta) -> dict[str, Any]:
    return {
        "column": fk.column,
        "ref_table": fk.ref_table,
        "ref_column": fk.ref_column,
        "display_columns": fk.display_columns,
        "label": fk.label,
    }


@router.get("")
def get_all_tables() -> list[dict[str, Any]]:
    return [{"name": t.name, "label": t.label, "read_only": t.read_only} for t in list_tables()]


@router.get("/{table_name}/schema", response_model=TableInfo)
def get_schema(table_name: str) -> TableInfo:
    try:
        meta = get_table(table_name)
    except KeyError as exc:
        raise HTTPException(status_code=404, detail="Table not found") from exc

    with get_db() as conn:
        columns = _get_columns(conn, meta.name)

    return TableInfo(
        name=meta.name,
        label=meta.label,
        primary_key=meta.primary_key,
        read_only=meta.read_only,
        columns=columns,
        foreign_keys=[_serialize_fk(fk) for fk in meta.foreign_keys],
    )


@router.get("/{table_name}/fk-options/{column}")
def get_fk_options(table_name: str, column: str) -> list[dict[str, Any]]:
    try:
        meta = get_table(table_name)
    except KeyError as exc:
        raise HTTPException(status_code=404, detail="Table not found") from exc

    fk = next((f for f in meta.foreign_keys if f.column == column), None)
    if not fk:
        raise HTTPException(status_code=404, detail="Foreign key not found")

    if len(fk.display_columns) == 1:
        label_sql = f"{fk.display_columns[0]}::text"
    else:
        label_sql = " || ' – ' || ".join(f"{c}::text" for c in fk.display_columns)

    sql = f"""
        SELECT {fk.ref_column} AS value, ({label_sql}) AS label
        FROM {fk.ref_table}
        ORDER BY label
        LIMIT 500
    """
    with get_db() as conn:
        return fetch_all(conn, sql)


@router.get("/{table_name}")
def list_rows(
    table_name: str,
    limit: int = Query(100, ge=1, le=500),
    offset: int = Query(0, ge=0),
) -> dict[str, Any]:
    try:
        meta = get_table(table_name)
    except KeyError as exc:
        raise HTTPException(status_code=404, detail="Table not found") from exc

    if table_name == "order_items":
        from app.routers.order_items import fetch_order_items

        return fetch_order_items(limit, offset)

    if table_name == "works_on":
        from app.routers.works_on import fetch_works_on

        return fetch_works_on(limit, offset)

    if table_name == "required":
        from app.routers.required import fetch_required

        return fetch_required(limit, offset)

    with get_db() as conn:
        columns = [c["column_name"] for c in _get_columns(conn, meta.name)]
        sql = build_dynamic_select(meta, columns, limit, offset)
        rows = fetch_all(conn, sql, (limit, offset))
        count_row = fetch_one(conn, f"SELECT COUNT(*) AS total FROM {meta.name}")
    return {"rows": rows, "total": count_row["total"] if count_row else 0}


@router.get("/{table_name}/record")
def get_record_by_pk(
    table_name: str,
    pk: str = Query(..., description="Primary key value, or comma-separated for composite"),
) -> dict[str, Any]:
    """Smart Update: fetch existing row by primary key."""
    try:
        meta = get_table(table_name)
    except KeyError as exc:
        raise HTTPException(status_code=404, detail="Table not found") from exc

    with get_db() as conn:
        if is_composite_pk(meta):
            pk_values = pk.split(",")
            pk_cols = meta.primary_key
            if len(pk_values) != len(pk_cols):
                raise HTTPException(status_code=400, detail="Invalid composite primary key")
            where = " AND ".join(f"{c} = %s" for c in pk_cols)
            sql = f"SELECT * FROM {meta.name} WHERE {where}"
            row = fetch_one(conn, sql, tuple(pk_values))
        else:
            sql = f"SELECT * FROM {meta.name} WHERE {meta.primary_key} = %s"
            row = fetch_one(conn, sql, (pk,))

    if not row:
        raise HTTPException(status_code=404, detail="Record not found")
    return {"data": row}


@router.post("/{table_name}")
def create_row(table_name: str, body: RowPayload) -> dict[str, Any]:
    try:
        meta = get_table(table_name)
    except KeyError as exc:
        raise HTTPException(status_code=404, detail="Table not found") from exc
    if meta.read_only:
        raise HTTPException(status_code=403, detail="Table is read-only")

    data = {k: v for k, v in body.data.items() if v is not None and v != ""}
    if not data:
        raise HTTPException(status_code=400, detail="No data provided")

    cols = ", ".join(data.keys())
    placeholders = ", ".join(f"%({k})s" for k in data.keys())
    sql = f"INSERT INTO {meta.name} ({cols}) VALUES ({placeholders}) RETURNING *"

    try:
        with get_db() as conn:
            row = fetch_one(conn, sql, data)
    except Exception as exc:
        raise HTTPException(status_code=500, detail=str(exc)) from exc
    return {"data": row}


@router.put("/{table_name}")
def update_row(table_name: str, body: RowPayload) -> dict[str, Any]:
    try:
        meta = get_table(table_name)
    except KeyError as exc:
        raise HTTPException(status_code=404, detail="Table not found") from exc
    if meta.read_only:
        raise HTTPException(status_code=403, detail="Table is read-only")

    data = body.data
    if is_composite_pk(meta):
        pk_cols = meta.primary_key
        missing = [c for c in pk_cols if c not in data]
        if missing:
            raise HTTPException(status_code=400, detail=f"Missing PK columns: {missing}")
        set_cols = {k: v for k, v in data.items() if k not in pk_cols}
        where = " AND ".join(f"{c} = %({c})s" for c in pk_cols)
    else:
        if meta.primary_key not in data:
            raise HTTPException(status_code=400, detail="Primary key required")
        set_cols = {k: v for k, v in data.items() if k != meta.primary_key}
        where = f"{meta.primary_key} = %({meta.primary_key})s"

    if not set_cols:
        raise HTTPException(status_code=400, detail="No fields to update")

    set_sql = ", ".join(f"{k} = %({k})s" for k in set_cols)
    sql = f"UPDATE {meta.name} SET {set_sql} WHERE {where} RETURNING *"
    if is_composite_pk(meta):
        pk_cols = meta.primary_key
        params = {**set_cols, **{k: data[k] for k in pk_cols}}
    else:
        params = {**set_cols, meta.primary_key: data[meta.primary_key]}

    try:
        with get_db() as conn:
            row = fetch_one(conn, sql, params)
    except Exception as exc:
        raise HTTPException(status_code=500, detail=str(exc)) from exc
    if not row:
        raise HTTPException(status_code=404, detail="Record not found")
    return {"data": row}


@router.delete("/{table_name}")
def delete_row(
    table_name: str,
    pk: str = Query(..., description="Primary key value, or comma-separated for composite"),
) -> dict[str, str]:
    try:
        meta = get_table(table_name)
    except KeyError as exc:
        raise HTTPException(status_code=404, detail="Table not found") from exc
    if meta.read_only:
        raise HTTPException(status_code=403, detail="Table is read-only")

    try:
        with get_db() as conn:
            if is_composite_pk(meta):
                pk_values = pk.split(",")
                pk_cols = meta.primary_key
                where = " AND ".join(f"{c} = %s" for c in pk_cols)
                affected = execute(conn, f"DELETE FROM {meta.name} WHERE {where}", tuple(pk_values))
            else:
                affected = execute(conn, f"DELETE FROM {meta.name} WHERE {meta.primary_key} = %s", (pk,))
    except Exception as exc:
        raise HTTPException(status_code=500, detail=str(exc)) from exc

    if affected == 0:
        raise HTTPException(status_code=404, detail="Record not found")
    return {"message": "Deleted successfully"}
