import { FormEvent, useCallback, useEffect, useState } from "react";
import { useParams } from "react-router-dom";
import { api, ApiError, type TableSchema } from "../api/client";
import { GLASS_CARD } from "../constants/glass";

type FormMode = "create" | "update" | null;

const TABLE_LABELS: Record<string, string> = {
  warehouses: "Warehouses",
  category: "Categories",
  products: "Products",
  product_variants: "Product Variants",
  suppliers: "Suppliers",
  stock_orders: "Stock Orders",
  order_items: "Order Items",
  material: "Materials",
  employee: "Employees",
  works_on: "Production Assignments",
  required: "Required Materials",
};

export default function TableCrud() {
  const { tableName = "" } = useParams();
  const [schema, setSchema] = useState<TableSchema | null>(null);
  const [rows, setRows] = useState<Record<string, unknown>[]>([]);
  const [total, setTotal] = useState(0);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [message, setMessage] = useState("");
  const [mode, setMode] = useState<FormMode>(null);
  const [formData, setFormData] = useState<Record<string, string>>({});
  const [fkOptions, setFkOptions] = useState<Record<string, { value: unknown; label: string }[]>>({});
  const [actionLoading, setActionLoading] = useState(false);
  const [formError, setFormError] = useState(""); // error shown inside the form

  const fkColumns = new Set(schema?.foreign_keys.map((f) => f.column) ?? []);
  const pk = schema?.primary_key;
  const isCompositePk = Array.isArray(pk);

  const loadData = useCallback(async () => {
    if (!tableName) return;
    setLoading(true);
    setError("");
    try {
      const [sch, data] = await Promise.all([
        api.getTableSchema(tableName),
        api.getTableRows(tableName, 100, 0),
      ]);
      setSchema(sch);
      setRows(data.rows);
      setTotal(data.total);

      const opts: Record<string, { value: unknown; label: string }[]> = {};
      await Promise.all(
        sch.foreign_keys.map(async (fk) => {
          opts[fk.column] = await api.getFkOptions(tableName, fk.column);
        }),
      );
      setFkOptions(opts);
    } catch (err) {
      setError(err instanceof ApiError ? String(err.message) : "Failed to load data");
    } finally {
      setLoading(false);
    }
  }, [tableName]);

  useEffect(() => {
    loadData();
    setMode(null);
    setFormData({});
    setMessage("");
  }, [loadData]);

  function getDisplayColumns(): string[] {
    if (!schema) return [];
    return schema.columns
      .map((c) => c.column_name)
      .filter((col) => !col.endsWith("__display"));
  }

  function cellValue(row: Record<string, unknown>, col: string): string {
    const displayKey = `${col}__display`;
    if (fkColumns.has(col) && row[displayKey]) {
      return String(row[displayKey]);
    }
    const val = row[col];
    if (val == null) return "—";
    if (typeof val === "object") return JSON.stringify(val);
    return String(val);
  }

  function emptyForm(): Record<string, string> {
    if (!schema) return {};
    const data: Record<string, string> = {};
    for (const col of schema.columns) {
      if (col.column_name === "line_total") continue;
      data[col.column_name] = "";
    }
    return data;
  }

  function startCreate() {
    setMode("create");
    setFormData(emptyForm());
    setMessage("");
    setError("");
    setFormError("");
  }

  function startUpdate(row: Record<string, unknown>) {
    if (!schema) return;
    const data = emptyForm();
    for (const col of schema.columns) {
      const name = col.column_name;
      if (name === "line_total") continue;
      const val = row[name];
      data[name] = val == null ? "" : String(val);
    }
    setMode("update");
    setFormData(data);
    setMessage("");
    setError("");
    setFormError("");
  }

  async function smartFill(pkValue: string) {
    if (!tableName || !pkValue.trim()) return;
    try {
      const res = await api.getRecordByPk(tableName, pkValue.trim());
      const filled = emptyForm();
      for (const [key, val] of Object.entries(res.data)) {
        if (key in filled) {
          filled[key] = val == null ? "" : String(val);
        }
      }
      setFormData(filled);
      setMessage("Record loaded — you can edit and save");
    } catch {
      setMessage("");
    }
  }

  async function handlePkBlur() {
    if (mode !== "update" || !schema) return;
    if (isCompositePk) {
      const values = (pk as string[]).map((c) => formData[c]).filter(Boolean);
      if (values.length === (pk as string[]).length) await smartFill(values.join(","));
    } else {
      const pkCol = pk as string;
      if (formData[pkCol]) await smartFill(formData[pkCol]);
    }
  }

  async function handleSubmit(e: FormEvent) {
    e.preventDefault();
    if (!tableName || !schema) return;
    setActionLoading(true);
    setError("");
    setMessage("");
    setFormError("");
    try {
      const payload: Record<string, unknown> = {};
      for (const [key, val] of Object.entries(formData)) {
        if (val === "" && mode === "create") continue;
        if (val === "") {
          payload[key] = null;
        } else if (!isNaN(Number(val)) && val.trim() !== "") {
          payload[key] = Number(val);
        } else {
          payload[key] = val;
        }
      }

      if (mode === "create") {
        await api.createRow(tableName, payload);
        setMessage("Record created successfully");
      } else {
        await api.updateRow(tableName, payload);
        setMessage("Record updated successfully");
      }
      setMode(null);
      await loadData();
    } catch (err) {
      const msg = err instanceof ApiError ? String(err.message) : "Failed to save";
      setFormError(msg);   // show error INSIDE the form
      setError(msg);       // also show at top for visibility
    } finally {
      setActionLoading(false);
    }
  }

  async function handleDelete(row: Record<string, unknown>) {
    if (!tableName || !schema || schema.read_only) return;
    const pkVal = isCompositePk
      ? (pk as string[]).map((c) => row[c]).join(",")
      : String(row[pk as string]);
    if (!confirm(`Delete record ${pkVal}?`)) return;

    setActionLoading(true);
    setError("");
    try {
      await api.deleteRow(tableName, pkVal);
      setMessage("Record deleted");
      await loadData();
    } catch (err) {
      setError(err instanceof ApiError ? String(err.message) : "Failed to delete");
    } finally {
      setActionLoading(false);
    }
  }

  async function balanceNovaHours() {
    setActionLoading(true);
    setError("");
    try {
      const res = await api.balanceNovaHours(8);
      setMessage(res.message);
      await loadData();
    } catch (err) {
      setError(err instanceof ApiError ? String(err.message) : "Failed to balance hours");
    } finally {
      setActionLoading(false);
    }
  }

  async function syncDeliveredOrders() {
    setActionLoading(true);
    setError("");
    setMessage("");
    try {
      const res = await api.syncDeliveredOrders();
      setMessage(res.message);
      await loadData();
    } catch (err) {
      setError(err instanceof ApiError ? String(err.message) : "Failed to sync orders");
      setMessage("");
    } finally {
      setActionLoading(false);
    }
  }

  const label = schema?.label ?? TABLE_LABELS[tableName] ?? tableName;
  const columns = getDisplayColumns();

  if (loading) {
    return <p className="font-medium text-slate-700">Loading {label}...</p>;
  }

  return (
    <div className="space-y-6">
      <header className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h2 className="text-3xl font-bold tracking-tight text-slate-900">{label}</h2>
          <p className="mt-1 text-sm font-medium text-slate-700/80">
            {total.toLocaleString("en-US")} records in database
          </p>
        </div>
        <div className="flex flex-wrap gap-2">
          {tableName === "product_variants" && (
            <button
              type="button"
              className="btn-secondary"
              onClick={balanceNovaHours}
              disabled={actionLoading}
            >
              Balance Nova Production Hours
            </button>
          )}
          {tableName === "stock_orders" && (
            <button
              type="button"
              className="btn-secondary"
              onClick={syncDeliveredOrders}
              disabled={actionLoading}
            >
              {actionLoading ? "Syncing..." : "Sync Delivered Orders"}
            </button>
          )}
          {!schema?.read_only && (
            <button type="button" className="btn-primary" onClick={startCreate} disabled={!!mode}>
              + New Record
            </button>
          )}
        </div>
      </header>

      {error && (
        <p className={`px-4 py-3 text-sm font-medium text-red-800 ${GLASS_CARD} bg-red-500/10`}>
          {error}
        </p>
      )}
      {message && (
        <p className={`px-4 py-3 text-sm font-medium text-emerald-900 ${GLASS_CARD} bg-emerald-500/10`}>
          {message}
        </p>
      )}

      {mode && schema && (
        <form onSubmit={handleSubmit} className={`space-y-5 p-6 ${GLASS_CARD}`}>
          <h3 className="text-lg font-bold text-slate-900">
            {mode === "create" ? "Create New Record" : "Update Record"}
          </h3>
          {mode === "update" && (
            <p className="text-xs font-medium text-slate-600">
              Enter the primary key and tab out — remaining fields auto-fill (Smart Update)
            </p>
          )}
          <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
            {schema.columns
              .filter((c) => c.column_name !== "line_total")
              .map((col) => {
                const name = col.column_name;
                const fkMeta = schema.foreign_keys.find((f) => f.column === name);
                const isPk = isCompositePk
                  ? (pk as string[]).includes(name)
                  : name === pk;

                return (
                  <div key={name}>
                    <label className="mb-1.5 block text-xs font-bold uppercase tracking-wide text-slate-700">
                      {fkMeta?.label ?? name}
                      {isPk && " (PK)"}
                      {col.is_nullable === "NO" && !col.column_default && !isPk && (
                        <span className="ml-1 text-red-500">*</span>
                      )}
                    </label>
                    {fkMeta && fkOptions[name] ? (
                      <select
                        className="input-field"
                        value={formData[name] ?? ""}
                        onChange={(e) =>
                          setFormData((prev) => ({ ...prev, [name]: e.target.value }))
                        }
                        required={col.is_nullable === "NO" && mode === "create"}
                        disabled={mode === "update" && isPk}
                      >
                        <option value="">— Select —</option>
                        {fkOptions[name].map((opt) => (
                          <option key={String(opt.value)} value={String(opt.value)}>
                            {opt.label}
                          </option>
                        ))}
                      </select>
                    ) : schema.column_choices?.[name] ? (
                      // Column has CHECK constraint choices → render dropdown
                      <select
                        className="input-field"
                        value={formData[name] ?? ""}
                        onChange={(e) =>
                          setFormData((prev) => ({ ...prev, [name]: e.target.value }))
                        }
                        required={col.is_nullable === "NO" && mode === "create"}
                        disabled={mode === "update" && isPk}
                      >
                        <option value="">— Select —</option>
                        {schema.column_choices[name].map((opt) => (
                          <option key={opt} value={opt}>
                            {opt}
                          </option>
                        ))}
                      </select>
                    ) : (
                      <input
                        className="input-field"
                        type={
                          name.endsWith('_email') ? 'email' :
                          name.endsWith('_phone') ? 'tel' :
                          ['integer', 'numeric', 'double precision'].includes(col.data_type) ? 'number' :
                          col.data_type === 'date' ? 'date' :
                          'text'
                        }
                        step={['numeric', 'double precision'].includes(col.data_type) ? '0.01' : undefined}
                        min={
                          ['quantity', 'quantity_on_hand', 'total_amount', 'total_items_count', 'amount', 'unit_cost', 'p_price', 'work_time', 'hours', 'capacity'].includes(name) ? "0" :
                          name === 'year' ? "2020" :
                          name === 'rating' ? "1" :
                          undefined
                        }
                        max={
                          name === 'year' ? "2100" :
                          name === 'rating' ? "5" :
                          undefined
                        }
                        pattern={
                          name.endsWith('_phone') ? "^\\+?[\\d\\s-]{9,15}$" :
                          undefined
                        }
                        value={formData[name] ?? ""}
                        onChange={(e) =>
                          setFormData((prev) => ({ ...prev, [name]: e.target.value }))
                        }
                        onBlur={isPk ? handlePkBlur : undefined}
                        readOnly={mode === "update" && isPk && !isCompositePk}
                        required={col.is_nullable === "NO" && mode === "create" && !col.column_default}
                      />
                    )}
                  </div>
                );
              })}
          </div>

          {/* Error banner INSIDE the form — prominent and close to the save button */}
          {formError && (
            <div className="rounded-xl border border-red-400/40 bg-red-500/10 px-4 py-3 text-sm font-semibold text-red-800 backdrop-blur-sm">
              <span className="mr-2 text-base font-bold">Error:</span>
              {formError}
            </div>
          )}

          <div className="flex gap-3">
            <button type="submit" className="btn-primary" disabled={actionLoading}>
              {actionLoading ? "Saving..." : "Save"}
            </button>
            <button
              type="button"
              className="btn-secondary"
              onClick={() => {
                setMode(null);
                setFormData({});
                setFormError("");
              }}
            >
              Cancel
            </button>
          </div>
        </form>
      )}

      <div className={`overflow-hidden ${GLASS_CARD}`}>
        <div className="overflow-x-auto">
          <table className="w-full text-sm">
            <thead>
              <tr>
                {columns.map((col) => {
                  const fk = schema?.foreign_keys.find((f) => f.column === col);
                  return (
                    <th
                      key={col}
                      className="border-b border-white/20 bg-transparent px-4 py-3.5 text-left text-xs font-bold uppercase tracking-wider text-slate-800"
                    >
                      {fk?.label ?? col}
                    </th>
                  );
                })}
                {!schema?.read_only && (
                  <th className="border-b border-white/20 bg-transparent px-4 py-3.5 text-left text-xs font-bold uppercase tracking-wider text-slate-800">
                    Actions
                  </th>
                )}
              </tr>
            </thead>
            <tbody>
              {rows.length === 0 ? (
                <tr>
                  <td
                    colSpan={columns.length + (schema?.read_only ? 0 : 1)}
                    className="px-4 py-12 text-center font-medium text-slate-600"
                  >
                    No records in this table
                  </td>
                </tr>
              ) : (
                rows.map((row, idx) => {
                  const rowKey = isCompositePk
                    ? (pk as string[]).map((c) => row[c]).join("-")
                    : String(row[pk as string]);
                  return (
                    <tr
                      key={rowKey ?? idx}
                      className="border-b border-white/10 bg-transparent transition hover:bg-white/20"
                    >
                      {columns.map((col) => (
                        <td key={col} className="whitespace-nowrap px-4 py-3 font-medium text-slate-900">
                          {cellValue(row, col)}
                        </td>
                      ))}
                      {!schema?.read_only && (
                        <td className="whitespace-nowrap px-4 py-3">
                          <button
                            type="button"
                            className="rounded-full bg-white/20 px-3 py-1 text-xs font-semibold text-slate-900 backdrop-blur-sm transition hover:bg-white/40"
                            onClick={() => startUpdate(row)}
                          >
                            Edit
                          </button>
                          <button
                            type="button"
                            className="ml-2 rounded-full bg-black/10 px-3 py-1 text-xs font-semibold text-red-700 backdrop-blur-sm transition hover:bg-red-500/20"
                            onClick={() => handleDelete(row)}
                          >
                            Delete
                          </button>
                        </td>
                      )}
                    </tr>
                  );
                })
              )}
            </tbody>
          </table>
        </div>
        {rows.length < total && (
          <p className="border-t border-white/20 px-4 py-3 text-xs font-medium text-slate-600">
            Showing {rows.length} of {total.toLocaleString("en-US")} records
          </p>
        )}
      </div>
    </div>
  );
}
