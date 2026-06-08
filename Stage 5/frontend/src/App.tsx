import { BrowserRouter, Navigate, Route, Routes } from "react-router-dom";
import Layout from "./components/Layout";
import Login from "./components/Login";
import ProtectedRoute from "./components/ProtectedRoute";
import { AuthProvider } from "./context/AuthContext";
import Dashboard from "./pages/Dashboard";
import Category from "./pages/Category";
import Employee from "./pages/Employee";
import Material from "./pages/Material";
import MaterialRequirements from "./pages/MaterialRequirements";
import OrderItems from "./pages/OrderItems";
import ProductionHours from "./pages/ProductionHours";
import TableCrud from "./pages/TableCrud";

function App() {
  return (
    <AuthProvider>
      <BrowserRouter>
        <Routes>
          <Route path="/login" element={<Login />} />
          <Route
            element={
              <ProtectedRoute>
                <Layout />
              </ProtectedRoute>
            }
          >
            <Route index element={<Dashboard />} />
            <Route path="table/category" element={<Category />} />
            <Route path="table/material" element={<Material />} />
            <Route path="table/employee" element={<Employee />} />
            <Route path="table/works_on" element={<ProductionHours />} />
            <Route path="table/required" element={<MaterialRequirements />} />
            <Route path="table/order_items" element={<OrderItems />} />
            <Route path="table/:tableName" element={<TableCrud />} />
          </Route>
          <Route path="*" element={<Navigate to="/" replace />} />
        </Routes>
      </BrowserRouter>
    </AuthProvider>
  );
}

export default App;
