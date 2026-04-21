import React from "react";
import { Alert, Button, Card, CardContent, Typography } from "@mui/material";
import { useNavigate } from "react-router-dom";
import { getRole } from "../services/auth";

function Unauthorized() {
  const navigate = useNavigate();

  return (
    <div className="container py-5 d-flex justify-content-center">
      <Card sx={{ width: 520, maxWidth: "100%" }}>
        <CardContent>
          <Typography variant="h5" component="h2" gutterBottom>
            Unauthorized Access
          </Typography>
          <Alert severity="warning" sx={{ mb: 2 }}>
            Access denied. Your role ({getRole() || "NONE"}) cannot access this resource.
          </Alert>
          <Button variant="contained" onClick={() => navigate("/")}>
            Back to Login
          </Button>
        </CardContent>
      </Card>
    </div>
  );
}

export default Unauthorized;
