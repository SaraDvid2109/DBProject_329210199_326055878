import { useCallback } from "react";
import CrudTablePage from "../components/CrudTablePage";
import { api } from "../api/client";

const COLUMNS = [
  { key: "e_id", label: "Employee ID" },
  { key: "e_phone", label: "Phone" },
  { key: "e_name", label: "Name" },
  { key: "role", label: "Role" },
  { key: "salary", label: "Salary" },
  { key: "hire_date", label: "Hire Date" },
];

function formatCell(key: string, value: unknown): string {
  if (value == null) return "—";
  if (key === "salary" && typeof value === "number") {
    return value.toLocaleString("en-US", { minimumFractionDigits: 2, maximumFractionDigits: 2 });
  }
  return String(value);
}

export default function Employee() {
  const fetchRows = useCallback(
    (limit = 100, offset = 0) => api.getTableRows("employee", limit, offset),
    [],
  );

  return (
    <CrudTablePage
      title="Employees"
      tableName="employee"
      columns={COLUMNS}
      fetchRows={fetchRows}
      getRowKey={(row) => String(row.e_id)}
      getRecordPk={(row) => String(row.e_id)}
      formatCell={formatCell}
    />
  );
}
