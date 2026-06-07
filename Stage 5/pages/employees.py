"""
pages/employees.py – Employees CRUD + WORKS_ON assignments sub-table
"""
import customtkinter as ctk
from tkinter import ttk
from ._base_crud import BaseCRUD
import db

CARD_BG = "#1E1E2E"


class EmployeesPage(BaseCRUD):
    TITLE   = "👤  Employees"
    COLUMNS = ["Name", "Phone", "Role"]

    def __init__(self, master, **kw):
        self._selected_eid = None
        super().__init__(master, **kw)
        self._build_works_on_panel()

    def load_rows(self):
        rows = db.fetch_all("SELECT e_id, e_name, e_phone, role FROM employee ORDER BY e_name")
        self._raw = {i: dict(r) for i, r in enumerate(rows)}
        return [(r["e_name"], r["e_phone"], r["role"]) for r in rows]

    def build_form(self, frame):
        self._e_name  = self._labeled_entry(frame, "Employee Name")
        self._e_phone = self._labeled_entry(frame, "Phone")
        roles = ["Manager", "Supervisor", "Picker", "Packer", "Driver", "Analyst"]
        self._role_var = self._labeled_option(frame, "Role", roles)

    def fill_form(self, values):
        self.clear_form()
        self._e_name.insert(0, values[0])
        self._e_phone.insert(0, values[1])
        self._role_var.set(values[2])
        for idx, row in self._raw.items():
            if row["e_name"] == values[0]:
                self._selected_eid = row["e_id"]
                break
        self._load_works_on(self._selected_eid)

    def clear_form(self):
        self._e_name.delete(0, "end")
        self._e_phone.delete(0, "end")
        self._selected_eid = None

    def do_insert(self):
        db.execute(
            "INSERT INTO employee(e_name,e_phone,role) VALUES(%s,%s,%s)",
            (self._e_name.get(), self._e_phone.get(), self._role_var.get()),
        )

    def do_update(self):
        if not self._selected_eid:
            raise ValueError("No employee selected")
        db.execute(
            "UPDATE employee SET e_name=%s,e_phone=%s,role=%s WHERE e_id=%s",
            (self._e_name.get(), self._e_phone.get(),
             self._role_var.get(), self._selected_eid),
        )

    def do_delete(self):
        if not self._selected_eid:
            raise ValueError("No employee selected")
        db.execute("DELETE FROM works_on WHERE e_id=%s", (self._selected_eid,))
        db.execute("DELETE FROM employee WHERE e_id=%s", (self._selected_eid,))

    # ── WORKS_ON sub-panel ────────────────────────────────────────────────────
    def _build_works_on_panel(self):
        ctk.CTkLabel(
            self, text="⚙️  Works On (variant assignments)",
            font=ctk.CTkFont(size=14, weight="bold"), text_color="#A5B4FC",
        ).pack(anchor="w", padx=30, pady=(8, 4))

        panel = ctk.CTkFrame(self, fg_color=CARD_BG, corner_radius=12)
        panel.pack(fill="x", padx=30, pady=(0, 16))

        cols = ("Variant ID", "Product", "Color", "Size", "Hours")
        self._wo_tree = ttk.Treeview(panel, columns=cols, show="headings", height=5)
        for c in cols:
            self._wo_tree.heading(c, text=c)
            self._wo_tree.column(c, width=130, anchor="center")
        self._wo_tree.pack(fill="x", padx=8, pady=8)

    def _load_works_on(self, e_id):
        for row in self._wo_tree.get_children():
            self._wo_tree.delete(row)
        if not e_id:
            return
        try:
            rows = db.fetch_all(
                """
                SELECT w.v_id, p.p_name, pv.v_color, pv.v_size, w.hours
                FROM works_on w
                JOIN product_variants pv ON w.v_id = pv.v_id
                JOIN products p ON pv.p_id = p.p_id
                WHERE w.e_id = %s
                ORDER BY p.p_name
                """,
                (e_id,),
            )
            for r in rows:
                self._wo_tree.insert("", "end", values=(
                    r["v_id"], r["p_name"], r["v_color"], r["v_size"], r["hours"]))
        except Exception as e:
            self._wo_tree.insert("", "end", values=(str(e), "", "", "", ""))
