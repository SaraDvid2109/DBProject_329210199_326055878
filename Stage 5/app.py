"""
app.py – Inventory Pro  |  Stage 5 GUI Entry Point
Python + CustomTkinter  |  Dark mode  |  PostgreSQL via psycopg2
"""

import sys
import os
import customtkinter as ctk
from tkinter import messagebox
import db

# ── appearance ────────────────────────────────────────────────────────────────
ctk.set_appearance_mode("dark")
ctk.set_default_color_theme("blue")

# colour tokens
BG_MAIN   = "#0F0F1A"
BG_SIDE   = "#13132B"
ACCENT    = "#6C63FF"
ACCENT_H  = "#5A52D5"
TEXT_MAIN = "#F1F5F9"
TEXT_DIM  = "#94A3B8"
CARD_BG   = "#1E1E2E"
DIVIDER   = "#2D2D44"

# nav items:  (label, icon, page_class_name)
NAV_ITEMS = [
    ("Dashboard",     "🏠", "DashboardPage"),
    ("Products",      "📦", "ProductsPage"),
    ("Variants",      "🎨", "VariantsPage"),
    ("Warehouses",    "🏭", "WarehousesPage"),
    ("Suppliers",     "🤝", "SuppliersPage"),
    ("Orders",        "🛒", "OrdersPage"),
    ("Employees",     "👤", "EmployeesPage"),
    ("Materials",     "🧵", "MaterialsPage"),
    ("Advanced",      "⚡", "AdvancedPage"),
]


# ══════════════════════════════════════════════════════════════════════════════
# LOGIN WINDOW
# ══════════════════════════════════════════════════════════════════════════════
class LoginWindow(ctk.CTk):
    def __init__(self):
        super().__init__()
        self.title("Inventory Pro – Connect to Database")
        self.geometry("480x560")
        self.resizable(False, False)
        self.configure(fg_color=BG_MAIN)
        self._build()

    def _build(self):
        # ── Logo / brand ────────────────────────────────────────────────────
        ctk.CTkLabel(
            self, text="🗄️",
            font=ctk.CTkFont(size=56),
        ).pack(pady=(52, 0))
        ctk.CTkLabel(
            self, text="Inventory Pro",
            font=ctk.CTkFont(family="Segoe UI", size=30, weight="bold"),
            text_color=TEXT_MAIN,
        ).pack(pady=(6, 2))
        ctk.CTkLabel(
            self, text="DB Management System  •  Stage 5",
            font=ctk.CTkFont(size=13), text_color=TEXT_DIM,
        ).pack(pady=(0, 28))

        # ── Card ─────────────────────────────────────────────────────────────
        card = ctk.CTkFrame(self, fg_color=CARD_BG, corner_radius=18,
                            border_width=1, border_color=DIVIDER)
        card.pack(fill="x", padx=44, pady=0)

        def field(label, default="", show=""):
            ctk.CTkLabel(card, text=label, font=ctk.CTkFont(size=12),
                         text_color=TEXT_DIM, anchor="w").pack(fill="x", padx=22, pady=(14, 0))
            e = ctk.CTkEntry(card, placeholder_text=default, show=show,
                             height=38, corner_radius=8,
                             font=ctk.CTkFont(size=13),
                             fg_color="#252540", border_color=ACCENT)
            e.pack(fill="x", padx=22, pady=(2, 0))
            if default:
                e.insert(0, default)
            return e

        import os as _os
        self._e_host = field("Host",     _os.getenv("DB_HOST", "localhost"))
        self._e_port = field("Port",     _os.getenv("DB_PORT", "5433"))
        self._e_db   = field("Database", _os.getenv("DB_NAME", "temp"))
        self._e_user = field("Username", _os.getenv("DB_USER", "postgres"))
        self._e_pass = field("Password", _os.getenv("DB_PASSWORD", "root"), show="•")

        # ── Connect button ───────────────────────────────────────────────────
        self._status_lbl = ctk.CTkLabel(card, text="", font=ctk.CTkFont(size=12))
        self._status_lbl.pack(pady=(10, 0))

        ctk.CTkButton(
            card, text="Connect  →", height=42, corner_radius=10,
            font=ctk.CTkFont(size=15, weight="bold"),
            fg_color=ACCENT, hover_color=ACCENT_H,
            command=self._connect,
        ).pack(fill="x", padx=22, pady=(6, 22))

        self.bind("<Return>", lambda _: self._connect())

    def _connect(self):
        self._status_lbl.configure(text="⏳ Connecting…", text_color=TEXT_DIM)
        self.update()
        try:
            db.close_connection()
            db.get_connection(
                host=self._e_host.get(),
                port=self._e_port.get(),
                dbname=self._e_db.get(),
                user=self._e_user.get(),
                password=self._e_pass.get(),
            )
            self._status_lbl.configure(text="✅ Connected!", text_color="#22C55E")
            self.after(400, self._open_main)
        except Exception as e:
            self._status_lbl.configure(text=f"❌ {e}", text_color="#EF4444")

    def _open_main(self):
        self.withdraw()
        main = MainWindow(self)
        main.protocol("WM_DELETE_WINDOW", lambda: (db.close_connection(), self.destroy()))
        main.mainloop()


