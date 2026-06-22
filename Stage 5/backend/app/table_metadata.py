"""Table definitions: primary keys, labels, FK joins for human-readable display."""

from dataclasses import dataclass, field


@dataclass
class ForeignKeyMeta:
    column: str
    ref_table: str
    ref_column: str
    display_columns: list[str]
    label: str


@dataclass
class TableMeta:
    name: str
    label: str
    primary_key: str | list[str]
    read_only: bool = False
    foreign_keys: list[ForeignKeyMeta] = field(default_factory=list)
    hidden_columns: list[str] = field(default_factory=list)
    choices: dict[str, list[str]] = field(default_factory=dict)  # column → allowed values list


TABLES: dict[str, TableMeta] = {
    "warehouses": TableMeta(
        name="warehouses",
        label="Warehouses",
        primary_key="w_id",
    ),
    "category": TableMeta(
        name="category",
        label="Categories",
        primary_key="c_id",
    ),
    "products": TableMeta(
        name="products",
        label="Products",
        primary_key="p_id",
        foreign_keys=[
            ForeignKeyMeta("c_id", "category", "c_id", ["c_name"], "Category"),
        ],
        choices={
            "p_brand": ["Zara", "Nike", "Levi s", "Adidas", "H&M", "Gucci", "Prada", "Uniqlo", "Diesel", "Gap", "Nova"],
        },
    ),
    "product_variants": TableMeta(
        name="product_variants",
        label="Product Variants",
        primary_key="v_id",
        foreign_keys=[
            ForeignKeyMeta("p_id", "products", "p_id", ["p_name", "p_brand"], "Product"),
            ForeignKeyMeta("w_id", "warehouses", "w_id", ["w_location"], "Warehouse"),
        ],
        choices={
            "v_color": ["Black", "White", "Navy Blue", "Charcoal Grey", "Forest Green", "Burgundy", "Beige", "Royal Blue"],
            "body_category": ["Adults", "Unisex", "Maternity", "Plus Size", "Kids", "One Size", "Infants", "Women", "Men"],
            "fit_type": ["Slim", "Regular", "Oversized", "Wide Fit", "Standard Fit", "Narrow Fit", "One Size"],
        },
    ),
    "suppliers": TableMeta(
        name="suppliers",
        label="Suppliers",
        primary_key="s_id",
    ),
    "stock_orders": TableMeta(
        name="stock_orders",
        label="Stock Orders",
        primary_key="order_id",
        foreign_keys=[
            ForeignKeyMeta("s_id", "suppliers", "s_id", ["s_name"], "Supplier"),
        ],
        choices={
            "order_status": ["Pending", "Shipped", "Delivered"],
        },
    ),
    "order_items": TableMeta(
        name="order_items",
        label="Order Items",
        primary_key="item_id",
        foreign_keys=[
            ForeignKeyMeta("order_id", "stock_orders", "order_id", ["order_date", "order_status"], "Order"),
            ForeignKeyMeta("v_id", "product_variants", "v_id", ["v_color", "v_size"], "Variant"),
            ForeignKeyMeta("m_id", "material", "m_id", ["m_name"], "Material"),
        ],
    ),
    "material": TableMeta(
        name="material",
        label="Materials",
        primary_key="m_id",
    ),
    "employee": TableMeta(
        name="employee",
        label="Employees",
        primary_key="e_id",
    ),
    "works_on": TableMeta(
        name="works_on",
        label="Production Hours",
        primary_key=["e_id", "v_id"],
        foreign_keys=[
            ForeignKeyMeta("e_id", "employee", "e_id", ["e_name"], "Employee"),
            ForeignKeyMeta("v_id", "product_variants", "v_id", ["v_color", "v_size"], "Variant"),
        ],
    ),
    "required": TableMeta(
        name="required",
        label="Material Requirements",
        primary_key=["m_id", "v_id"],
        foreign_keys=[
            ForeignKeyMeta("m_id", "material", "m_id", ["m_name"], "Material"),
            ForeignKeyMeta("v_id", "product_variants", "v_id", ["v_color", "v_size"], "Variant"),
        ],
    ),
    "variant_audit_log": TableMeta(
        name="variant_audit_log",
        label="Variant Audit Log",
        primary_key="audit_id",
        read_only=True,
    ),
    "replenishment_log": TableMeta(
        name="replenishment_log",
        label="Replenishment Log",
        primary_key="log_id",
        read_only=True,
    ),
    "production_hours_log": TableMeta(
        name="production_hours_log",
        label="Production Hours Log",
        primary_key="log_id",
        read_only=True,
    ),
}

