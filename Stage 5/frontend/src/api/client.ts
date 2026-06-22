const API_BASE = "/api";

function getToken(): string | null {
  return localStorage.getItem("clothohub_token");
}

export function setToken(token: string): void {
  localStorage.setItem("clothohub_token", token);
}

export function clearToken(): void {
  localStorage.removeItem("clothohub_token");
  localStorage.removeItem("clothohub_user");
}

export class ApiError extends Error {
  constructor(
    message: string,
    public status: number,
  ) {
    super(message);
  }
}

async function request<T>(path: string, options: RequestInit = {}): Promise<T> {
  const headers: Record<string, string> = {
    "Content-Type": "application/json",
    ...(options.headers as Record<string, string>),
  };
  const token = getToken();
  if (token) {
    headers.Authorization = `Bearer ${token}`;
  }

  const res = await fetch(`${API_BASE}${path}`, { ...options, headers });
  if (!res.ok) {
    const body = await res.json().catch(() => ({}));
    throw new ApiError(body.detail ?? res.statusText, res.status);
  }
  if (res.status === 204) return undefined as T;
  return res.json();
}

export const api = {
  login: (username: string, password: string) =>
    request<{ access_token: string; username: string }>("/auth/login", {
      method: "POST",
      body: JSON.stringify({ username, password }),
    }),

  getTables: () =>
    request<{ name: string; label: string; read_only: boolean }[]>("/tables"),

  getTableSchema: (table: string) => request<TableSchema>(`/tables/${table}/schema`),

  getTableRows: (table: string, limit = 100, offset = 0) =>
    request<{ rows: Record<string, unknown>[]; total: number }>(
      `/tables/${table}?limit=${limit}&offset=${offset}`,
    ),

  getOrderItems: (limit = 100, offset = 0) =>
    request<{
      rows: {
        item_id: number;
        order_id: number | null;
        variant_details: string;
        quantity: number;
        line_total: number | null;
      }[];
      total: number;
    }>(`/order-items?limit=${limit}&offset=${offset}`),

  getWorksOn: (limit = 100, offset = 0) =>
    request<{
      rows: {
        e_id: number;
        v_id: number;
        hours: number;
        employee_name: string;
        variant_details: string;
      }[];
      total: number;
    }>(`/works-on?limit=${limit}&offset=${offset}`),

  getRequired: (limit = 100, offset = 0) =>
    request<{
      rows: {
        m_id: number;
        v_id: number;
        amount: number;
        material_name: string;
        variant_details: string;
      }[];
      total: number;
    }>(`/required?limit=${limit}&offset=${offset}`),

  getRecordByPk: (table: string, pk: string) =>
    request<{ data: Record<string, unknown> }>(`/tables/${table}/record?pk=${encodeURIComponent(pk)}`),

  createRow: (table: string, data: Record<string, unknown>) =>
    request<{ data: Record<string, unknown> }>(`/tables/${table}`, {
      method: "POST",
      body: JSON.stringify({ data }),
    }),

  updateRow: (table: string, data: Record<string, unknown>) =>
    request<{ data: Record<string, unknown> }>(`/tables/${table}`, {
      method: "PUT",
      body: JSON.stringify({ data }),
    }),

  deleteRow: (table: string, pk: string) =>
    request<{ message: string }>(`/tables/${table}?pk=${encodeURIComponent(pk)}`, {
      method: "DELETE",
    }),

  getFkOptions: (table: string, column: string) =>
    request<{ value: unknown; label: string }[]>(`/tables/${table}/fk-options/${column}`),

  getWarehouseStockValue: () =>
    request<WarehouseStockRow[]>("/dashboard/warehouse-stock-value"),

  getActiveSuppliers: () =>
    request<ActiveSupplierRow[]>("/dashboard/active-suppliers-quarter"),

  getLowStockAlerts: (threshold = 50, warehouseId?: number) => {
    const params = new URLSearchParams({ threshold: String(threshold) });
    if (warehouseId != null) params.set("warehouse_id", String(warehouseId));
    return request<LowStockRow[]>(`/dashboard/low-stock-alerts?${params}`);
  },

  balanceNovaHours: (targetHours = 8) =>
    request<{ rows_adjusted: number; message: string }>(
      `/dashboard/balance-nova-hours?target_hours=${targetHours}`,
      { method: "POST" },
    ),

  syncDeliveredOrders: () =>
    request<{ orders_updated: number; units_received: number; message: string }>(
      "/orders/sync",
      { method: "POST" },
    ),
};

export interface TableSchema {
  name: string;
  label: string;
  primary_key: string | string[];
  read_only: boolean;
  columns: { column_name: string; data_type: string; is_nullable: string; column_default: string | null }[];
  foreign_keys: {
    column: string;
    ref_table: string;
    label: string;
  }[];
  column_choices: Record<string, string[]>;
}

export interface WarehouseStockRow {
  w_id: number;
  manager_name: string;
  w_location: string;
  variant_count: number;
  total_stock_value: number;
}

export interface ActiveSupplierRow {
  s_id: number;
  s_name: string;
  orders_this_quarter: number;
  total_value: number;
}

export interface LowStockRow {
  v_id: number;
  p_name: string;
  p_brand: string;
  v_color: string;
  quantity_on_hand: number;
  w_location: string;
  total_material_required: number;
}
