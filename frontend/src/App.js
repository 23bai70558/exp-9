import "./App.css";
import React from "react";
import { AppBar, Button, Toolbar, Typography } from "@mui/material";
import { BrowserRouter, Link, Navigate, Route, Routes } from "react-router-dom";
import AdminDashboard from "./components/AdminDashboard";
import Login from "./components/Login";
import ProtectedRoute from "./components/ProtectedRoute";
import Unauthorized from "./components/Unauthorized";
import UserDashboard from "./components/UserDashboard";
import { getRole, logout } from "./services/auth";

function NavBar() {
  const role = getRole();

  return (
    <AppBar position="static" color="default" elevation={1}>
      <Toolbar className="app-toolbar">
        <Typography variant="h6" sx={{ flexGrow: 1 }}>
          Experiment 9: Frontend RBAC
        </Typography>

        <Button color="inherit" component={Link} to="/">
          Login
        </Button>

        {(role === "USER" || role === "ADMIN") && (
          <Button color="inherit" component={Link} to="/user">
            User Dashboard
          </Button>
        )}

        {role === "ADMIN" && (
          <Button color="inherit" component={Link} to="/admin">
            Admin Dashboard
          </Button>
        )}

        {role && (
          <Button
            color="inherit"
            onClick={() => {
              logout();
              window.location.href = "/";
            }}
          >
            Logout
          </Button>
        )}
      </Toolbar>
    </AppBar>
  );
}

function App() {
  return (
    <BrowserRouter>
      <div className="app-shell">
        <NavBar />

        <Routes>
          <Route path="/" element={<Login />} />

          <Route element={<ProtectedRoute allowRoles={["USER", "ADMIN"]} />}>
            <Route path="/user" element={<UserDashboard />} />
          </Route>

          <Route element={<ProtectedRoute allowRoles={["ADMIN"]} />}>
            <Route path="/admin" element={<AdminDashboard />} />
          </Route>

          <Route path="/unauthorized" element={<Unauthorized />} />
          <Route path="*" element={<Navigate to="/" replace />} />
        </Routes>
      </div>
    </BrowserRouter>
  );
}

export default App;
