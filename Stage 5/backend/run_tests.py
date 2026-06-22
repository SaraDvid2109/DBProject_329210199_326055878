"""
Comprehensive API test suite for ClothoHub Stage 5.
Tests: auth, CRUD for all tables, input validation, monkey tests, dashboard, special endpoints.
"""
import json
import sys
import urllib.error
import urllib.request

BASE = "http://127.0.0.1:8000/api"
TOKEN = None
PASS = 0
FAIL = 0


# ──────────────────────────────────────────────
# HTTP helpers
# ──────────────────────────────────────────────

def req(method, path, data=None, auth=True, token_override=None):
    url = f"{BASE}{path}"
    headers = {"Content-Type": "application/json"}
    t = token_override or TOKEN
    if auth and t:
        headers["Authorization"] = f"Bearer {t}"
    body = json.dumps(data).encode() if data is not None else None
    request = urllib.request.Request(url, data=body, headers=headers, method=method)
    try:
        with urllib.request.urlopen(request) as resp:
            return resp.status, json.loads(resp.read())
    except urllib.error.HTTPError as e:
        try:
            return e.code, json.loads(e.read())
        except Exception:
            return e.code, {}


def check(name, condition, detail=""):
    global PASS, FAIL
    if condition:
        PASS += 1
        print(f"  OK  {name}")
    else:
        FAIL += 1
        print(f"  FAIL  {name}" + (f"  ->  {detail}" if detail else ""))


def section(title):
    print(f"\n{'='*55}")
    print(f"  {title}")
    print(f"{'='*55}")


def get_max_id(table, pk_col):
    """Query the max PK in a table, return max+1 for test inserts."""
    status, body = req("GET", f"/tables/{table}?limit=1000&offset=0")
    if status == 200 and body.get("rows"):
        ids = [r.get(pk_col, 0) for r in body["rows"] if r.get(pk_col) is not None]
        return max(ids) + 1 if ids else 1
    return 99001


# ──────────────────────────────────────────────
# 1. AUTH
# ──────────────────────────────────────────────

def test_auth():
    global TOKEN
    section("1. AUTH")

    status, body = req("POST", "/auth/login", {"username": "admin", "password": "clothohub2025"}, auth=False)
    check("POST /auth/login valid credentials -> 200", status == 200, f"got {status}")
    check("Response contains access_token", "access_token" in body)
    if "access_token" in body:
        TOKEN = body["access_token"]
        check("Token is non-empty string", isinstance(TOKEN, str) and len(TOKEN) > 10)

    status, body = req("POST", "/auth/login", {"username": "admin", "password": "WRONG"}, auth=False)
    check("POST /auth/login wrong password -> 401", status == 401, f"got {status}")

    status, body = req("POST", "/auth/login", {"username": "hacker", "password": "clothohub2025"}, auth=False)
    check("POST /auth/login wrong username -> 401", status == 401, f"got {status}")

    status, body = req("POST", "/auth/login", {}, auth=False)
    check("POST /auth/login empty body -> non-200", status != 200, f"got {status}")

    status, body = req("GET", "/tables", auth=False)
    check("GET /tables no token -> 401", status == 401, f"got {status}")

    status, body = req("GET", "/tables", auth=False, token_override="garbage.token.here")
    check("GET /tables garbage token -> 401", status == 401, f"got {status}")


# ──────────────────────────────────────────────
# 2. TABLE LIST & SCHEMAS
# ──────────────────────────────────────────────

EXPECTED_TABLES = [
    "warehouses", "category", "products", "product_variants",
    "suppliers", "stock_orders", "order_items", "material",
    "employee", "works_on", "required",
    "variant_audit_log", "replenishment_log", "production_hours_log",
]

def test_table_list():
    section("2. TABLE LIST")
    status, body = req("GET", "/tables")
    check("GET /tables -> 200", status == 200, f"got {status}")
    check("Returns a list", isinstance(body, list), str(type(body)))
    if isinstance(body, list):
        names = {t["name"] for t in body}
        for t in EXPECTED_TABLES:
            check(f"  table '{t}' present", t in names)


