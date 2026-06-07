"""
pages/variants.py – Product Variants CRUD
"""
import customtkinter as ctk
from ._base_crud import BaseCRUD
import db


class VariantsPage(BaseCRUD):
    TITLE   = "🎨  Product Variants"
    COLUMNS = ["Product", "Color", "Size", "Body Cat.", "Fit", "Qty", "Warehouse", "Last Date"]

    def __init__(self, master, **kw):
        self._selected_vid = None
        super().__init__(master, **kw)

    def load_rows(self):
        rows = db.fetch_all(
            """
            SELECT pv.v_id, p.p_name, pv.v_color, pv.v_size, pv.body_category,
                   pv.fit_type, pv.quantity_on_hand, w.w_location, pv.last_date,
                   pv.p_id, pv.w_id
            FROM product_variants pv
            JOIN products  p ON pv.p_id = p.p_id
            JOIN warehouses w ON pv.w_id = w.w_id
            ORDER BY p.p_name, pv.v_color
            """
        )
        self._raw = {i: dict(r) for i, r in enumerate(rows)}
        return [
            (r["p_name"], r["v_color"], r["v_size"], r["body_category"],
             r["fit_type"], r["quantity_on_hand"], r["w_location"],
             str(r["last_date"]))
            for r in rows
        ]

    def build_form(self, frame):
        prods = self._get_products()
        self._prod_var  = self._labeled_option(frame, "Product", prods or ["—"])
        self._e_color   = self._labeled_entry(frame, "Color")
        sizes = ["XS", "S", "M", "L", "XL", "XXL", "28", "30", "32", "34", "36", "38", "40", "42"]
        self._size_var  = self._labeled_option(frame, "Size", sizes)
        bodies = ["Men", "Women", "Kids", "Infants", "Unisex"]
        self._body_var  = self._labeled_option(frame, "Body Category", bodies)
        fits = ["Slim", "Regular", "Relaxed", "Oversized"]
        self._fit_var   = self._labeled_option(frame, "Fit Type", fits)
        self._e_qty     = self._labeled_entry(frame, "Quantity on Hand", placeholder_text="0")
        warehouses = self._get_warehouses()
        self._wh_var    = self._labeled_option(frame, "Warehouse", warehouses or ["—"])
        self._e_date    = self._labeled_entry(frame, "Last Date (YYYY-MM-DD)")

    def _get_products(self):
        rows = db.fetch_all("SELECT p_name FROM products ORDER BY p_name")
        return [r["p_name"] for r in rows]

    def _get_warehouses(self):
        rows = db.fetch_all("SELECT w_location FROM warehouses ORDER BY w_location")
        return [r["w_location"] for r in rows]

    def fill_form(self, values):
        self.clear_form()
        # values = (Product, Color, Size, BodyCat, Fit, Qty, Warehouse, LastDate)
        self._prod_var.set(values[0])
        self._e_color.insert(0, values[1])
        self._size_var.set(values[2])
        self._body_var.set(values[3])
        self._fit_var.set(values[4])
        self._e_qty.insert(0, str(values[5]))
        self._wh_var.set(values[6])
        self._e_date.insert(0, str(values[7]))
        # find v_id
        for idx, row in self._raw.items():
            if row["p_name"] == values[0] and row["v_color"] == values[1] and row["v_size"] == values[2]:
                self._selected_vid = row["v_id"]
                break

    def clear_form(self):
        self._e_color.delete(0, "end")
        self._e_qty.delete(0, "end")
        self._e_date.delete(0, "end")
        self._selected_vid = None

    def _resolve_pid(self):
        row = db.fetch_one("SELECT p_id FROM products WHERE p_name=%s", (self._prod_var.get(),))
        if not row:
            raise ValueError("Product not found")
        return row["p_id"]

    def _resolve_wid(self):
        row = db.fetch_one("SELECT w_id FROM warehouses WHERE w_location=%s", (self._wh_var.get(),))
        if not row:
            raise ValueError("Warehouse not found")
        return row["w_id"]

    def do_insert(self):
        db.execute(
            "INSERT INTO product_variants(v_color,v_size,body_category,fit_type,"
            "quantity_on_hand,last_date,p_id,w_id) VALUES(%s,%s,%s,%s,%s,%s,%s,%s)",
            (self._e_color.get(), self._size_var.get(), self._body_var.get(),
             self._fit_var.get(), int(self._e_qty.get()), self._e_date.get(),
             self._resolve_pid(), self._resolve_wid()),
        )

    def do_update(self):
        if not self._selected_vid:
            raise ValueError("No variant selected")
        db.execute(
            "UPDATE product_variants SET v_color=%s,v_size=%s,body_category=%s,"
            "fit_type=%s,quantity_on_hand=%s,last_date=%s,p_id=%s,w_id=%s WHERE v_id=%s",
            (self._e_color.get(), self._size_var.get(), self._body_var.get(),
             self._fit_var.get(), int(self._e_qty.get()), self._e_date.get(),
             self._resolve_pid(), self._resolve_wid(), self._selected_vid),
        )

    def do_delete(self):
        if not self._selected_vid:
            raise ValueError("No variant selected")
        db.execute("DELETE FROM product_variants WHERE v_id=%s", (self._selected_vid,))
