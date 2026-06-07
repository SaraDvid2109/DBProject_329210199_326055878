"""
pages/orders.py – Stock Orders CRUD + Order Items sub-table
"""
import customtkinter as ctk
from tkinter import ttk, messagebox
from ._base_crud import BaseCRUD, _style_tree
import db

CARD_BG = "#1E1E2E"
ACCENT  = "#6C63FF"
TEXT_DIM = "#94A3B8"


class OrdersPage(BaseCRUD):
    TITLE   = "🛒  Stock Orders"
    COLUMNS = ["Order ID", "Supplier", "Date", "Status", "Total Amount", "Expected Delivery"]

    def __init__(self, master, **kw):
        self._selected_oid = None
        super().__init__(master, **kw)
        self._build_items_panel()

    def load_rows(self):
        rows = db.fetch_all(
            """
            SELECT so.order_id, s.s_name, so.order_date, so.order_status,
                   so.total_amount, so.expected_delivery
            FROM stock_orders so JOIN suppliers s ON so.s_id = s.s_id
            ORDER BY so.order_date DESC
            """
        )
        self._raw = {i: dict(r) for i, r in enumerate(rows)}
        return [
            (r["order_id"], r["s_name"], str(r["order_date"]),
             r["order_status"], f"${float(r['total_amount']):.2f}",
             str(r["expected_delivery"]))
            for r in rows
        ]

    def build_form(self, frame):
        suppliers = self._get_suppliers()
        self._sup_var   = self._labeled_option(frame, "Supplier", suppliers or ["—"])
        self._e_date    = self._labeled_entry(frame, "Order Date (YYYY-MM-DD)")
        statuses = ["Pending", "Shipped", "Delivered", "Cancelled"]
        self._status_var = self._labeled_option(frame, "Status", statuses)
        self._e_delivery = self._labeled_entry(frame, "Expected Delivery (YYYY-MM-DD)")
        self._e_amount  = self._labeled_entry(frame, "Total Amount", placeholder_text="0.00")
        self._e_items   = self._labeled_entry(frame, "Total Items Count", placeholder_text="0")

    def _get_suppliers(self):
        rows = db.fetch_all("SELECT s_name FROM suppliers ORDER BY s_name")
        return [r["s_name"] for r in rows]

    def fill_form(self, values):
        self.clear_form()
        # values = (order_id, supplier, date, status, amount, delivery)
        self._sup_var.set(values[1])
        self._e_date.insert(0, str(values[2]))
        self._status_var.set(values[3])
        self._e_amount.insert(0, str(values[4]).replace("$", ""))
        self._e_delivery.insert(0, str(values[5]))
        self._selected_oid = values[0]
        # Load order items in sub-table
        self._load_items(values[0])

    def clear_form(self):
        for e in [self._e_date, self._e_delivery, self._e_amount, self._e_items]:
            e.delete(0, "end")
        self._selected_oid = None

    def _resolve_sid(self):
        row = db.fetch_one("SELECT s_id FROM suppliers WHERE s_name=%s", (self._sup_var.get(),))
        if not row:
            raise ValueError("Supplier not found")
        return row["s_id"]

    def do_insert(self):
        s_id = self._resolve_sid()
        items_count = int(self._e_items.get() or 0)
        db.execute(
            "INSERT INTO stock_orders(order_date,order_status,expected_delivery,"
            "total_amount,total_items_count,s_id) VALUES(%s,%s,%s,%s,%s,%s)",
            (self._e_date.get(), self._status_var.get(), self._e_delivery.get(),
             float(self._e_amount.get() or 0), items_count, s_id),
        )

    def do_update(self):
        if not self._selected_oid:
            raise ValueError("No order selected")
        s_id = self._resolve_sid()
        db.execute(
            "UPDATE stock_orders SET order_date=%s,order_status=%s,"
            "expected_delivery=%s,total_amount=%s,s_id=%s WHERE order_id=%s",
            (self._e_date.get(), self._status_var.get(), self._e_delivery.get(),
             float(self._e_amount.get() or 0), s_id, self._selected_oid),
        )

    def do_delete(self):
        if not self._selected_oid:
            raise ValueError("No order selected")
        db.execute("DELETE FROM order_items WHERE order_id=%s", (self._selected_oid,))
        db.execute("DELETE FROM stock_orders WHERE order_id=%s", (self._selected_oid,))

    # ── Order Items sub-panel ────────────────────────────────────────────────
    def _build_items_panel(self):
        ctk.CTkLabel(
            self, text="📋  Order Items (selected order)",
            font=ctk.CTkFont(size=14, weight="bold"), text_color="#A5B4FC",
        ).pack(anchor="w", padx=30, pady=(8, 4))

        items_frame = ctk.CTkFrame(self, fg_color=CARD_BG, corner_radius=12)
        items_frame.pack(fill="x", padx=30, pady=(0, 16))

        cols = ("Item ID", "Variant (product/color/size)", "Qty", "Unit Cost", "Discount%", "Line Total")
        self._items_tree = ttk.Treeview(items_frame, columns=cols, show="headings", height=5)
        for c in cols:
            self._items_tree.heading(c, text=c)
            self._items_tree.column(c, width=130, anchor="center")
        self._items_tree.pack(fill="x", padx=8, pady=8)

    def _load_items(self, order_id):
        for row in self._items_tree.get_children():
            self._items_tree.delete(row)
        try:
            rows = db.fetch_all(
                """
                SELECT oi.item_id,
                       COALESCE(p.p_name||' '||pv.v_color||' '||pv.v_size, '—') AS variant_desc,
                       oi.quantity, oi.unit_cost, oi.discount_percent, oi.line_total
                FROM order_items oi
                LEFT JOIN product_variants pv ON oi.v_id = pv.v_id
                LEFT JOIN products p ON pv.p_id = p.p_id
                WHERE oi.order_id = %s
                """,
                (order_id,),
            )
            for r in rows:
                self._items_tree.insert("", "end", values=(
                    r["item_id"], r["variant_desc"],
                    r["quantity"], f"${float(r['unit_cost']):.2f}",
                    r["discount_percent"], f"${float(r['line_total']):.2f}",
                ))
        except Exception as e:
            self._items_tree.insert("", "end", values=(str(e), "", "", "", "", ""))
