import { NavLink, Outlet } from "react-router-dom";
import { useAuth } from "../context/AuthContext";
import { GLASS_CARD } from "../constants/glass";

const navItems = [
  { to: "/", label: "Dashboard", end: true },
  { to: "/table/warehouses", label: "Warehouses" },
  { to: "/table/category", label: "Categories" },
  { to: "/table/products", label: "Products" },
  { to: "/table/product_variants", label: "Variants" },
  { to: "/table/material", label: "Materials" },
  { to: "/table/suppliers", label: "Suppliers" },
  { to: "/table/stock_orders", label: "Orders" },
  { to: "/table/order_items", label: "Order Items" },
  { to: "/table/employee", label: "Employees" },
  { to: "/table/works_on", label: "Production Hours" },
  { to: "/table/required", label: "Material Requirements" },
];

export default function Layout() {
  const { username, logout } = useAuth();

  return (
    <div className="glass-canvas flex h-screen w-screen overflow-hidden bg-slate-50/50">
      
      {/* הרקע המואר - עכשיו fixed כדי שלא ייעלם או יזוז */}
      <div className="pointer-events-none fixed inset-0 overflow-hidden" aria-hidden>
        <div className="absolute left-[-10%] top-[-10%] h-96 w-96 rounded-full bg-purple-500 opacity-70 mix-blend-multiply blur-[128px] filter" />
        <div className="absolute bottom-[-10%] right-[-10%] h-96 w-96 rounded-full bg-cyan-400 opacity-70 mix-blend-multiply blur-[128px] filter" />
        <div className="absolute right-[15%] top-[20%] h-80 w-80 rounded-full bg-pink-500 opacity-60 mix-blend-multiply blur-[128px] filter" />
        <div className="absolute bottom-[20%] left-[20%] h-72 w-72 rounded-full bg-blue-500 opacity-65 mix-blend-multiply blur-[128px] filter" />
        <div className="absolute left-[40%] top-[50%] h-64 w-64 rounded-full bg-violet-400 opacity-50 mix-blend-multiply blur-[100px] filter" />
      </div>

      {/* תפריט הצד - מקובע לגובה המסך */}
      <aside className={`relative z-20 flex h-full w-64 shrink-0 flex-col border-r border-white/20 ${GLASS_CARD}`}>
        <div className="border-b border-white/20 px-6 py-6">
          <div className="flex items-center gap-3">
            <div
              className={`flex h-11 w-11 items-center justify-center text-sm font-bold text-white ${GLASS_CARD} bg-gradient-to-br from-purple-500/40 to-cyan-400/40`}
            >
              C
            </div>
            <div>
              <h1 className="text-lg font-bold tracking-tight text-slate-900">ClothoHub</h1>
              <p className="text-xs font-medium text-slate-700/80">Database Management</p>
            </div>
          </div>
        </div>

        <nav className="flex-1 overflow-y-auto space-y-1.5 p-4 hidden-scrollbar">
          {navItems.map((item) => (
            <NavLink
              key={item.to}
              to={item.to}
              end={item.end}
              className={({ isActive }) =>
                `block rounded-full px-4 py-2.5 text-sm font-semibold transition ${
                  isActive
                    ? "border border-white/40 bg-white/20 text-slate-900 shadow-[0_4px_16px_rgba(0,0,0,0.08)] backdrop-blur-xl"
                    : "text-slate-800 hover:bg-white/15 hover:text-slate-900"
                }`
              }
            >
              {item.label}
            </NavLink>
          ))}
        </nav>

        <div className="border-t border-white/20 p-4">
          <div className={`px-4 py-3 ${GLASS_CARD} bg-white/5`}>
            <p className="truncate text-xs font-medium text-slate-600">Signed in</p>
            <p className="truncate text-sm font-bold text-slate-900">{username}</p>
          </div>
          <button onClick={logout} className="btn-secondary mt-3 w-full text-xs">
            Sign Out
          </button>
        </div>
      </aside>

      {/* אזור התוכן המרכזי - הוספנו לו גלילה פנימית עצמאית */}
      <main className="relative z-10 flex-1 h-full overflow-y-auto p-6">
        <div className={`min-h-full p-6 ${GLASS_CARD}`}>
          <Outlet />
        </div>
      </main>
    </div>
  );
}