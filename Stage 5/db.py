"""
db.py – Singleton PostgreSQL connection manager for Inventory Pro GUI
"""

import os
import psycopg2
import psycopg2.extras
from dotenv import load_dotenv

# Load .env from project root (one level up from Stage 5/)
_env_path = os.path.join(os.path.dirname(__file__), "..", ".env")
load_dotenv(_env_path)

_connection = None


def get_connection(host=None, port=None, dbname=None, user=None, password=None):
    """Return (and cache) a psycopg2 connection.  Call with explicit args to
    override the .env defaults (e.g. from the login screen)."""
    global _connection
    if _connection is None or _connection.closed:
        _connection = psycopg2.connect(
            host=host or os.getenv("DB_HOST", "localhost"),
            port=int(port or os.getenv("DB_PORT", 5433)),
            dbname=dbname or os.getenv("DB_NAME", "temp"),
            user=user or os.getenv("DB_USER", "postgres"),
            password=password or os.getenv("DB_PASSWORD", "root"),
        )
        _connection.autocommit = False
    return _connection


def close_connection():
    global _connection
    if _connection and not _connection.closed:
        _connection.close()
    _connection = None


# ── helpers ──────────────────────────────────────────────────────────────────

def fetch_all(sql: str, params=None):
    """Execute a SELECT and return a list of RealDictRow objects."""
    conn = get_connection()
    with conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
        cur.execute(sql, params)
        return cur.fetchall()


def fetch_one(sql: str, params=None):
    """Execute a SELECT and return a single RealDictRow or None."""
    conn = get_connection()
    with conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
        cur.execute(sql, params)
        return cur.fetchone()


def execute(sql: str, params=None, commit=True):
    """Execute a DML statement (INSERT / UPDATE / DELETE / CALL)."""
    conn = get_connection()
    with conn.cursor() as cur:
        cur.execute(sql, params)
        if commit:
            conn.commit()


def execute_returning(sql: str, params=None, commit=True):
    """Execute an INSERT … RETURNING … and return the first row."""
    conn = get_connection()
    with conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
        cur.execute(sql, params)
        row = cur.fetchone()
        if commit:
            conn.commit()
        return row


def call_function(sql: str, params=None):
    """Call a stored function that returns a REFCURSOR; fetch all rows."""
    conn = get_connection()
    with conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
        cur.execute("BEGIN")
        cur.execute(sql, params)
        cursor_name = cur.fetchone()[0]  # the refcursor name
        cur.execute(f'FETCH ALL FROM "{cursor_name}"')
        rows = cur.fetchall()
        conn.commit()
        return rows


def rollback():
    if _connection and not _connection.closed:
        _connection.rollback()
