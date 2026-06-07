"""
pages/warehouses.py – Warehouses CRUD
"""
from ._base_crud import BaseCRUD
import db


class WarehousesPage(BaseCRUD):
    TITLE   = "🏭  Warehouses"
    COLUMNS = ["Location", "Manager", "Capacity", "Phone"]

    def __init__(self, master, **kw):
        self._selected_wid = None
        super().__init__(master, **kw)

    def load_rows(self):
        rows = db.fetch_all(
            "SELECT w_id, w_location, manager_name, capacity, w_phone "
            "FROM warehouses ORDER BY w_location"
        )
        self._raw = {i: dict(r) for i, r in enumerate(rows)}
        return [(r["w_location"], r["manager_name"], r["capacity"], r["w_phone"]) for r in rows]

    def build_form(self, frame):
        self._e_location = self._labeled_entry(frame, "Location")
        self._e_manager  = self._labeled_entry(frame, "Manager Name")
        self._e_capacity = self._labeled_entry(frame, "Capacity", placeholder_text="e.g. 1000")
        self._e_phone    = self._labeled_entry(frame, "Phone")

    def fill_form(self, values):
        self.clear_form()
        self._e_location.insert(0, values[0])
        self._e_manager.insert(0, values[1])
        self._e_capacity.insert(0, str(values[2]))
        self._e_phone.insert(0, values[3])
        for idx, row in self._raw.items():
            if row["w_location"] == values[0]:
                self._selected_wid = row["w_id"]
                break

    def clear_form(self):
        for e in [self._e_location, self._e_manager, self._e_capacity, self._e_phone]:
            e.delete(0, "end")
        self._selected_wid = None

    def do_insert(self):
        db.execute(
            "INSERT INTO warehouses(capacity,w_location,w_phone,manager_name) VALUES(%s,%s,%s,%s)",
            (int(self._e_capacity.get()), self._e_location.get(),
             self._e_phone.get(), self._e_manager.get()),
        )

    def do_update(self):
        if not self._selected_wid:
            raise ValueError("No warehouse selected")
        db.execute(
            "UPDATE warehouses SET w_location=%s,manager_name=%s,capacity=%s,w_phone=%s WHERE w_id=%s",
            (self._e_location.get(), self._e_manager.get(),
             int(self._e_capacity.get()), self._e_phone.get(), self._selected_wid),
        )

    def do_delete(self):
        if not self._selected_wid:
            raise ValueError("No warehouse selected")
        db.execute("DELETE FROM warehouses WHERE w_id=%s", (self._selected_wid,))
