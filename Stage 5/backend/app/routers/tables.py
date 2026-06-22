from typing import Any
import re
    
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
    column_choices: dict[str, list[str]] = {}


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


def _friendly_error(exc: Exception, meta_choices: dict[str, list[str]] | None = None) -> str:
    """Convert psycopg2 constraint errors to human-readable messages."""
    msg = str(exc)

    # NOT NULL violation
    if "violates not-null constraint" in msg or "null value in column" in msg:
        m = re.search(r'column "(\w+)"', msg)
        col = m.group(1) if m else "a required field"
        return f"Required field '{col}' cannot be empty."

    # UNIQUE / duplicate key
    if "violates unique constraint" in msg or "duplicate key value" in msg:
        m = re.search(r"Key \((.+?)\)=\((.+?)\)", msg)
        if m:
            return f"Duplicate value: a record with {m.group(1)} = '{m.group(2)}' already exists."
        return "Duplicate key: a record with this ID already exists."

    # FOREIGN KEY violation
    if "violates foreign key constraint" in msg:
        m = re.search(r"Key \((.+?)\)=\((.+?)\)", msg)
        if m:
            return f"Invalid reference: {m.group(1)} = '{m.group(2)}' does not exist in the referenced table."
        return "Foreign key violation: the referenced record does not exist."

    # CHECK violation
    if "violates check constraint" in msg:
        m = re.search(r'violates check constraint "(\w+)"', msg)
        constraint = m.group(1) if m else ""
        # Try to match constraint name to a column with known choices
        if meta_choices:
            for col, allowed in meta_choices.items():
                if col in constraint.lower() or constraint.lower() in col:
                    return (
                        f"Invalid value for '{col}'. "
                        f"Allowed values: {', '.join(allowed)}"
                    )
        return f"Value violates constraint '{constraint}'. Please check the allowed values for this field."

    # Datatype mismatch
    if "invalid input syntax" in msg:
        m = re.search(r'invalid input syntax for type (\w+): "(.+?)"', msg)
        if m:
            return f"Invalid value '{m.group(2)}': expected a {m.group(1)} value."

    # Fallback: return the raw message
    return msg


def _validate_business_rules(meta: TableMeta, data: dict[str, Any], conn, is_update=False):
    import re
    phone_pattern = re.compile(r'^\+?[\d\s-]{9,15}$')
    email_pattern = re.compile(r'^[\w\.-]+@[\w\.-]+\.\w+$')

    for k, v in data.items():
        if k.endswith('_phone') and v:
            if not phone_pattern.match(str(v)):
                raise HTTPException(status_code=400, detail=f"Invalid phone number format for '{k}'")
        if k.endswith('_email') and v:
            if not email_pattern.match(str(v)):
                raise HTTPException(status_code=400, detail=f"Invalid email format for '{k}'")
        if k in ['quantity', 'quantity_on_hand', 'total_amount', 'total_items_count', 'amount', 'unit_cost', 'p_price', 'work_time', 'hours'] and v is not None:
            if float(v) < 0:
                raise HTTPException(status_code=400, detail=f"Value for '{k}' must be non-negative")

    if meta.name == 'product_variants':
        p_id = data.get('p_id')
        if is_update and not p_id:
            v_id = data.get('v_id')
            if v_id:
                row = fetch_one(conn, "SELECT p_id FROM product_variants WHERE v_id = %(v_id)s", {"v_id": v_id})
                if row:
                    p_id = row['p_id']
        
        if p_id:
            prod = fetch_one(conn, "SELECT p_brand, c_id FROM products WHERE p_id = %(p_id)s", {"p_id": p_id})
            if prod:
                p_brand = prod['p_brand']
                c_id = prod['c_id']
                
                if 'work_time' in data:
                    work_time = data.get('work_time')
                    if p_brand != 'Nova' and work_time is not None and float(work_time) > 0:
                        raise HTTPException(status_code=400, detail="Only 'Nova' brand products can have production work_time. Must be empty for others.")
                        
                if 'w_id' in data and data.get('w_id') is not None:
                    expected_w_id = 16 if p_brand == 'Nova' else c_id
                    if int(data['w_id']) != int(expected_w_id):
                        wh = fetch_one(conn, "SELECT w_location FROM warehouses WHERE w_id = %(w_id)s", {"w_id": expected_w_id})
                        w_name = wh['w_location'] if wh else str(expected_w_id)
                        raise HTTPException(status_code=400, detail=f"Warehouse constraint failed. Product belongs to warehouse: {w_name} based on brand/category specialization.")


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
        column_choices=meta.choices,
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
            _validate_business_rules(meta, data, conn, is_update=False)
            row = fetch_one(conn, sql, data)
    except Exception as exc:
        raise HTTPException(status_code=500, detail=_friendly_error(exc, meta.choices)) from exc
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
            _validate_business_rules(meta, params, conn, is_update=True)
            row = fetch_one(conn, sql, params)
    except Exception as exc:
        raise HTTPException(status_code=500, detail=_friendly_error(exc, meta.choices)) from exc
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
