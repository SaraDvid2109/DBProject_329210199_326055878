"""
pages/products.py – Products CRUD (no raw IDs, category by name)
"""
import customtkinter as ctk
from ._base_crud import BaseCRUD
import db


class ProductsPage(BaseCRUD):
    TITLE   = "📦  Product Catalog"
    COLUMNS = ["Name", "Brand", "Category", "Price", "Season", "Year"]

    def __init__(self, master, **kw):
        self._selected_pid = None
        super().__init__(master, **kw)

    # ── data ─────────────────────────────────────────────────────────────────
    def load_rows(self):
        rows = db.fetch_all(
            """
            SELECT p.p_id, p.p_name, p.p_brand, c.c_name, p.p_price, p.season, p.year
            FROM products p JOIN category c ON p.c_id = c.c_id
            ORDER BY p.p_name
            """
        )
        self._raw = {i: dict(r) for i, r in enumerate(rows)}
        return [
            (r["p_name"], r["p_brand"], r["c_name"],
             f"${float(r['p_price']):.2f}", r["season"], r["year"])
            for r in rows
        ]

    # ── form ─────────────────────────────────────────────────────────────────
    def build_form(self, frame):
        self._e_name   = self._labeled_entry(frame, "Product Name")
        self._e_brand  = self._labeled_entry(frame, "Brand")
        # Category dropdown
        cats = self._get_categories()
        self._cat_var  = self._labeled_option(frame, "Category", cats or ["—"])
        self._e_price  = self._labeled_entry(frame, "Price (₪)")
        seasons = ["Spring", "Summer", "Autumn", "Winter", "All Year"]
        self._season_var = self._labeled_option(frame, "Season", seasons)
        self._e_year   = self._labeled_entry(frame, "Year", placeholder_text="e.g. 2024")

    def _get_categories(self):
        rows = db.fetch_all("SELECT c_name FROM category ORDER BY c_name")
        return [r["c_name"] for r in rows]

    def fill_form(self, values):
        # values = (Name, Brand, Category, Price, Season, Year)
        self.clear_form()
        self._e_name.insert(0, values[0])
        self._e_brand.insert(0, values[1])
        self._cat_var.set(values[2])
        price_str = values[3].replace("$", "").replace(",", "")
        self._e_price.insert(0, price_str)
        self._season_var.set(values[4])
        self._e_year.insert(0, str(values[5]))
        # find matching p_id
        for idx, row in self._raw.items():
            if row["p_name"] == values[0] and row["p_brand"] == values[1]:
                self._selected_pid = row["p_id"]
                break

    def clear_form(self):
        for e in [self._e_name, self._e_brand, self._e_price, self._e_year]:
            e.delete(0, "end")
        self._selected_pid = None

    # ── CRUD ─────────────────────────────────────────────────────────────────
    def _resolve_cat_id(self):
        row = db.fetch_one("SELECT c_id FROM category WHERE c_name=%s",
                           (self._cat_var.get(),))
        if not row:
            raise ValueError("Category not found")
        return row["c_id"]

    def do_insert(self):
        c_id = self._resolve_cat_id()
        db.execute(
            "INSERT INTO products(p_name,p_brand,p_price,c_id,season,year) "
            "VALUES(%s,%s,%s,%s,%s,%s)",
            (self._e_name.get(), self._e_brand.get(),
             float(self._e_price.get()), c_id,
             self._season_var.get(), int(self._e_year.get())),
        )

    def do_update(self):
        if not self._selected_pid:
            raise ValueError("No product selected")
        c_id = self._resolve_cat_id()
        db.execute(
            "UPDATE products SET p_name=%s,p_brand=%s,p_price=%s,"
            "c_id=%s,season=%s,year=%s WHERE p_id=%s",
            (self._e_name.get(), self._e_brand.get(),
             float(self._e_price.get()), c_id,
             self._season_var.get(), int(self._e_year.get()),
             self._selected_pid),
        )

    def do_delete(self):
        if not self._selected_pid:
            raise ValueError("No product selected")
        db.execute("DELETE FROM products WHERE p_id=%s", (self._selected_pid,))
