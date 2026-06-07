"""
pages/materials.py – Materials CRUD + REQUIRED assignments sub-table
"""
import customtkinter as ctk
from tkinter import ttk
from ._base_crud import BaseCRUD
import db

CARD_BG = "#1E1E2E"


class MaterialsPage(BaseCRUD):
    TITLE   = "🧵  Materials"
    COLUMNS = ["Material Name"]

    def __init__(self, master, **kw):
        self._selected_mid = None
        super().__init__(master, **kw)
        self._build_required_panel()

    def load_rows(self):
        rows = db.fetch_all("SELECT m_id, m_name FROM material ORDER BY m_name")
        self._raw = {i: dict(r) for i, r in enumerate(rows)}
        return [(r["m_name"],) for r in rows]

    def build_form(self, frame):
        self._e_name = self._labeled_entry(frame, "Material Name")

    def fill_form(self, values):
        self.clear_form()
        self._e_name.insert(0, values[0])
        for idx, row in self._raw.items():
            if row["m_name"] == values[0]:
                self._selected_mid = row["m_id"]
                break
        self._load_required(self._selected_mid)

    def clear_form(self):
        self._e_name.delete(0, "end")
        self._selected_mid = None

    def do_insert(self):
        db.execute("INSERT INTO material(m_name) VALUES(%s)", (self._e_name.get(),))

    def do_update(self):
        if not self._selected_mid:
            raise ValueError("No material selected")
        db.execute("UPDATE material SET m_name=%s WHERE m_id=%s",
                   (self._e_name.get(), self._selected_mid))

    def do_delete(self):
        if not self._selected_mid:
            raise ValueError("No material selected")
        db.execute("DELETE FROM required WHERE m_id=%s", (self._selected_mid,))
        db.execute("DELETE FROM material WHERE m_id=%s", (self._selected_mid,))

    # ── REQUIRED sub-panel ────────────────────────────────────────────────────
    def _build_required_panel(self):
        ctk.CTkLabel(
            self, text="🔗  Required By (variant usage)",
            font=ctk.CTkFont(size=14, weight="bold"), text_color="#A5B4FC",
        ).pack(anchor="w", padx=30, pady=(8, 4))

        panel = ctk.CTkFrame(self, fg_color=CARD_BG, corner_radius=12)
        panel.pack(fill="x", padx=30, pady=(0, 16))

        cols = ("Variant ID", "Product", "Color", "Size", "Amount Required")
        self._req_tree = ttk.Treeview(panel, columns=cols, show="headings", height=5)
        for c in cols:
            self._req_tree.heading(c, text=c)
            self._req_tree.column(c, width=140, anchor="center")
        self._req_tree.pack(fill="x", padx=8, pady=8)

    def _load_required(self, m_id):
        for row in self._req_tree.get_children():
            self._req_tree.delete(row)
        if not m_id:
            return
        try:
            rows = db.fetch_all(
                """
                SELECT r.v_id, p.p_name, pv.v_color, pv.v_size, r.amount
                FROM required r
                JOIN product_variants pv ON r.v_id = pv.v_id
                JOIN products p ON pv.p_id = p.p_id
                WHERE r.m_id = %s
                ORDER BY p.p_name
                """,
                (m_id,),
            )
            for r in rows:
                self._req_tree.insert("", "end", values=(
                    r["v_id"], r["p_name"], r["v_color"], r["v_size"], r["amount"]))
        except Exception as e:
            self._req_tree.insert("", "end", values=(str(e), "", "", "", ""))
