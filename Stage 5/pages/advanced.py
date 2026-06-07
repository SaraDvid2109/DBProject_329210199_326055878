"""
pages/advanced.py – Advanced Operations: Stage 2 Queries + Stage 4 Functions/Procedures
"""
import customtkinter as ctk
from tkinter import ttk, messagebox
import db

CARD_BG  = "#1E1E2E"
ACCENT   = "#6C63FF"
TEXT_DIM = "#94A3B8"
SUCCESS  = "#22C55E"
WARNING  = "#F59E0B"
DANGER   = "#EF4444"


def _make_tree_style():
    style = ttk.Style()
    style.theme_use("default")
    style.configure("Treeview",
                    background="#1E1E2E", foreground="#E2E8F0",
                    rowheight=26, fieldbackground="#1E1E2E",
                    font=("Segoe UI", 10))
    style.configure("Treeview.Heading",
                    background="#2D2D44", foreground="#A5B4FC",
                    font=("Segoe UI", 10, "bold"))
    style.map("Treeview", background=[("selected", ACCENT)])


class AdvancedPage(ctk.CTkFrame):
    def __init__(self, master, **kw):
        super().__init__(master, fg_color="transparent", **kw)
        _make_tree_style()
        self._build()

    # ─────────────────────────────────────────────────────────────────────────
    def _build(self):
        # Title
        ctk.CTkLabel(
            self, text="⚡  Advanced Operations",
            font=ctk.CTkFont(size=24, weight="bold"), text_color="#F1F5F9",
        ).pack(anchor="w", padx=30, pady=(24, 2))
        ctk.CTkLabel(
            self, text="Stage 2 Queries  •  Stage 4 Functions & Procedures",
            font=ctk.CTkFont(size=13), text_color=TEXT_DIM,
        ).pack(anchor="w", padx=30, pady=(0, 12))

        # TabView
        self._tabs = ctk.CTkTabview(self, fg_color=CARD_BG, corner_radius=12,
                                    segmented_button_fg_color="#2D2D44",
                                    segmented_button_selected_color=ACCENT,
                                    segmented_button_selected_hover_color="#5A52D5")
        self._tabs.pack(fill="both", expand=True, padx=30, pady=(0, 20))

        self._tabs.add("📊 Queries")
        self._tabs.add("🔧 Functions")
        self._tabs.add("⚙️ Procedures")

        self._build_queries_tab(self._tabs.tab("📊 Queries"))
        self._build_functions_tab(self._tabs.tab("🔧 Functions"))
        self._build_procedures_tab(self._tabs.tab("⚙️ Procedures"))

    # =========================================================================
    # TAB 1 – QUERIES
    # =========================================================================
    def _build_queries_tab(self, parent):
        # Selector row
        sel_frame = ctk.CTkFrame(parent, fg_color="transparent")
        sel_frame.pack(fill="x", padx=10, pady=(14, 6))

        self._query_var = ctk.StringVar(value="Q1 – Warehouse Stock Value")
        queries = [
            "Q1 – Warehouse Stock Value",
            "Q3 – Low Stock Products (avg qty < 60)",
            "Q6 – Inactive Suppliers (60+ days)",
            "Q7 – Top 5 Best-Selling Variants",
        ]
        ctk.CTkLabel(sel_frame, text="Select Query:", text_color=TEXT_DIM,
                     font=ctk.CTkFont(size=13)).pack(side="left", padx=(0, 8))
        ctk.CTkOptionMenu(sel_frame, values=queries, variable=self._query_var,
                          width=320, fg_color="#2D2D44",
                          button_color=ACCENT).pack(side="left")
        ctk.CTkButton(sel_frame, text="▶  Run Query", width=130,
                      fg_color=SUCCESS, font=ctk.CTkFont(weight="bold"),
                      command=self._run_query).pack(side="left", padx=12)

        # Results tree
        self._q_tree_frame = ctk.CTkFrame(parent, fg_color="#161625", corner_radius=10)
        self._q_tree_frame.pack(fill="both", expand=True, padx=10, pady=(0, 10))
        self._q_tree = None  # rebuilt on each run

        # Row count label
        self._q_count_lbl = ctk.CTkLabel(parent, text="", text_color=TEXT_DIM,
                                          font=ctk.CTkFont(size=11))
        self._q_count_lbl.pack(anchor="e", padx=14)

    def _run_query(self):
        queries = {
            "Q1 – Warehouse Stock Value": (
                """
                SELECT w.w_location AS "Warehouse", w.manager_name AS "Manager",
                       w.w_phone AS "Phone",
                       COUNT(DISTINCT pv.v_id) AS "Variants",
                       SUM(pv.quantity_on_hand * p.p_price) AS "Stock Value ($)"
                FROM warehouses w
                JOIN product_variants pv ON w.w_id = pv.w_id
                JOIN products p ON pv.p_id = p.p_id
                GROUP BY w.w_id, w.manager_name, w.w_location, w.w_phone
                ORDER BY SUM(pv.quantity_on_hand * p.p_price) DESC
                """,
            ),
            "Q3 – Low Stock Products (avg qty < 60)": (
                """
                SELECT p.p_name AS "Product", p.p_brand AS "Brand",
                       c.c_name AS "Category",
                       COUNT(pv.v_id) AS "Variants",
                       ROUND(AVG(pv.quantity_on_hand),2) AS "Avg Qty",
                       MIN(pv.quantity_on_hand) AS "Min Qty",
                       MAX(pv.last_date) AS "Last Updated"
                FROM products p
                JOIN product_variants pv ON p.p_id = pv.p_id
                JOIN category c ON p.c_id = c.c_id
                GROUP BY p.p_id, p.p_name, p.p_brand, c.c_name
                HAVING AVG(pv.quantity_on_hand) < 60
                ORDER BY AVG(pv.quantity_on_hand) ASC
                """,
            ),
            "Q6 – Inactive Suppliers (60+ days)": (
                """
                SELECT s.s_name AS "Supplier", s.s_email AS "Email",
                       s.s_phone AS "Phone",
                       COUNT(so.order_id) AS "Total Orders",
                       MAX(so.order_date) AS "Last Order Date"
                FROM suppliers s
                LEFT JOIN stock_orders so ON s.s_id = so.s_id
                GROUP BY s.s_id, s.s_name, s.s_email, s.s_phone, s.s_address
                HAVING MAX(so.order_date) < CURRENT_DATE - INTERVAL '60 days'
                    OR MAX(so.order_date) IS NULL
                ORDER BY MAX(so.order_date) ASC NULLS FIRST
                """,
            ),
            "Q7 – Top 5 Best-Selling Variants": (
                """
                SELECT p.p_name AS "Product", p.p_brand AS "Brand",
                       pv.v_color AS "Color", pv.v_size AS "Size",
                       pv.body_category AS "Body Cat.",
                       COUNT(oi.item_id) AS "Times Ordered",
                       SUM(oi.quantity) AS "Total Units",
                       SUM(oi.line_total) AS "Revenue ($)"
                FROM product_variants pv
                JOIN order_items oi ON pv.v_id = oi.v_id
                JOIN stock_orders so ON oi.order_id = so.order_id
                JOIN products p ON pv.p_id = p.p_id
                GROUP BY pv.v_id, p.p_name, p.p_brand, pv.v_color, pv.v_size, pv.body_category
                ORDER BY SUM(oi.quantity) DESC LIMIT 5
                """,
            ),
        }
        sql = queries.get(self._query_var.get())
        if not sql:
            return
        try:
            rows = db.fetch_all(sql[0])
            self._populate_dynamic_tree(self._q_tree_frame, "_q_tree", rows)
            self._q_count_lbl.configure(text=f"{len(rows)} row(s) returned")
        except Exception as e:
            db.rollback()
            messagebox.showerror("Query Error", str(e))

    # =========================================================================
    # TAB 2 – FUNCTIONS
    # =========================================================================
    def _build_functions_tab(self, parent):
        # ── fn_get_low_stock_report ──────────────────────────────────────────
        box1 = self._section_box(parent, "fn_get_low_stock_report",
                                 "Returns variants below a stock threshold, optionally filtered by warehouse.",
                                 "#7C3AED")
        p1 = ctk.CTkFrame(box1, fg_color="transparent")
        p1.pack(fill="x", padx=10, pady=(0, 8))
        ctk.CTkLabel(p1, text="Threshold:", text_color=TEXT_DIM).grid(row=0, column=0, padx=4, pady=4, sticky="w")
        self._fn1_thresh = ctk.CTkEntry(p1, width=80, placeholder_text="50")
        self._fn1_thresh.grid(row=0, column=1, padx=4)
        ctk.CTkLabel(p1, text="Warehouse ID (opt):", text_color=TEXT_DIM).grid(row=0, column=2, padx=(16, 4), sticky="w")
        self._fn1_wid = ctk.CTkEntry(p1, width=80, placeholder_text="NULL")
        self._fn1_wid.grid(row=0, column=3, padx=4)
        ctk.CTkButton(p1, text="▶  Run", fg_color="#7C3AED",
                      command=self._run_fn1).grid(row=0, column=4, padx=12)

        self._fn1_frame = ctk.CTkFrame(box1, fg_color="#161625", corner_radius=8)
        self._fn1_frame.pack(fill="both", expand=True, padx=10, pady=(0, 10))
        self._fn1_tree = None
        self._fn1_lbl = ctk.CTkLabel(box1, text="", text_color=TEXT_DIM, font=ctk.CTkFont(size=11))
        self._fn1_lbl.pack(anchor="e", padx=14, pady=(0, 6))

        # ── fn_restock_low_inventory ─────────────────────────────────────────
        box2 = self._section_box(parent, "fn_restock_low_inventory",
                                 "Restocks variants below threshold by adding quantity. Returns count updated.",
                                 "#0891B2")
        p2 = ctk.CTkFrame(box2, fg_color="transparent")
        p2.pack(fill="x", padx=10, pady=(0, 8))
        params = [("Threshold:", "fn2_thresh", "50"), ("Add Qty:", "fn2_qty", "100"),
                  ("Max Updates:", "fn2_max", "200"), ("Brand (opt):", "fn2_brand", "")]
        for col, (lbl, attr, ph) in enumerate(params):
            ctk.CTkLabel(p2, text=lbl, text_color=TEXT_DIM).grid(row=0, column=col*2, padx=4, sticky="w")
            e = ctk.CTkEntry(p2, width=80, placeholder_text=ph)
            e.grid(row=0, column=col*2+1, padx=4)
            setattr(self, f"_{attr}", e)
        ctk.CTkButton(p2, text="▶  Run", fg_color="#0891B2",
                      command=self._run_fn2).grid(row=0, column=9, padx=12)
        self._fn2_result = ctk.CTkLabel(box2, text="", font=ctk.CTkFont(size=14, weight="bold"),
                                         text_color=SUCCESS)
        self._fn2_result.pack(pady=(0, 10))

    def _run_fn1(self):
        thresh = self._fn1_thresh.get() or "50"
        wid_val = self._fn1_wid.get().strip()
        wid = wid_val if wid_val and wid_val.upper() != "NULL" else None
        try:
            if wid:
                rows = db.call_function("SELECT fn_get_low_stock_report(%s, %s)", (float(thresh), int(wid)))
            else:
                rows = db.call_function("SELECT fn_get_low_stock_report(%s, NULL)", (float(thresh),))
            self._populate_dynamic_tree(self._fn1_frame, "_fn1_tree", rows)
            self._fn1_lbl.configure(text=f"{len(rows)} low-stock variant(s) found")
        except Exception as e:
            db.rollback()
            messagebox.showerror("Function Error", str(e))

    def _run_fn2(self):
        thresh = self._fn2_thresh.get() or "50"
        qty    = self._fn2_qty.get() or "100"
        maxu   = self._fn2_max.get() or "200"
        brand  = self._fn2_brand.get().strip() or None
        if not messagebox.askyesno("Confirm", f"Restock variants below {thresh} by adding {qty} units?\n"
                                               f"(Brand filter: {brand or 'ALL'}, max {maxu} updates)"):
            return
        try:
            row = db.fetch_one(
                "SELECT fn_restock_low_inventory(%s,%s,%s,%s) AS updated",
                (float(thresh), float(qty), int(maxu), brand),
            )
            count = row["updated"] if row else 0
            self._fn2_result.configure(text=f"✅  {count} variant(s) restocked successfully")
        except Exception as e:
            db.rollback()
            messagebox.showerror("Function Error", str(e))

    # =========================================================================
    # TAB 3 – PROCEDURES
    # =========================================================================
    def _build_procedures_tab(self, parent):
        # ── proc_sync_delivered_orders ────────────────────────────────────────
        box1 = self._section_box(parent, "proc_sync_delivered_orders",
                                 "Marks overdue 'Shipped' orders as 'Delivered' and bumps warehouse stock.",
                                 "#059669")
        p1 = ctk.CTkFrame(box1, fg_color="transparent")
        p1.pack(fill="x", padx=10, pady=(0, 8))
        ctk.CTkLabel(p1, text="No parameters required.",
                     text_color=TEXT_DIM, font=ctk.CTkFont(size=12)).pack(side="left", padx=8)
        ctk.CTkButton(p1, text="▶  Run Procedure", fg_color="#059669",
                      command=self._run_proc1).pack(side="left", padx=12)
        self._proc1_result = ctk.CTkLabel(box1, text="", font=ctk.CTkFont(size=13, weight="bold"),
                                           text_color=SUCCESS)
        self._proc1_result.pack(pady=(0, 12))

        # ── proc_balance_nova_production_hours ────────────────────────────────
        box2 = self._section_box(parent, "proc_balance_nova_production_hours",
                                 "Normalizes WORKS_ON hours for Nova-brand variants using the work_time baseline.",
                                 "#D97706")
        p2 = ctk.CTkFrame(box2, fg_color="transparent")
        p2.pack(fill="x", padx=10, pady=(0, 8))
        ctk.CTkLabel(p2, text="Target hours/variant:", text_color=TEXT_DIM).pack(side="left", padx=8)
        self._proc2_hours = ctk.CTkEntry(p2, width=90, placeholder_text="8.0")
        self._proc2_hours.pack(side="left", padx=4)
        ctk.CTkButton(p2, text="▶  Run Procedure", fg_color="#D97706",
                      command=self._run_proc2).pack(side="left", padx=12)
        self._proc2_result = ctk.CTkLabel(box2, text="", font=ctk.CTkFont(size=13, weight="bold"),
                                           text_color=WARNING)
        self._proc2_result.pack(pady=(0, 12))

    def _run_proc1(self):
        if not messagebox.askyesno("Confirm", "Sync all overdue Shipped → Delivered orders?\n"
                                               "This will also update warehouse stock levels."):
            return
        try:
            # Count pending before the call
            before = db.fetch_one(
                "SELECT COUNT(*) AS n FROM stock_orders "
                "WHERE order_status='Shipped' AND expected_delivery < CURRENT_DATE"
            )
            n_before = int(before["n"]) if before else 0

            if n_before == 0:
                self._proc1_result.configure(
                    text="✅  No overdue Shipped orders found – already in sync.")
                return

            # Execute the procedure
            conn = db.get_connection()
            with conn.cursor() as cur:
                cur.execute("CALL proc_sync_delivered_orders(0, 0)")
            conn.commit()

            self._proc1_result.configure(
                text=f"✅  Procedure executed – {n_before} overdue order(s) marked Delivered & stock updated.")
        except Exception as e:
            db.rollback()
            messagebox.showerror("Procedure Error", str(e))

    def _run_proc2(self):
        hours = self._proc2_hours.get().strip() or "8.0"
        if not messagebox.askyesno("Confirm", f"Balance Nova production hours with target={hours}h/variant?"):
            return
        try:
            conn = db.get_connection()
            with conn.cursor() as cur:
                cur.execute(f"CALL proc_balance_nova_production_hours({float(hours)}, 0)")
            conn.commit()
            self._proc2_result.configure(
                text=f"✅  Procedure executed with target {hours}h. Nova WORKS_ON rows adjusted.")
        except Exception as e:
            db.rollback()
            messagebox.showerror("Procedure Error", str(e))

    # =========================================================================
    # Helpers
    # =========================================================================
    def _section_box(self, parent, name, desc, colour):
        box = ctk.CTkFrame(parent, fg_color="#1A1A2E", corner_radius=12,
                            border_width=1, border_color=colour)
        box.pack(fill="x", padx=10, pady=8)
        hdr = ctk.CTkFrame(box, fg_color=colour, corner_radius=8)
        hdr.pack(fill="x", padx=8, pady=(8, 4))
        ctk.CTkLabel(hdr, text=name, font=ctk.CTkFont(size=13, weight="bold"),
                     text_color="#FFFFFF").pack(anchor="w", padx=10, pady=4)
        ctk.CTkLabel(box, text=desc, font=ctk.CTkFont(size=11),
                     text_color=TEXT_DIM, wraplength=700, justify="left").pack(anchor="w", padx=12, pady=(2, 6))
        return box

    def _populate_dynamic_tree(self, parent_frame, attr_name, rows):
        """Destroy old tree, build a fresh one from the row dicts."""
        old = getattr(self, attr_name, None)
        if old:
            old.destroy()
        if not rows:
            lbl = ctk.CTkLabel(parent_frame, text="No results.", text_color=TEXT_DIM)
            lbl.pack(pady=10)
            setattr(self, attr_name, lbl)
            return
        cols = list(rows[0].keys())
        tree = ttk.Treeview(parent_frame, columns=cols, show="headings", height=min(len(rows), 8))
        for c in cols:
            tree.heading(c, text=c)
            tree.column(c, width=max(100, 14 * len(c)), anchor="center")
        sb = ttk.Scrollbar(parent_frame, orient="vertical", command=tree.yview)
        tree.configure(yscrollcommand=sb.set)
        sb.pack(side="right", fill="y", padx=(0, 4), pady=4)
        tree.pack(fill="both", expand=True, padx=4, pady=4)
        for r in rows:
            tree.insert("", "end", values=[
                (f"${float(v):,.2f}" if isinstance(v, float) and k.lower() in ("stock value ($)", "revenue ($)", "total_stock_value", "total_revenue", "total_value") else v)
                for k, v in r.items()
            ])
        setattr(self, attr_name, tree)