def test_schemas():
    section("3. TABLE SCHEMAS")
    for table in EXPECTED_TABLES:
        status, body = req("GET", f"/tables/{table}/schema")
        check(f"GET /tables/{table}/schema -> 200", status == 200, f"got {status} {body}")
        if status == 200:
            check(f"  has primary_key", "primary_key" in body)
            check(f"  has columns list", isinstance(body.get("columns"), list))

    status, body = req("GET", "/tables/nonexistent_table/schema")
    check("GET /tables/nonexistent -> 404", status == 404, f"got {status}")


# ──────────────────────────────────────────────
# 3. READ ALL TABLES
# ──────────────────────────────────────────────

def test_read_all():
    section("4. READ ALL TABLES")
    for table in EXPECTED_TABLES:
        status, body = req("GET", f"/tables/{table}?limit=10&offset=0")
        check(f"GET /tables/{table} -> 200", status == 200, f"got {status}")
        if status == 200:
            check(f"  has 'rows' key", "rows" in body)
            check(f"  has 'total' key", "total" in body)
            check(f"  rows is list", isinstance(body.get("rows"), list))

    status, body = req("GET", "/tables/warehouses?limit=5&offset=99999")
    check("Pagination huge offset -> 200 with empty rows", status == 200 and isinstance(body.get("rows"), list))

    status, body = req("GET", "/tables/employee?limit=1&offset=0")
    check("limit=1 returns at most 1 row", status == 200 and len(body.get("rows", [])) <= 1)


# ──────────────────────────────────────────────
# 4. CRUD — CATEGORY (PK must be provided)
# ──────────────────────────────────────────────

def test_crud_category():
    section("5. CRUD — CATEGORY (manual PK)")
    new_id = get_max_id("category", "c_id")

    # CREATE valid
    status, body = req("POST", "/tables/category", {"data": {"c_id": new_id, "c_name": f"TestCategory_{new_id}"}})
    check("POST category valid -> 200", status in (200, 201), f"got {status} {body.get('detail','')}")
    created_id = None
    if status in (200, 201) and "data" in body:
        created_id = body["data"].get("c_id")
        check("  created record has c_id", created_id is not None)

    # CREATE duplicate PK
    status2, _ = req("POST", "/tables/category", {"data": {"c_id": new_id, "c_name": "Duplicate"}})
    check("POST category duplicate PK -> 500 (DB constraint)", status2 == 500, f"got {status2}")

    # CREATE missing required c_name
    status3, b3 = req("POST", "/tables/category", {"data": {"c_id": new_id + 1}})
    check("POST category missing c_name (NOT NULL) -> 500", status3 == 500, f"got {status3} {b3.get('detail','')}")

    if created_id is not None:
        # GET by PK
        s, b = req("GET", f"/tables/category/record?pk={created_id}")
        check("GET /record by pk -> 200", s == 200, f"got {s}")
        check("  c_name correct", b.get("data", {}).get("c_name") == f"TestCategory_{new_id}")

        # UPDATE
        s, b = req("PUT", "/tables/category", {"data": {"c_id": created_id, "c_name": "UpdatedCategory"}})
        check("PUT category -> 200", s == 200, f"got {s} {b.get('detail','')}")
        if s == 200:
            check("  updated c_name reflected", b.get("data", {}).get("c_name") == "UpdatedCategory")

        # UPDATE non-existent
        s, b = req("PUT", "/tables/category", {"data": {"c_id": 999999, "c_name": "X"}})
        check("PUT category non-existent -> 404", s == 404, f"got {s}")

        # DELETE
        s, b = req("DELETE", f"/tables/category?pk={created_id}")
        check("DELETE category -> 200", s == 200, f"got {s} {b}")

        # Verify gone
        s, b = req("GET", f"/tables/category/record?pk={created_id}")
        check("  record gone after delete -> 404", s == 404, f"got {s}")

    # DELETE non-existent
    s, b = req("DELETE", "/tables/category?pk=999999")
    check("DELETE non-existent category -> 404", s == 404, f"got {s}")

    # Empty data
    s, b = req("POST", "/tables/category", {"data": {}})
    check("POST category empty data -> 400", s == 400, f"got {s}")


