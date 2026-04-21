# Frontend Integration with RBAC (Experiment 9)
![alt text](image.png)
This React frontend integrates with the RBAC backend from Experiment 7 and demonstrates session-based role authorization in the UI.

## Objective

- Build React UI for RBAC APIs.
- Use Bootstrap + Material UI.
- Implement session-based authentication.
- Restrict routes and UI controls based on roles (`USER` / `ADMIN`).
- Demonstrate role-based access from frontend.

## Tech Stack

- React
- React Router
- Axios
- Bootstrap
- Material UI (`@mui/material`)

## Installation

```bash
npm install
npm start
```

App runs on `http://localhost:3000`.

Backend expected on `http://localhost:8080`.

## Implemented Features

1. Login Page

- Accepts username and password.
- Calls backend (`/api/user/profile`) to validate credentials.
- Detects role by probing admin API (`/api/admin/dashboard`).
- Stores session values in `sessionStorage`:
	- `user`
	- `role`
	- `authHeader`
- Redirects:
	- `USER` -> `/user`
	- `ADMIN` -> `/admin`

2. Role-Based Dashboards

- User Dashboard:
	- Calls `/api/user/profile`.
	- No admin controls visible for `USER` role.
- Admin Dashboard:
	- Calls `/api/admin/dashboard`.
	- Also accesses `/api/user/profile`.

3. Role-Based UI Control

- Navbar shows `Admin Dashboard` button only for `ADMIN`.
- Route guard blocks unauthorized navigation and redirects to `/unauthorized`.

4. Logout

- Uses `sessionStorage.clear()`.
- Redirects to login screen.

## Project Structure

```text
frontend/
	src/
		components/
			AdminDashboard.js
			Login.js
			ProtectedRoute.js
			SessionPanel.js
			Unauthorized.js
			UserDashboard.js
		services/
			apiClient.js
			auth.js
		App.js
```

## Required Screenshots Checklist

- Login UI
- USER accessing user endpoint
- USER denied access to admin endpoint (`/admin` -> unauthorized)
- ADMIN accessing admin endpoint
- Session storage showing role
- Unauthorized access handling

## Notes

- RBAC route checks are implemented in `ProtectedRoute`.
- Auth header is added automatically using Axios interceptor.
- This frontend assumes backend RBAC APIs are already functional.