# ══════════════════════════════════════════════════════════════════════════════
# MAIN WINDOW
# ══════════════════════════════════════════════════════════════════════════════
class MainWindow(ctk.CTkToplevel):
    def __init__(self, master):
        super().__init__(master)
        self.title("Inventory Pro – DB Management")
        self.geometry("1300x780")
        self.minsize(1100, 680)
        self.configure(fg_color=BG_MAIN)
        self._pages: dict[str, ctk.CTkFrame] = {}
        self._nav_buttons: dict[str, ctk.CTkButton] = {}
        self._build()
        self._show_page("DashboardPage")

    # ── layout ────────────────────────────────────────────────────────────────
    def _build(self):
        # Root layout
        self.grid_columnconfigure(1, weight=1)
        self.grid_rowconfigure(0, weight=1)

        # ── Sidebar ──────────────────────────────────────────────────────────
        sidebar = ctk.CTkFrame(self, fg_color=BG_SIDE, width=210, corner_radius=0)
        sidebar.grid(row=0, column=0, sticky="nsew")
        sidebar.grid_propagate(False)

        # Brand
        brand_frame = ctk.CTkFrame(sidebar, fg_color="transparent")
        brand_frame.pack(fill="x", padx=16, pady=(24, 20))
        ctk.CTkLabel(brand_frame, text="🗄️",
                     font=ctk.CTkFont(size=30)).pack(side="left", padx=(0, 8))
        ctk.CTkLabel(brand_frame, text="Inventory\nPro",
                     font=ctk.CTkFont(size=15, weight="bold"),
                     text_color=TEXT_MAIN, justify="left").pack(side="left")

        ctk.CTkFrame(sidebar, fg_color=DIVIDER, height=1).pack(fill="x", padx=16, pady=(0, 12))

        # Nav buttons
        for label, icon, page_cls in NAV_ITEMS:
            btn = ctk.CTkButton(
                sidebar,
                text=f"  {icon}  {label}",
                anchor="w",
                height=42,
                corner_radius=10,
                fg_color="transparent",
                hover_color=DIVIDER,
                text_color=TEXT_DIM,
                font=ctk.CTkFont(size=13),
                command=lambda pc=page_cls: self._show_page(pc),
            )
            btn.pack(fill="x", padx=12, pady=2)
            self._nav_buttons[page_cls] = btn

        # Spacer + footer
        ctk.CTkFrame(sidebar, fg_color="transparent").pack(fill="both", expand=True)
        ctk.CTkFrame(sidebar, fg_color=DIVIDER, height=1).pack(fill="x", padx=16, pady=8)
        ctk.CTkLabel(sidebar, text="329210199 | 326055878",
                     font=ctk.CTkFont(size=10), text_color=TEXT_DIM).pack(pady=(0, 16))

        # ── Content area ─────────────────────────────────────────────────────
        self._content = ctk.CTkFrame(self, fg_color=BG_MAIN, corner_radius=0)
        self._content.grid(row=0, column=1, sticky="nsew")
        self._content.grid_columnconfigure(0, weight=1)
        self._content.grid_rowconfigure(0, weight=1)

    # ── page switching ────────────────────────────────────────────────────────
    def _get_page(self, page_cls_name: str) -> ctk.CTkFrame:
        if page_cls_name not in self._pages:
            # Lazy-import to keep startup fast
            from pages import (DashboardPage, ProductsPage, VariantsPage,
                               WarehousesPage, SuppliersPage, OrdersPage,
                               EmployeesPage, MaterialsPage, AdvancedPage)
            cls_map = {
                "DashboardPage":  DashboardPage,
                "ProductsPage":   ProductsPage,
                "VariantsPage":   VariantsPage,
                "WarehousesPage": WarehousesPage,
                "SuppliersPage":  SuppliersPage,
                "OrdersPage":     OrdersPage,
                "EmployeesPage":  EmployeesPage,
                "MaterialsPage":  MaterialsPage,
                "AdvancedPage":   AdvancedPage,
            }
            cls = cls_map[page_cls_name]
            page = cls(self._content)
            page.grid(row=0, column=0, sticky="nsew")
            self._pages[page_cls_name] = page
        return self._pages[page_cls_name]

    def _show_page(self, page_cls_name: str):
        # Reset all nav buttons
        for key, btn in self._nav_buttons.items():
            if key == page_cls_name:
                btn.configure(fg_color=ACCENT, text_color=TEXT_MAIN,
                              hover_color=ACCENT_H)
            else:
                btn.configure(fg_color="transparent", text_color=TEXT_DIM,
                              hover_color=DIVIDER)

        page = self._get_page(page_cls_name)

        # Raise the selected page
        for p in self._pages.values():
            p.grid_remove()
        page.grid()

        # Refresh data each time we visit (except dashboard does it on init)
        if hasattr(page, "load_data"):
            try:
                page.load_data()
            except Exception:
                pass


# ══════════════════════════════════════════════════════════════════════════════
# ENTRY POINT
# ══════════════════════════════════════════════════════════════════════════════
if __name__ == "__main__":
    # Make sure the pages package is importable from this directory
    sys.path.insert(0, os.path.dirname(__file__))
    app = LoginWindow()
    app.mainloop()
