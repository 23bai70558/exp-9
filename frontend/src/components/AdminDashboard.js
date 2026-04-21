import React, { useState } from "react";
import { Alert, Button, Card, CardContent, Stack, Typography } from "@mui/material";
import { useNavigate } from "react-router-dom";
import apiClient from "../services/apiClient";
import { getUser, logout } from "../services/auth";
import SessionPanel from "./SessionPanel";

function AdminDashboard() {
  const [adminMessage, setAdminMessage] = useState("");
  const [userMessage, setUserMessage] = useState("");
  const [error, setError] = useState("");
  const navigate = useNavigate();

  const fetchAdminData = async () => {
    setError("");
    setAdminMessage("");

    try {
      const response = await apiClient.get("/api/admin/dashboard");
      setAdminMessage(response.data?.message || JSON.stringify(response.data));
    } catch (requestError) {
      setError(requestError?.response?.data?.message || "Failed to fetch admin dashboard.");
    }
  };

  const fetchUserData = async () => {
    setError("");
    setUserMessage("");

    try {
      const response = await apiClient.get("/api/user/profile");
      setUserMessage(response.data?.message || JSON.stringify(response.data));
    } catch (requestError) {
      setError(requestError?.response?.data?.message || "Failed to fetch user profile.");
    }
  };

  const onLogout = () => {
    logout();
    navigate("/", { replace: true });
  };

  return (
    <div className="container py-5">
      <Card>
        <CardContent>
          <Typography variant="h4" component="h2" gutterBottom>
            Admin Dashboard
          </Typography>
          <Typography variant="body1" sx={{ mb: 2 }}>
            Welcome, {getUser() || "admin"}. You have full access.
          </Typography>

          <Stack direction={{ xs: "column", sm: "row" }} spacing={2}>
            <Button variant="contained" color="error" onClick={fetchAdminData}>
              Get Admin Data (/api/admin/dashboard)
            </Button>
            <Button variant="outlined" color="success" onClick={fetchUserData}>
              Get User Profile (/api/user/profile)
            </Button>
            <Button variant="outlined" onClick={onLogout}>
              Logout
            </Button>
          </Stack>

          {adminMessage && (
            <Alert severity="success" sx={{ mt: 2 }}>
              {adminMessage}
            </Alert>
          )}

          {userMessage && (
            <Alert severity="info" sx={{ mt: 2 }}>
              {userMessage}
            </Alert>
          )}

          {error && (
            <Alert severity="error" sx={{ mt: 2 }}>
              {error}
            </Alert>
          )}
        </CardContent>
      </Card>

      <SessionPanel />
    </div>
  );
}

export default AdminDashboard;
