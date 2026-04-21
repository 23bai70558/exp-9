import React from "react";
import { Card, CardContent, Chip, Stack, Typography } from "@mui/material";
import { getRole, getUser } from "../services/auth";

function SessionPanel() {
  const role = getRole();
  const user = getUser();

  return (
    <Card sx={{ mt: 3 }}>
      <CardContent>
        <Typography variant="h6" gutterBottom>
          Session Storage Snapshot
        </Typography>
        <Stack direction="row" spacing={1}>
          <Chip label={`user: ${user || "N/A"}`} color="primary" variant="outlined" />
          <Chip label={`role: ${role || "N/A"}`} color="secondary" variant="outlined" />
        </Stack>
      </CardContent>
    </Card>
  );
}

export default SessionPanel;
