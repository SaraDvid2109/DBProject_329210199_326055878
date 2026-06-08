import { useEffect, useState } from "react";
import { api, type ActiveSupplierRow, type LowStockRow, type WarehouseStockRow } from "../api/client";
import { GLASS_CARD } from "../constants/glass";

export default function Dashboard() {
  const [warehouseStock, setWarehouseStock] = useState<WarehouseStockRow[]>([]);
  const [activeSuppliers, setActiveSuppliers] = useState<ActiveSupplierRow[]>([]);
  const [lowStock, setLowStock] = useState<LowStockRow[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    async function load() {
      try {
        const [ws, sup, ls] = await Promise.all([
          api.getWarehouseStockValue(),
          api.getActiveSuppliers(),
          api.getLowStockAlerts(50),
        ]);
        setWarehouseStock(ws);
        setActiveSuppliers(sup);
        setLowStock(ls);
      } finally {
        setLoading(false);
      }
    }
    load();
  }, []);

  if (loading) {
    return <p className="font-medium text-slate-700">Loading dashboard...</p>;
  }

  return (
    <div className="space-y-6">
      <header>
        <h2 className="text-3xl font-bold tracking-tight text-slate-900">Dashboard</h2>
        <p className="mt-1 text-sm font-medium text-slate-700/80">
          Inventory overview, active suppliers, and low-stock alerts
        </p>
      </header>

      <section className={`overflow-hidden p-0 ${GLASS_CARD}`}>
        <div className="border-b border-white/20 px-5 py-4">
          <h3 className="text-lg font-bold text-slate-900">
            Stock Value by Warehouse
            <span className="ml-2 text-xs font-normal text-slate-500">(Stage 2 Query)</span>
          </h3>
        </div>
        <div className="overflow-x-auto">
          <table className="w-full text-sm">
            <thead>
              <tr>
                <th className="border-b border-white/20 bg-transparent px-4 py-3 text-left text-xs font-bold uppercase tracking-wider text-slate-800">
                  Location
                </th>
                <th className="border-b border-white/20 bg-transparent px-4 py-3 text-left text-xs font-bold uppercase tracking-wider text-slate-800">
                  Manager
                </th>
                <th className="border-b border-white/20 bg-transparent px-4 py-3 text-left text-xs font-bold uppercase tracking-wider text-slate-800">
                  Variants
                </th>
                <th className="border-b border-white/20 bg-transparent px-4 py-3 text-left text-xs font-bold uppercase tracking-wider text-slate-800">
                  Stock Value
                </th>
              </tr>
            </thead>
            <tbody>
              {warehouseStock.slice(0, 8).map((row) => (
                <tr
                  key={row.w_id}
                  className="border-b border-white/10 bg-transparent transition hover:bg-white/20"
                >
                  <td className="px-4 py-3 font-medium text-slate-900">{row.w_location}</td>
                  <td className="px-4 py-3 text-slate-800">{row.manager_name}</td>
                  <td className="px-4 py-3 text-slate-800">{row.variant_count}</td>
                  <td className="px-4 py-3 font-semibold text-slate-900">
                    ${Number(row.total_stock_value).toLocaleString("en-US")}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </section>

      <div className="grid gap-6 lg:grid-cols-2">
        <section className={`p-5 ${GLASS_CARD}`}>
          <h3 className="mb-4 text-lg font-bold text-slate-900">
            Active Suppliers This Quarter
            <span className="ml-2 text-xs font-normal text-slate-500">(Stage 2 Query)</span>
          </h3>
          <ul className="space-y-2 text-sm">
            {activeSuppliers.slice(0, 6).map((s) => (
              <li
                key={s.s_id}
                className="flex justify-between rounded-2xl border border-white/20 bg-white/10 px-4 py-2.5 backdrop-blur-sm transition hover:bg-white/20"
              >
                <span className="font-medium text-slate-900">{s.s_name}</span>
                <span className="text-slate-600">{s.orders_this_quarter} orders</span>
              </li>
            ))}
            {activeSuppliers.length === 0 && (
              <li className="text-slate-500">No active suppliers this quarter</li>
            )}
          </ul>
        </section>

        <section className={`overflow-hidden p-0 ${GLASS_CARD} bg-amber-500/5`}>
          <div className="border-b border-white/20 px-5 py-4">
            <h3 className="text-lg font-bold text-amber-900">
              Low Stock Alerts
              <span className="ml-2 text-xs font-normal text-amber-700/80">(fn_get_low_stock_report)</span>
            </h3>
          </div>
          <div className="max-h-64 overflow-y-auto">
            <table className="w-full text-sm">
              <thead>
                <tr>
                  <th className="border-b border-white/20 bg-transparent px-4 py-2 text-left text-xs font-bold uppercase text-amber-900">
                    Product
                  </th>
                  <th className="border-b border-white/20 bg-transparent px-4 py-2 text-left text-xs font-bold uppercase text-amber-900">
                    Color
                  </th>
                  <th className="border-b border-white/20 bg-transparent px-4 py-2 text-left text-xs font-bold uppercase text-amber-900">
                    Qty
                  </th>
                  <th className="border-b border-white/20 bg-transparent px-4 py-2 text-left text-xs font-bold uppercase text-amber-900">
                    Warehouse
                  </th>
                </tr>
              </thead>
              <tbody>
                {lowStock.slice(0, 10).map((row) => (
                  <tr
                    key={row.v_id}
                    className="border-b border-white/10 bg-transparent transition hover:bg-white/20"
                  >
                    <td className="px-4 py-2 font-medium text-slate-900">{row.p_name}</td>
                    <td className="px-4 py-2 text-slate-800">{row.v_color}</td>
                    <td className="px-4 py-2 font-semibold text-red-600">{row.quantity_on_hand}</td>
                    <td className="px-4 py-2 text-slate-800">{row.w_location}</td>
                  </tr>
                ))}
              </tbody>
            </table>
            {lowStock.length === 0 && (
              <p className="px-4 py-6 text-sm text-amber-800">No items below stock threshold</p>
            )}
          </div>
        </section>
      </div>
    </div>
  );
}
