import { useCallback } from "react";
import CrudTablePage from "../components/CrudTablePage";
import { api } from "../api/client";

const COLUMNS = [
  { key: "employee_name", label: "Employee Name" },
  { key: "variant_details", label: "Variant Details" },
  { key: "hours", label: "Hours" },
];

function formatCell(key: string, value: unknown): string {
  if (value == null) return "—";
  if (key === "hours" && typeof value === "number") {
    return value.toLocaleString("en-US", { minimumFractionDigits: 2, maximumFractionDigits: 2 });
  }
  return String(value);
}

export default function ProductionHours() {
  const fetchRows = useCallback(
    (limit = 100, offset = 0) => api.getWorksOn(limit, offset),
    [],
  );

  return (
    <CrudTablePage
      title="Production Hours"
      tableName="works_on"
      columns={COLUMNS}
      fetchRows={fetchRows}
      getRowKey={(row) => `${row.e_id}-${row.v_id}`}
      getRecordPk={(row) => `${row.e_id},${row.v_id}`}
      formatCell={formatCell}
    />
  );
}
