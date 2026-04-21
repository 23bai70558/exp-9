import React from "react";
import { Navigate, Outlet } from "react-router-dom";
import { getRole, isAuthenticated } from "../services/auth";

function ProtectedRoute({ allowRoles = [] }) {
  if (!isAuthenticated()) {
    return <Navigate to="/" replace />;
  }

  const role = getRole();

  if (allowRoles.length > 0 && !allowRoles.includes(role)) {
    return <Navigate to="/unauthorized" replace />;
  }

  return <Outlet />;
}

export default ProtectedRoute;
