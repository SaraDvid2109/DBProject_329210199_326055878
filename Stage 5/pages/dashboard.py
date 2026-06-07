"""
pages/dashboard.py – Executive Dashboard with KPI cards + Top-5 Best Sellers
"""
import customtkinter as ctk
from tkinter import ttk
import db


# ─── colour tokens ───────────────────────────────────────────────────────────
ACCENT   = "#6C63FF"
SUCCESS  = "#22C55E"
WARNING  = "#F59E0B"
DANGER   = "#EF4444"
CARD_BG  = "#1E1E2E"
TEXT_DIM = "#94A3B8"


class DashboardPage(ctk.CTkFrame):
    def __init__(self, master, **kwargs):
        super().__init__(master, fg_color="transparent", **kwargs)
        self._build()

    # ── layout ───────────────────────────────────────────────────────────────
    def _build(self):
        # Title
        title = ctk.CTkLabel(
            self, text="Executive Dashboard",
            font=ctk.CTkFont(size=26, weight="bold"),
            text_color="#F1F5F9",
        )
        title.pack(anchor="w", padx=30, pady=(24, 4))
        sub = ctk.CTkLabel(
            self, text="Real-time inventory intelligence",
            font=ctk.CTkFont(size=13), text_color=TEXT_DIM,
        )
        sub.pack(anchor="w", padx=30, pady=(0, 18))

        # KPI cards row
        kpi_frame = ctk.CTkFrame(self, fg_color="transparent")
        kpi_frame.pack(fill="x", padx=30, pady=(0, 20))
        kpi_frame.grid_columnconfigure((0, 1, 2, 3), weight=1)

        self._kpi_cards = {}
        kpi_defs = [
            ("total_products",  "📦", "Total Products",   ACCENT,  self._q_products),
            ("total_orders",    "🛒", "Stock Orders",     SUCCESS, self._q_orders),
            ("low_stock",       "⚠️", "Low Stock Alerts", WARNING, self._q_low_stock),
            ("active_suppliers","🤝", "Active Suppliers", "#38BDF8", self._q_suppliers),
        ]
        for col, (key, icon, label, colour, query_fn) in enumerate(kpi_defs):
            card = self._make_kpi(kpi_frame, icon, label, "…", colour)
            card.grid(row=0, column=col, padx=8, pady=4, sticky="nsew")
            self._kpi_cards[key] = (card, query_fn)

        # Divider label
        ctk.CTkLabel(
            self, text="🏆  Top 5 Best-Selling Variants",
            font=ctk.CTkFont(size=15, weight="bold"), text_color="#F1F5F9",
        ).pack(anchor="w", padx=30, pady=(4, 8))

        # Top-5 table
        table_frame = ctk.CTkFrame(self, fg_color=CARD_BG, corner_radius=12)
        table_frame.pack(fill="both", expand=True, padx=30, pady=(0, 24))

        cols = ("Product", "Brand", "Color", "Size", "Times Ordered", "Total Units", "Revenue")
        self._tree = ttk.Treeview(table_frame, columns=cols, show="headings", height=7)
        for c in cols:
            self._tree.heading(c, text=c)
            self._tree.column(c, width=110, anchor="center")
        self._tree.pack(fill="both", expand=True, padx=10, pady=10)

        self._style_tree()
        self.load_data()

    # ── helpers ──────────────────────────────────────────────────────────────
    def _make_kpi(self, parent, icon, label, value, colour):
        card = ctk.CTkFrame(parent, fg_color=CARD_BG, corner_radius=14)
        ctk.CTkLabel(card, text=icon, font=ctk.CTkFont(size=28)).pack(pady=(16, 2))
        val_lbl = ctk.CTkLabel(
            card, text=value,
            font=ctk.CTkFont(size=30, weight="bold"), text_color=colour,
        )
        val_lbl.pack()
        ctk.CTkLabel(card, text=label, font=ctk.CTkFont(size=12),
                     text_color=TEXT_DIM).pack(pady=(2, 16))
        card._value_label = val_lbl
        return card

    def _style_tree(self):
        style = ttk.Style()
        style.theme_use("default")
        style.configure("Treeview",
                        background="#1E1E2E", foreground="#E2E8F0",
                        rowheight=28, fieldbackground="#1E1E2E",
                        font=("Segoe UI", 10))
        style.configure("Treeview.Heading",
                        background="#2D2D44", foreground="#A5B4FC",
                        font=("Segoe UI", 10, "bold"))
        style.map("Treeview", background=[("selected", "#6C63FF")])

    # ── queries ──────────────────────────────────────────────────────────────
    def _q_products(self):
        row = db.fetch_one("SELECT COUNT(*) AS n FROM products")
        return str(row["n"]) if row else "?"

    def _q_orders(self):
        row = db.fetch_one("SELECT COUNT(*) AS n FROM stock_orders")
        return str(row["n"]) if row else "?"

    def _q_low_stock(self):
        row = db.fetch_one(
            "SELECT COUNT(DISTINCT p.p_id) AS n FROM products p "
            "JOIN product_variants pv ON p.p_id=pv.p_id "
            "GROUP BY p.p_id HAVING AVG(pv.quantity_on_hand)<60"
        )
        # COUNT of groups
        rows = db.fetch_all(
            "SELECT p.p_id FROM products p "
            "JOIN product_variants pv ON p.p_id=pv.p_id "
            "GROUP BY p.p_id HAVING AVG(pv.quantity_on_hand)<60"
        )
        return str(len(rows))

    def _q_suppliers(self):
        rows = db.fetch_all(
            "SELECT DISTINCT s.s_id FROM suppliers s "
            "JOIN stock_orders so ON s.s_id=so.s_id "
            "WHERE so.order_date>=DATE_TRUNC('quarter',CURRENT_DATE)"
        )
        return str(len(rows))

    def load_data(self):
        # KPI
        for key, (card, fn) in self._kpi_cards.items():
            try:
                card._value_label.configure(text=fn())
            except Exception as e:
                card._value_label.configure(text="Err")

        # Top-5 table
        for row in self._tree.get_children():
            self._tree.delete(row)
        try:
            rows = db.fetch_all(
                """
                SELECT p.p_name, p.p_brand, pv.v_color, pv.v_size,
                       COUNT(oi.item_id)   AS times_ordered,
                       SUM(oi.quantity)    AS total_units,
                       SUM(oi.line_total)  AS total_revenue
                FROM product_variants pv
                JOIN order_items  oi ON pv.v_id = oi.v_id
                JOIN stock_orders so ON oi.order_id = so.order_id
                JOIN products     p  ON pv.p_id = p.p_id
                GROUP BY p.p_name, p.p_brand, pv.v_color, pv.v_size
                ORDER BY total_units DESC LIMIT 5
                """
            )
            for r in rows:
                self._tree.insert("", "end", values=(
                    r["p_name"], r["p_brand"], r["v_color"], r["v_size"],
                    r["times_ordered"], r["total_units"],
                    f"${float(r['total_revenue'] or 0):,.2f}",
                ))
        except Exception as e:
            self._tree.insert("", "end", values=(str(e), "", "", "", "", "", ""))
