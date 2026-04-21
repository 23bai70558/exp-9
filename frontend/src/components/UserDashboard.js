import React, { useState } from "react";
import { Alert, Button, Card, CardContent, Stack, Typography } from "@mui/material";
import { useNavigate } from "react-router-dom";
import apiClient from "../services/apiClient";
import { getRole, getUser, logout } from "../services/auth";
import SessionPanel from "./SessionPanel";

function UserDashboard() {
  const [message, setMessage] = useState("");
  const [error, setError] = useState("");
  const navigate = useNavigate();
  const role = getRole();

  const fetchProfile = async () => {
    setError("");
    setMessage("");

    try {
      const response = await apiClient.get("/api/user/profile");
      setMessage(response.data?.message || JSON.stringify(response.data));
    } catch (requestError) {
      setError(requestError?.response?.data?.message || "Failed to fetch profile.");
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
            User Dashboard
          </Typography>
          <Typography variant="body1" sx={{ mb: 2 }}>
            Welcome, {getUser() || "user"}. Your role is <strong>{role}</strong>.
          </Typography>

          {role === "ADMIN" && (
            <Alert severity="info" sx={{ mb: 2 }}>
              You are an admin and can navigate to the admin dashboard.
            </Alert>
          )}

          <Stack direction={{ xs: "column", sm: "row" }} spacing={2}>
            <Button variant="contained" color="success" onClick={fetchProfile}>
              Get Profile (/api/user/profile)
            </Button>
            {role === "ADMIN" && (
              <Button variant="outlined" color="error" onClick={() => navigate("/admin")}> 
                Go to Admin Dashboard
              </Button>
            )}
            <Button variant="outlined" onClick={onLogout}>
              Logout
            </Button>
          </Stack>

          {message && (
            <Alert severity="success" sx={{ mt: 2 }}>
              {message}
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

export default UserDashboard;
