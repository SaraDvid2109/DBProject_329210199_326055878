"""
pages/suppliers.py – Suppliers CRUD
"""
from ._base_crud import BaseCRUD
import db


class SuppliersPage(BaseCRUD):
    TITLE   = "🤝  Suppliers"
    COLUMNS = ["Name", "Email", "Phone", "Address", "Rating", "Type"]

    def __init__(self, master, **kw):
        self._selected_sid = None
        super().__init__(master, **kw)

    def load_rows(self):
        rows = db.fetch_all(
            "SELECT s_id, s_name, s_email, s_phone, s_address, rating, type "
            "FROM suppliers ORDER BY s_name"
        )
        self._raw = {i: dict(r) for i, r in enumerate(rows)}
        return [(r["s_name"], r["s_email"], r["s_phone"],
                 r["s_address"], r["rating"], r["type"]) for r in rows]

    def build_form(self, frame):
        self._e_name    = self._labeled_entry(frame, "Supplier Name")
        self._e_email   = self._labeled_entry(frame, "Email")
        self._e_phone   = self._labeled_entry(frame, "Phone")
        self._e_address = self._labeled_entry(frame, "Address")
        self._e_rating  = self._labeled_entry(frame, "Rating (1-5)", placeholder_text="e.g. 4.5")
        types = ["Manufacturer", "Distributor", "Wholesaler", "Retailer"]
        self._type_var  = self._labeled_option(frame, "Type", types)

    def fill_form(self, values):
        self.clear_form()
        self._e_name.insert(0, values[0])
        self._e_email.insert(0, values[1])
        self._e_phone.insert(0, values[2])
        self._e_address.insert(0, values[3])
        self._e_rating.insert(0, str(values[4]))
        self._type_var.set(values[5])
        for idx, row in self._raw.items():
            if row["s_name"] == values[0]:
                self._selected_sid = row["s_id"]
                break

    def clear_form(self):
        for e in [self._e_name, self._e_email, self._e_phone, self._e_address, self._e_rating]:
            e.delete(0, "end")
        self._selected_sid = None

    def do_insert(self):
        db.execute(
            "INSERT INTO suppliers(s_name,s_address,s_email,s_phone,rating,type) "
            "VALUES(%s,%s,%s,%s,%s,%s)",
            (self._e_name.get(), self._e_address.get(), self._e_email.get(),
             self._e_phone.get(), float(self._e_rating.get()), self._type_var.get()),
        )

    def do_update(self):
        if not self._selected_sid:
            raise ValueError("No supplier selected")
        db.execute(
            "UPDATE suppliers SET s_name=%s,s_address=%s,s_email=%s,s_phone=%s,"
            "rating=%s,type=%s WHERE s_id=%s",
            (self._e_name.get(), self._e_address.get(), self._e_email.get(),
             self._e_phone.get(), float(self._e_rating.get()),
             self._type_var.get(), self._selected_sid),
        )

    def do_delete(self):
        if not self._selected_sid:
            raise ValueError("No supplier selected")
        db.execute("DELETE FROM suppliers WHERE s_id=%s", (self._selected_sid,))
