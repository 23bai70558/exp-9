# RBAC Backend (Experiment 9)

Spring Boot backend with Basic Authentication and role-based authorization for Experiment 9.

## Tech Stack

- Spring Boot 3.2.0
- Spring Security (Basic Auth)
- Java 17
- Maven

## Features

- **Basic Authentication** with username/password
- **Role-Based Access Control** (USER / ADMIN)
- **Protected Endpoints**:
  - `GET /api/user/profile` → requires ROLE_USER or ROLE_ADMIN
  - `GET /api/admin/dashboard` → requires ROLE_ADMIN
- **CORS Configuration** for localhost:3000
- **Sample Users**:
  - User: `john` / `password123` (ROLE_USER)
  - User: `jane` / `jane123` (ROLE_USER)
  - Admin: `admin` / `admin123` (ROLE_ADMIN, ROLE_USER)

## Build and Run

### Prerequisites
- Java 17+
- Maven 3.6+

### Build
```bash
cd backend
mvn clean package
```

### Run
```bash
mvn spring-boot:run
```

Server runs on `http://localhost:8080`.

## API Endpoints

### User Endpoint
```http
GET http://localhost:8080/api/user/profile
Authorization: Basic base64(username:password)
```

Response:
```json
{
  "message": "User profile accessed successfully!",
  "username": "john",
  "role": "[ROLE_USER]"
}
```

### Admin Endpoint
```http
GET http://localhost:8080/api/admin/dashboard
Authorization: Basic base64(username:password)
```

Response (admin only):
```json
{
  "message": "Admin dashboard accessed successfully!",
  "username": "admin",
  "role": "[ROLE_ADMIN, ROLE_USER]",
  "adminData": "Confidential admin information"
}
```

## Test with curl

```bash
# User access (works)
curl -u john:password123 http://localhost:8080/api/user/profile

# Admin access as user (denied - 403)
curl -u john:password123 http://localhost:8080/api/admin/dashboard

# Admin access (works)
curl -u admin:admin123 http://localhost:8080/api/admin/dashboard
```

## Frontend Integration

Frontend on `http://localhost:3000` can call these endpoints using Axios with Basic Auth headers. Session storage will store role for UI control.
