import { useCallback } from "react";
import CrudTablePage from "../components/CrudTablePage";
import { api } from "../api/client";

const COLUMNS = [
  { key: "material_name", label: "Material Name" },
  { key: "variant_details", label: "Variant Details" },
  { key: "amount", label: "Amount" },
];

function formatCell(key: string, value: unknown): string {
  if (value == null) return "—";
  if (key === "amount" && typeof value === "number") {
    return value.toLocaleString("en-US", { minimumFractionDigits: 2, maximumFractionDigits: 2 });
  }
  return String(value);
}

export default function MaterialRequirements() {
  const fetchRows = useCallback(
    (limit = 100, offset = 0) => api.getRequired(limit, offset),
    [],
  );

  return (
    <CrudTablePage
      title="Material Requirements"
      tableName="required"
      columns={COLUMNS}
      fetchRows={fetchRows}
      getRowKey={(row) => `${row.m_id}-${row.v_id}`}
      getRecordPk={(row) => `${row.m_id},${row.v_id}`}
      formatCell={formatCell}
    />
  );
}
