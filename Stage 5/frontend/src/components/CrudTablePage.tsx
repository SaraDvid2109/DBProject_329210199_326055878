import { FormEvent, useCallback, useEffect, useState } from "react";
import { api, ApiError, type TableSchema } from "../api/client";
import { GLASS_CARD } from "../constants/glass";

type FormMode = "create" | "update" | null;

export interface ColumnDef {
  key: string;
  label: string;
}

export interface CrudTablePageProps {
  title: string;
  tableName: string;
  columns: ColumnDef[];
  fetchRows: (limit?: number, offset?: number) => Promise<{ rows: Record<string, unknown>[]; total: number }>;
  getRowKey: (row: Record<string, unknown>) => string;
  getRecordPk: (row: Record<string, unknown>) => string;
  formatCell?: (key: string, value: unknown) => string;
  excludeFormColumns?: string[];
}

function defaultFormatCell(_key: string, value: unknown): string {
  if (value == null) return "—";
  if (typeof value === "object") return JSON.stringify(value);
  return String(value);
}

export default function CrudTablePage({
  title,
  tableName,
  columns,
  fetchRows,
  getRowKey,
  getRecordPk,
  formatCell = defaultFormatCell,
  excludeFormColumns = [],
}: CrudTablePageProps) {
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

  const pk = schema?.primary_key;
  const isCompositePk = Array.isArray(pk);
  const excluded = new Set(excludeFormColumns);

  const loadData = useCallback(async () => {
    setLoading(true);
    setError("");
    try {
      const [sch, data] = await Promise.all([api.getTableSchema(tableName), fetchRows(100, 0)]);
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
  }, [tableName, fetchRows]);

  useEffect(() => {
    loadData();
    setMode(null);
    setFormData({});
    setMessage("");
  }, [loadData]);

  function emptyForm(): Record<string, string> {
    if (!schema) return {};
    const data: Record<string, string> = {};
    for (const col of schema.columns) {
      if (excluded.has(col.column_name)) continue;
      data[col.column_name] = "";
    }
    return data;
  }

  function startCreate() {
    setMode("create");
    setFormData(emptyForm());
    setMessage("");
    setError("");
  }

  async function startUpdate(row: Record<string, unknown>) {
    if (!schema) return;
    setMode("update");
    setMessage("");
    setError("");
    try {
      const res = await api.getRecordByPk(tableName, getRecordPk(row));
      const data = emptyForm();
      for (const [key, val] of Object.entries(res.data)) {
        if (key in data) {
          data[key] = val == null ? "" : String(val);
        }
      }
      setFormData(data);
    } catch (err) {
      setMode(null);
      setError(err instanceof ApiError ? String(err.message) : "Failed to load record");
    }
  }

  async function smartFill(pkValue: string) {
    if (!pkValue.trim()) return;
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

  async function handlePkBlur(column: string) {
    if (mode !== "update" || !schema || isCompositePk) return;
    if (column === pk && formData[column]) {
      await smartFill(formData[column]);
    }
  }

  async function handleCompositePkBlur() {
    if (mode !== "update" || !schema || !isCompositePk) return;
    const pkCols = pk as string[];
    const values = pkCols.map((c) => formData[c]).filter(Boolean);
    if (values.length === pkCols.length) {
      await smartFill(values.join(","));
    }
  }

  async function handleSubmit(e: FormEvent) {
    e.preventDefault();
    if (!schema) return;
    setActionLoading(true);
    setError("");
    setMessage("");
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
      setError(err instanceof ApiError ? String(err.message) : "Failed to save");
    } finally {
      setActionLoading(false);
    }
  }

  async function handleDelete(row: Record<string, unknown>) {
    if (!schema || schema.read_only) return;
    const pkVal = getRecordPk(row);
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

  if (loading) {
    return <p className="font-medium text-slate-700">Loading {title}...</p>;
  }

  return (
    <div className="space-y-6">
      <header className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h2 className="text-3xl font-bold tracking-tight text-slate-900">{title}</h2>
          <p className="mt-1 text-sm font-medium text-slate-700/80">
            {total.toLocaleString("en-US")} records in database
          </p>
        </div>
        {!schema?.read_only && (
          <button type="button" className="btn-primary" onClick={startCreate} disabled={!!mode}>
            + New Record
          </button>
        )}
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
              .filter((c) => !excluded.has(c.column_name))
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
                    ) : (
                      <input
                        className="input-field"
                        type="text"
                        value={formData[name] ?? ""}
                        onChange={(e) =>
                          setFormData((prev) => ({ ...prev, [name]: e.target.value }))
                        }
                        onBlur={
                          isPk
                            ? isCompositePk
                              ? handleCompositePkBlur
                              : () => handlePkBlur(name)
                            : undefined
                        }
                        readOnly={mode === "update" && isPk && !isCompositePk}
                        required={col.is_nullable === "NO" && mode === "create" && !col.column_default}
                      />
                    )}
                  </div>
                );
              })}
          </div>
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
                {columns.map((col) => (
                  <th
                    key={col.key}
                    className="border-b border-white/20 bg-transparent px-4 py-3.5 text-left text-xs font-bold uppercase tracking-wider text-slate-800"
                  >
                    {col.label}
                  </th>
                ))}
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
                rows.map((row) => (
                  <tr
                    key={getRowKey(row)}
                    className="border-b border-white/10 bg-transparent transition hover:bg-white/20"
                  >
                    {columns.map((col) => (
                      <td key={col.key} className="whitespace-nowrap px-4 py-3 font-medium text-slate-900">
                        {formatCell(col.key, row[col.key])}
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
                ))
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
