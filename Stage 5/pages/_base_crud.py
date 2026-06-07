"""
pages/_base_crud.py – Reusable CRUD frame used by every entity page
"""
import customtkinter as ctk
from tkinter import ttk, messagebox
import db

CARD_BG  = "#1E1E2E"
ACCENT   = "#6C63FF"
TEXT_DIM = "#94A3B8"
BTN_DEL  = "#EF4444"
BTN_EDIT = "#F59E0B"
BTN_ADD  = "#22C55E"


def _style_tree():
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


class BaseCRUD(ctk.CTkFrame):
    """
    Subclasses must implement:
        TITLE       : str
        COLUMNS     : list[str]          – display column headers
        load_rows() : list[tuple]        – data for the treeview
        build_form(frame) → None         – add form widgets; store CTkEntry refs
        get_form_values() → dict         – return {field: value, …}
        clear_form()
        fill_form(row_dict)              – populate form from a selected row
        do_insert()                      – call db.execute(INSERT …)
        do_update()
        do_delete()
    """

    TITLE   = "Entity"
    COLUMNS = []

    def __init__(self, master, **kwargs):
        super().__init__(master, fg_color="transparent", **kwargs)
        _style_tree()
        self._build_layout()

    # ── layout ───────────────────────────────────────────────────────────────
    def _build_layout(self):
        # Header
        hdr = ctk.CTkFrame(self, fg_color="transparent")
        hdr.pack(fill="x", padx=30, pady=(24, 4))
        ctk.CTkLabel(hdr, text=self.TITLE,
                     font=ctk.CTkFont(size=24, weight="bold"),
                     text_color="#F1F5F9").pack(side="left")

        # Search bar
        search_frame = ctk.CTkFrame(self, fg_color=CARD_BG, corner_radius=10)
        search_frame.pack(fill="x", padx=30, pady=(4, 8))
        ctk.CTkLabel(search_frame, text="🔍", font=ctk.CTkFont(size=14)).pack(side="left", padx=10)
        self._search_var = ctk.StringVar()
        self._search_var.trace_add("write", lambda *_: self._apply_filter())
        ctk.CTkEntry(search_frame, textvariable=self._search_var,
                     placeholder_text="Search…",
                     fg_color="transparent", border_width=0,
                     font=ctk.CTkFont(size=13)).pack(side="left", fill="x", expand=True, pady=6)

        # Body: table left, form right
        body = ctk.CTkFrame(self, fg_color="transparent")
        body.pack(fill="both", expand=True, padx=30, pady=(0, 10))
        body.grid_columnconfigure(0, weight=3)
        body.grid_columnconfigure(1, weight=1)
        body.grid_rowconfigure(0, weight=1)

        # ── Table ──
        tbl_frame = ctk.CTkFrame(body, fg_color=CARD_BG, corner_radius=12)
        tbl_frame.grid(row=0, column=0, padx=(0, 8), pady=4, sticky="nsew")

        self._tree = ttk.Treeview(tbl_frame, columns=self.COLUMNS,
                                  show="headings", selectmode="browse")
        for c in self.COLUMNS:
            self._tree.heading(c, text=c)
            self._tree.column(c, width=120, anchor="center")
        scroll = ttk.Scrollbar(tbl_frame, orient="vertical", command=self._tree.yview)
        self._tree.configure(yscrollcommand=scroll.set)
        scroll.pack(side="right", fill="y")
        self._tree.pack(fill="both", expand=True, padx=6, pady=6)
        self._tree.bind("<<TreeviewSelect>>", self._on_select)

        # ── Form ──
        form_outer = ctk.CTkFrame(body, fg_color=CARD_BG, corner_radius=12)
        form_outer.grid(row=0, column=1, pady=4, sticky="nsew")

        ctk.CTkLabel(form_outer, text="Form",
                     font=ctk.CTkFont(size=14, weight="bold"),
                     text_color="#A5B4FC").pack(pady=(14, 4))

        self._form_frame = ctk.CTkScrollableFrame(
            form_outer, fg_color="transparent", scrollbar_button_color=ACCENT)
        self._form_frame.pack(fill="both", expand=True, padx=10)

        self.build_form(self._form_frame)

        # ── Buttons ──
        btn_frame = ctk.CTkFrame(form_outer, fg_color="transparent")
        btn_frame.pack(fill="x", padx=10, pady=10)
        ctk.CTkButton(btn_frame, text="➕ Add", fg_color=BTN_ADD,
                      font=ctk.CTkFont(weight="bold"),
                      command=self._on_add).pack(fill="x", pady=3)
        ctk.CTkButton(btn_frame, text="✏️ Update", fg_color=BTN_EDIT,
                      font=ctk.CTkFont(weight="bold"),
                      command=self._on_update).pack(fill="x", pady=3)
        ctk.CTkButton(btn_frame, text="🗑 Delete", fg_color=BTN_DEL,
                      font=ctk.CTkFont(weight="bold"),
                      command=self._on_delete).pack(fill="x", pady=3)
        ctk.CTkButton(btn_frame, text="🔄 Refresh",
                      font=ctk.CTkFont(weight="bold"),
                      command=self.load_data).pack(fill="x", pady=3)
        ctk.CTkButton(btn_frame, text="✖ Clear",
                      fg_color="#374151",
                      font=ctk.CTkFont(weight="bold"),
                      command=self.clear_form).pack(fill="x", pady=3)

        self._all_rows = []
        self.load_data()

    # ── data helpers ─────────────────────────────────────────────────────────
    def load_data(self):
        self._all_rows = self.load_rows()
        self._populate_tree(self._all_rows)

    def _populate_tree(self, rows):
        for item in self._tree.get_children():
            self._tree.delete(item)
        for row in rows:
            self._tree.insert("", "end", values=row)

    def _apply_filter(self):
        q = self._search_var.get().lower()
        if not q:
            self._populate_tree(self._all_rows)
        else:
            filtered = [r for r in self._all_rows
                        if any(q in str(v).lower() for v in r)]
            self._populate_tree(filtered)

    # ── event handlers ───────────────────────────────────────────────────────
    def _on_select(self, _event=None):
        sel = self._tree.selection()
        if not sel:
            return
        values = self._tree.item(sel[0], "values")
        self.fill_form(values)

    def _on_add(self):
        try:
            self.do_insert()
            self.load_data()
            self.clear_form()
            messagebox.showinfo("Success", "Record added successfully.")
        except Exception as e:
            db.rollback()
            messagebox.showerror("Error", str(e))

    def _on_update(self):
        if not self._tree.selection():
            messagebox.showwarning("Select Row", "Please select a row to update.")
            return
        try:
            self.do_update()
            self.load_data()
            messagebox.showinfo("Success", "Record updated successfully.")
        except Exception as e:
            db.rollback()
            messagebox.showerror("Error", str(e))

    def _on_delete(self):
        if not self._tree.selection():
            messagebox.showwarning("Select Row", "Please select a row to delete.")
            return
        if not messagebox.askyesno("Confirm Delete", "Delete selected record?"):
            return
        try:
            self.do_delete()
            self.load_data()
            self.clear_form()
        except Exception as e:
            db.rollback()
            messagebox.showerror("Error", str(e))

    # ── stub methods (override in subclass) ──────────────────────────────────
    def load_rows(self):
        return []

    def build_form(self, frame):
        pass

    def fill_form(self, values):
        pass

    def clear_form(self):
        pass

    def do_insert(self):
        pass

    def do_update(self):
        pass

    def do_delete(self):
        pass

    # ── utility ──────────────────────────────────────────────────────────────
    def _labeled_entry(self, parent, label, **kw):
        """Create a label+entry pair inside parent; return the CTkEntry."""
        ctk.CTkLabel(parent, text=label, font=ctk.CTkFont(size=11),
                     text_color=TEXT_DIM, anchor="w").pack(fill="x", pady=(6, 0))
        entry = ctk.CTkEntry(parent, **kw)
        entry.pack(fill="x", pady=(0, 2))
        return entry

    def _labeled_option(self, parent, label, values, **kw):
        ctk.CTkLabel(parent, text=label, font=ctk.CTkFont(size=11),
                     text_color=TEXT_DIM, anchor="w").pack(fill="x", pady=(6, 0))
        var = ctk.StringVar(value=values[0])
        om = ctk.CTkOptionMenu(parent, values=values, variable=var, **kw)
        om.pack(fill="x", pady=(0, 2))
        return var

    def _get_selected_values(self):
        sel = self._tree.selection()
        if not sel:
            return None
        return self._tree.item(sel[0], "values")
