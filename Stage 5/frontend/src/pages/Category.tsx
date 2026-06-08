import { useCallback } from "react";
import CrudTablePage from "../components/CrudTablePage";
import { api } from "../api/client";

const COLUMNS = [
  { key: "c_id", label: "Category ID" },
  { key: "c_name", label: "Category Name" },
];

export default function Category() {
  const fetchRows = useCallback(
    (limit = 100, offset = 0) => api.getTableRows("category", limit, offset),
    [],
  );

  return (
    <CrudTablePage
      title="Categories"
      tableName="category"
      columns={COLUMNS}
      fetchRows={fetchRows}
      getRowKey={(row) => String(row.c_id)}
      getRecordPk={(row) => String(row.c_id)}
    />
  );
}
