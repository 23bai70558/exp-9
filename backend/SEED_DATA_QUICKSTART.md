# Seed Data Quick Start Guide

## 🚀 Running the Application with Seed Data

### Step 1: Start the Application

**Windows:**
```bash
cd backend
run.bat
```

**Unix/Linux/Mac:**
```bash
cd backend
./run.sh
```

The application will:
1. Start Spring Boot
2. Auto-load 5 default users
3. Be ready for authentication on `http://localhost:8080`

### Step 2: Test with Default Users

Use any of these credentials:

```
Username: admin    | Password: admin123    | Access: Admin + User
Username: john     | Password: password123 | Access: User only
Username: jane     | Password: jane123     | Access: User only
Username: manager  | Password: manager123  | Access: User only
Username: testuser | Password: test123     | Access: User only
```

### Step 3: Test Endpoints

**Get User Profile (requires ROLE_USER):**
```bash
curl -u admin:admin123 http://localhost:8080/api/user/profile
```

**Get Admin Dashboard (requires ROLE_ADMIN):**
```bash
curl -u admin:admin123 http://localhost:8080/api/admin/dashboard
curl -u john:password123 http://localhost:8080/api/admin/dashboard  # Returns 403
```

## 📝 Managing Users

### View Current Users

Run the management script:

**Windows:**
```bash
manage-seed-data.bat
```

**Unix/Linux/Mac:**
```bash
chmod +x manage-seed-data.sh
./manage-seed-data.sh
```

### Add a New User

1. Run management script → Select option 2 (Add new seed user)
2. Enter username, password, and roles
3. Edit the JSON file directly to add the entry
4. Restart application
5. New user will be loaded

**Example - Adding a "supervisor" user:**

1. Open `src/main/resources/seed-data/users.json`
2. Add before the closing `]`:
```json
  {
    "username": "supervisor",
    "password": "supervisor123",
    "roles": ["ROLE_SUPERVISOR", "ROLE_USER"]
  }
```
3. Save file
4. Restart application
5. Login with `supervisor:supervisor123`

### Reset to Defaults

Run management script → Select option 3 (Reset to default seed data)

A backup will be automatically created before resetting.

## 🔐 Password Security

- Passwords are stored as **plain text in JSON** (for development only!)
- At startup, they are **encrypted with BCrypt**
- In memory, only BCrypt hashes are stored
- Never use real passwords in seed data for production

## 📁 File Structure

```
backend/
├── src/main/resources/seed-data/
│   └── users.json                    ← Seed data file
├── src/main/java/com/rbac/app/
│   ├── model/UserEntity.java         ← User model
│   ├── repository/UserRepository.java ← In-memory store
│   ├── service/
│   │   ├── UserSeedDataLoader.java   ← Loads data at startup
│   │   └── CustomUserDetailsService.java ← Authenticates users
├── manage-seed-data.bat              ← Windows management script
├── manage-seed-data.sh               ← Unix/Linux management script
└── SEED_DATA_README.md               ← Full documentation
```

## 🧪 Testing Checklist

- [ ] Application starts without errors
- [ ] Can login as admin
- [ ] Can access `/api/user/profile` as regular user
- [ ] Can access `/api/admin/dashboard` as admin only
- [ ] Can add new seed user and login
- [ ] Can reset to defaults

## 🔧 Troubleshooting

### Users not showing up
1. Check `src/main/resources/seed-data/users.json` exists
2. Verify JSON syntax (use online JSON validator)
3. Check application logs for errors
4. Run `manage-seed-data.bat/sh` → option 3 to reset

### Login fails but user is in seed data
1. Check username is exact (case-sensitive)
2. Verify password (blank before BCrypt encoding)
3. Restart application after adding users
4. Check user roles in JSON

### Invalid JSON error
1. Open `manage-seed-data.bat/sh` → option 6 (Edit)
2. Fix JSON syntax errors
3. Save file
4. Restart application

## 🎯 Next Steps

- Add more users for testing different roles
- Create new roles as needed
- Test role-based access control
- Migrate to database when ready (see SEED_DATA_README.md)

---

Need more help? See **SEED_DATA_README.md** for detailed documentation.
