import React, { useState } from "react";
import { Alert, Button, Card, CardContent, Stack, TextField, Typography } from "@mui/material";
import { useNavigate } from "react-router-dom";
import { loginAndDetectRole } from "../services/auth";

function Login() {
  const [username, setUsername] = useState("");
  const [password, setPassword] = useState("");
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState("");
  const navigate = useNavigate();

  const login = async (event) => {
    event.preventDefault();
    setError("");

    if (!username.trim() || !password.trim()) {
      setError("Username and password are required.");
      return;
    }

    try {
      setLoading(true);
      const { role } = await loginAndDetectRole(username.trim(), password);

      navigate(role === "ADMIN" ? "/admin" : "/user", { replace: true });
    } catch (loginError) {
      const status = loginError?.response?.status;

      if (status === 401 || status === 403) {
        setError("Invalid credentials. Please try again.");
      } else {
        setError("Backend unreachable or unexpected error.");
      }
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="container py-5 d-flex justify-content-center">
      <Card sx={{ width: 420, maxWidth: "100%" }}>
        <CardContent>
          <Typography variant="h4" component="h1" gutterBottom>
            RBAC Login
          </Typography>
          <Typography variant="body2" color="text.secondary" sx={{ mb: 2 }}>
            Sign in with your Spring Boot credentials.
          </Typography>

          {error && (
            <Alert severity="error" sx={{ mb: 2 }}>
              {error}
            </Alert>
          )}

          <form onSubmit={login}>
            <Stack spacing={2}>
              <TextField
                label="Username"
                variant="outlined"
                value={username}
                onChange={(event) => setUsername(event.target.value)}
                fullWidth
              />
              <TextField
                label="Password"
                type="password"
                variant="outlined"
                value={password}
                onChange={(event) => setPassword(event.target.value)}
                fullWidth
              />
              <Button type="submit" variant="contained" disabled={loading}>
                {loading ? "Logging in..." : "Login"}
              </Button>
            </Stack>
          </form>
        </CardContent>
      </Card>
    </div>
  );
}

export default Login;
