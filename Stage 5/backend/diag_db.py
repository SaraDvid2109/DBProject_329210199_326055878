import psycopg2
import psycopg2.extras

conn = psycopg2.connect(dbname="stage 4", user="postgres", password="root", host="localhost", port=5433)
cur = conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor)

print("--- Column info for category ---")
cur.execute("""
    SELECT column_name, data_type, column_default, is_nullable
    FROM information_schema.columns
    WHERE table_name='category'
    ORDER BY ordinal_position
""")
for r in cur.fetchall():
    print(" ", dict(r))

print("\n--- INSERT into category ---")
try:
    cur.execute("INSERT INTO category (c_name) VALUES (%(c_name)s) RETURNING *", {"c_name": "TestCat_DIAG"})
    row = cur.fetchone()
    print("SUCCESS:", dict(row))
    conn.rollback()
except Exception as e:
    print("ERROR:", type(e).__name__, str(e))
    conn.rollback()

print("\n--- Column info for warehouses ---")
cur.execute("""
    SELECT column_name, data_type, column_default, is_nullable
    FROM information_schema.columns
    WHERE table_name='warehouses'
    ORDER BY ordinal_position
""")
for r in cur.fetchall():
    print(" ", dict(r))

print("\n--- INSERT into warehouses ---")
try:
    cur.execute(
        "INSERT INTO warehouses (w_location, manager_name, w_phone) VALUES (%(w_location)s, %(manager_name)s, %(w_phone)s) RETURNING *",
        {"w_location": "TestCity", "manager_name": "TestMgr", "w_phone": "050"}
    )
    row = cur.fetchone()
    print("SUCCESS:", dict(row))
    conn.rollback()
except Exception as e:
    print("ERROR:", type(e).__name__, str(e))
    conn.rollback()

print("\n--- INSERT into employee ---")
try:
    cur.execute(
        "INSERT INTO employee (e_name, role, salary) VALUES (%(e_name)s, %(role)s, %(salary)s) RETURNING *",
        {"e_name": "Test Worker", "role": "Tester", "salary": 5000}
    )
    row = cur.fetchone()
    print("SUCCESS:", dict(row))
    conn.rollback()
except Exception as e:
    print("ERROR:", type(e).__name__, str(e))
    conn.rollback()

conn.close()
print("\nDone.")
