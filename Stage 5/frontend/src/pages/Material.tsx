import { useCallback } from "react";
import CrudTablePage from "../components/CrudTablePage";
import { api } from "../api/client";

const COLUMNS = [
  { key: "m_id", label: "Material ID" },
  { key: "weight_per_meter", label: "Weight / Meter" },
  { key: "material_name", label: "Material Name" },
  { key: "color", label: "Color" },
  { key: "properties_json", label: "Properties" },
];

function formatCell(key: string, value: unknown): string {
  if (value == null) return "—";
  if (key === "properties_json" && typeof value === "object") {
    return JSON.stringify(value);
  }
  return String(value);
}

export default function Material() {
  const fetchRows = useCallback(
    (limit = 100, offset = 0) => api.getTableRows("material", limit, offset),
    [],
  );

  return (
    <CrudTablePage
      title="Materials"
      tableName="material"
      columns={COLUMNS}
      fetchRows={fetchRows}
      getRowKey={(row) => String(row.m_id)}
      getRecordPk={(row) => String(row.m_id)}
      formatCell={formatCell}
    />
  );
}