# ──────────────────────────────────────────────
# 5. CRUD — WAREHOUSES
# ──────────────────────────────────────────────

def test_crud_warehouses():
    section("6. CRUD — WAREHOUSES (manual PK)")
    new_id = get_max_id("warehouses", "w_id")

    status, body = req("POST", "/tables/warehouses", {"data": {
        "w_id": new_id,
        "w_location": "Test City",
        "manager_name": "Test Manager",
        "w_phone": "050-0000000",
    }})
    check("POST warehouses valid -> 200", status in (200, 201), f"got {status} {body.get('detail','')}")
    if status in (200, 201) and "data" in body:
        wid = body["data"].get("w_id")
        if wid:
            s, b = req("PUT", "/tables/warehouses", {"data": {"w_id": wid, "w_location": "Updated City"}})
            check("PUT warehouses -> 200", s == 200, f"got {s} {b.get('detail','')}")
            s, b = req("DELETE", f"/tables/warehouses?pk={wid}")
            check("DELETE warehouses -> 200", s == 200, f"got {s}")


# ──────────────────────────────────────────────
# 6. CRUD — MATERIAL
# ──────────────────────────────────────────────

def test_crud_material():
    section("7. CRUD — MATERIAL (manual PK)")
    new_id = get_max_id("material", "m_id")

    status, body = req("POST", "/tables/material", {"data": {
        "m_id": new_id,
        "m_name": "TestFabric",
        "weight_per_meter": 1.5,
        "color": "Blue",
    }})
    check("POST material valid -> 200", status in (200, 201), f"got {status} {body.get('detail','')}")
    if status in (200, 201) and "data" in body:
        mid = body["data"].get("m_id")
        if mid:
            s, b = req("PUT", "/tables/material", {"data": {"m_id": mid, "m_name": "UpdatedFabric", "color": "Red"}})
            check("PUT material -> 200", s == 200, f"got {s} {b.get('detail','')}")
            s, _ = req("DELETE", f"/tables/material?pk={mid}")
            check("DELETE material -> 200", s == 200)


# ──────────────────────────────────────────────
# 7. CRUD — EMPLOYEE
# ──────────────────────────────────────────────

def test_crud_employee():
    section("8. CRUD — EMPLOYEE (manual PK)")
    new_id = get_max_id("employee", "e_id")

    status, body = req("POST", "/tables/employee", {"data": {
        "e_id": new_id,
        "e_name": "Test Worker",
        "e_phone": "050-1234567",
        "role": "Tester",
        "salary": 5000,
    }})
    check("POST employee valid -> 200", status in (200, 201), f"got {status} {body.get('detail','')}")
    if status in (200, 201) and "data" in body:
        eid = body["data"].get("e_id")
        if eid:
            s, b = req("PUT", "/tables/employee", {"data": {"e_id": eid, "salary": 9999}})
            check("PUT employee -> 200", s == 200, f"got {s} {b.get('detail','')}")
            if s == 200:
                check("  updated salary reflected", b.get("data", {}).get("salary") in (9999, "9999"))
            s, _ = req("DELETE", f"/tables/employee?pk={eid}")
            check("DELETE employee -> 200", s == 200)


# ──────────────────────────────────────────────
# 8. READ-ONLY TABLES
# ──────────────────────────────────────────────

def test_readonly():
    section("9. READ-ONLY TABLE PROTECTION")
    for table in ["variant_audit_log", "replenishment_log", "production_hours_log"]:
        s, b = req("POST", f"/tables/{table}", {"data": {"log_id": 1}})
        check(f"POST {table} (read-only) -> 403", s == 403, f"got {s}")
        s, b = req("PUT", f"/tables/{table}", {"data": {"log_id": 1}})
        check(f"PUT {table} (read-only) -> 403", s == 403, f"got {s}")
        s, b = req("DELETE", f"/tables/{table}?pk=1")
        check(f"DELETE {table} (read-only) -> 403", s == 403, f"got {s}")