def get_table(name: str) -> TableMeta:
    key = name.lower()
    if key not in TABLES:
        raise KeyError(f"Unknown table: {name}")
    return TABLES[key]


def list_tables() -> list[TableMeta]:
    return list(TABLES.values())


def is_composite_pk(meta: TableMeta) -> bool:
    return isinstance(meta.primary_key, list)


def build_select_sql(meta: TableMeta, limit: int = 200, offset: int = 0) -> str:
    """Build SELECT with JOINs for FK display columns."""
    base_cols = [f"t.{meta.primary_key}" if isinstance(meta.primary_key, str) else "t.*"]
    if isinstance(meta.primary_key, str):
        base_cols = [f"t.{c}" for c in _table_columns_placeholder(meta)]
    else:
        base_cols = [f"t.{c}" for c in _composite_and_data_columns(meta)]

    joins: list[str] = []
    select_extras: list[str] = []
    for i, fk in enumerate(meta.foreign_keys):
        alias = f"fk{i}"
        display_expr = " || ' – ' || ".join(
            f"COALESCE({alias}.{col}::text, '')" for col in fk.display_columns
        )
        if len(fk.display_columns) == 1:
            display_expr = f"COALESCE({alias}.{fk.display_columns[0]}::text, '')"
        select_extras.append(f"{display_expr} AS {fk.column}__display")
        joins.append(
            f"LEFT JOIN {fk.ref_table} {alias} ON t.{fk.column} = {alias}.{fk.ref_column}"
        )

    cols_sql = ", ".join(base_cols + select_extras)
    joins_sql = "\n".join(joins)
    return f"""
        SELECT {cols_sql}
        FROM {meta.name} t
        {joins_sql}
        ORDER BY {meta.primary_key if isinstance(meta.primary_key, str) else ', '.join('t.' + c for c in meta.primary_key)}
        LIMIT {limit} OFFSET {offset}
    """


def _table_columns_placeholder(meta: TableMeta) -> list[str]:
    """Columns fetched via information_schema at runtime; placeholder for non-FK cols."""
    fk_cols = {fk.column for fk in meta.foreign_keys}
    hidden = set(meta.hidden_columns)
    # Will be replaced dynamically in router
    return [meta.primary_key] + [fk.column for fk in meta.foreign_keys]


def build_dynamic_select(meta: TableMeta, columns: list[str], limit: int = 200, offset: int = 0) -> str:
    visible = [c for c in columns if c not in meta.hidden_columns]
    base_cols = [f"t.{c}" for c in visible]
    joins: list[str] = []
    select_extras: list[str] = []
    for i, fk in enumerate(meta.foreign_keys):
        if fk.column not in visible:
            continue
        alias = f"fk{i}"
        if len(fk.display_columns) == 1:
            display_expr = f"COALESCE({alias}.{fk.display_columns[0]}::text, '')"
        else:
            display_expr = " || ' – ' || ".join(
                f"COALESCE({alias}.{col}::text, '')" for col in fk.display_columns
            )
        select_extras.append(f"{display_expr} AS {fk.column}__display")
        joins.append(
            f"LEFT JOIN {fk.ref_table} {alias} ON t.{fk.column} = {alias}.{fk.ref_column}"
        )
    cols_sql = ", ".join(base_cols + select_extras)
    joins_sql = "\n".join(joins)
    pk_order = (
        f"t.{meta.primary_key}"
        if isinstance(meta.primary_key, str)
        else ", ".join(f"t.{c}" for c in meta.primary_key)
    )
    return f"""
        SELECT {cols_sql}
        FROM {meta.name} t
        {joins_sql}
        ORDER BY {pk_order}
        LIMIT %s OFFSET %s
    """


def _composite_and_data_columns(meta: TableMeta) -> list[str]:
    pk_cols = meta.primary_key if isinstance(meta.primary_key, list) else [meta.primary_key]
    fk_cols = [fk.column for fk in meta.foreign_keys if fk.column not in pk_cols]
    return pk_cols + fk_cols + ["hours", "amount"]  # junction table data cols