# ──────────────────────────────────────────────
# 9. SPECIAL ENDPOINTS
# ──────────────────────────────────────────────

def test_special_endpoints():
    section("10. SPECIAL ENDPOINTS")

    s, b = req("GET", "/works-on?limit=10&offset=0")
    check("GET /works-on -> 200", s == 200, f"got {s} {b}")
    if s == 200:
        check("  has rows + total", "rows" in b and "total" in b)

    s, b = req("GET", "/required?limit=10&offset=0")
    check("GET /required -> 200", s == 200, f"got {s} {b}")
    if s == 200:
        check("  has rows + total", "rows" in b and "total" in b)

    s, b = req("GET", "/tables/order_items?limit=10&offset=0")
    check("GET /tables/order_items -> 200", s == 200, f"got {s} {b}")


# ──────────────────────────────────────────────
# 10. DASHBOARD ENDPOINTS
# ──────────────────────────────────────────────

def test_dashboard():
    section("11. DASHBOARD ENDPOINTS")

    s, b = req("GET", "/dashboard/warehouse-stock-value")
    check("GET /dashboard/warehouse-stock-value -> 200", s == 200, f"got {s} {b}")
    check("  returns list", isinstance(b, list))

    s, b = req("GET", "/dashboard/active-suppliers-quarter")
    check("GET /dashboard/active-suppliers-quarter -> 200", s == 200, f"got {s} {b}")
    check("  returns list", isinstance(b, list))

    s, b = req("GET", "/dashboard/low-stock-alerts?threshold=50")
    check("GET /dashboard/low-stock-alerts -> 200", s == 200, f"got {s} {b}")
    check("  returns list", isinstance(b, list))

    s, b = req("GET", "/dashboard/low-stock-alerts?threshold=0")
    check("threshold=0 -> 200", s == 200, f"got {s}")

    s, b = req("GET", "/dashboard/low-stock-alerts?threshold=-1")
    check("threshold=-1 -> 422 (validation)", s == 422, f"got {s}")


# ──────────────────────────────────────────────
# 11. FK OPTIONS
# ──────────────────────────────────────────────

def test_fk_options():
    section("12. FK OPTIONS")

    s, b = req("GET", "/tables/products/fk-options/c_id")
    check("GET /fk-options/c_id (products) -> 200", s == 200, f"got {s} {b}")
    if s == 200:
        check("  returns list", isinstance(b, list))
        if b:
            check("  each item has value+label", "value" in b[0] and "label" in b[0])

    s, b = req("GET", "/tables/works_on/fk-options/e_id")
    check("GET /fk-options/e_id (works_on) -> 200", s == 200, f"got {s} {b}")

    s, b = req("GET", "/tables/products/fk-options/nonexistent_col")
    check("GET /fk-options/nonexistent_col -> 404", s == 404, f"got {s}")


# ──────────────────────────────────────────────
# 12. INPUT VALIDATION / MONKEY TESTS
# ──────────────────────────────────────────────

def test_monkey():
    section("13. MONKEY / EDGE-CASE TESTS")
    new_id = get_max_id("category", "c_id") + 5000  # Far-future ID to avoid conflicts

    # XSS string - should be stored as plain text (safe), or DB may reject
    s, b = req("POST", "/tables/category", {"data": {"c_id": new_id, "c_name": "<script>alert(1)</script>"}})
    check("XSS string in c_name -> server handles (200 or 400 or 500 safe)", s in (200, 201, 400, 422, 500), f"got {s} {b.get('detail','')}")
    if s in (200, 201):
        cid = b.get("data", {}).get("c_id")
        if cid:
            req("DELETE", f"/tables/category?pk={cid}")

    # SQL injection - parameterized queries should be safe
    new_id += 1
    s, b = req("POST", "/tables/category", {"data": {"c_id": new_id, "c_name": "'; DROP TABLE category; --"}})
    check("SQL injection in c_name -> server handles safely (200/400/500)", s in (200, 201, 400, 422, 500), f"got {s} {b.get('detail','')}")
    if s in (200, 201):
        cid = b.get("data", {}).get("c_id")
        if cid:
            req("DELETE", f"/tables/category?pk={cid}")

    # Very long string (exceeds VARCHAR limit)
    new_id += 1
    s, b = req("POST", "/tables/category", {"data": {"c_id": new_id, "c_name": "X" * 5000}})
    check("Very long c_name (5000 chars) -> server handles", s in (200, 201, 400, 422, 500), f"got {s}")
    if s in (200, 201):
        cid = b.get("data", {}).get("c_id")
        if cid:
            req("DELETE", f"/tables/category?pk={cid}")

    # Null value for NOT NULL column
    new_id += 1
    s, b = req("POST", "/tables/category", {"data": {"c_id": new_id, "c_name": None}})
    check("null c_name (NOT NULL col) -> 400 or 500", s in (400, 422, 500), f"got {s} {b.get('detail','')}")

    # Wrong type for PK (string for numeric)
    s, b = req("POST", "/tables/category", {"data": {"c_id": "not_a_number", "c_name": "Test"}})
    check("String PK for numeric col -> 400/422/500", s in (400, 422, 500), f"got {s}")

    # Negative salary (if salary has a check constraint, should fail; otherwise accepted)
    new_emp_id = get_max_id("employee", "e_id") + 5000
    s, b = req("POST", "/tables/employee", {"data": {"e_id": new_emp_id, "e_name": "NegTest", "e_phone": "000", "role": "X", "salary": -999999}})
    check("Negative salary -> server handles (200 or 400/500)", s in (200, 201, 400, 422, 500), f"got {s}")
    if s in (200, 201):
        eid = b.get("data", {}).get("e_id")
        if eid:
            req("DELETE", f"/tables/employee?pk={eid}")

    # GET with invalid limit
    s, b = req("GET", "/tables/warehouses?limit=0")
    check("GET limit=0 -> 422 validation", s == 422, f"got {s}")

    s, b = req("GET", "/tables/warehouses?limit=-5")
    check("GET limit=-5 -> 422 validation", s == 422, f"got {s}")

    s, b = req("GET", "/tables/warehouses?limit=9999")
    check("GET limit=9999 > max -> 422 validation", s == 422, f"got {s}")

    # String PK where int expected for record lookup
    s, b = req("GET", "/tables/warehouses/record?pk=abc")
    check("GET /record pk='abc' (string for numeric) -> no crash", s in (200, 400, 404, 422, 500), f"got {s}")

    # DELETE without pk param
    s, b = req("DELETE", "/tables/warehouses")
    check("DELETE without pk -> 422", s == 422, f"got {s}")

    # PATCH not allowed
    s, b = req("PATCH", "/tables/warehouses", {"data": {}})
    check("PATCH /tables/warehouses -> 405", s == 405, f"got {s}")


# ──────────────────────────────────────────────
# MAIN
# ──────────────────────────────────────────────

if __name__ == "__main__":
    print("\n" + "#"*55)
    print("  ClothoHub Stage 5 - Full API Test Suite")
    print("#"*55)

    test_auth()
    if not TOKEN:
        print("\nSTOP: auth failed. Is backend running on port 8000?")
        sys.exit(1)

    test_table_list()
    test_schemas()
    test_read_all()
    test_crud_category()
    test_crud_warehouses()
    test_crud_material()
    test_crud_employee()
    test_readonly()
    test_special_endpoints()
    test_dashboard()
    test_fk_options()
    test_monkey()

    total = PASS + FAIL
    pct = int(100 * PASS / total) if total else 0
    print(f"\n{'='*55}")
    print(f"  RESULTS:  {PASS}/{total} passed  ({pct}%)")
    print(f"{'='*55}\n")
    sys.exit(0 if FAIL == 0 else 1)
