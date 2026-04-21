# User Seed Data Management

This documents the seed data system for managing users in the RBAC application.

## Overview

The application uses an in-memory user repository that is populated with seed data at startup. Users are loaded from a JSON configuration file and their passwords are encrypted with BCrypt.

## Architecture

### Components

1. **UserEntity** (`model/UserEntity.java`)
   - POJO representing a user with username, password, and roles

2. **UserRepository** (`repository/UserRepository.java`)
   - In-memory repository for storing and retrieving users

3. **UserSeedDataLoader** (`service/UserSeedDataLoader.java`)
   - Spring Component that loads seed users from JSON file on application startup
   - Automatically encodes passwords with BCrypt

4. **CustomUserDetailsService** (`service/CustomUserDetailsService.java`)
   - Spring Security UserDetailsService that loads users from the repository
   - Converts UserEntity to Spring Security UserDetails

## Seed Data Configuration

### File Location
```
src/main/resources/seed-data/users.json
```

### File Format

```json
[
  {
    "username": "admin",
    "password": "admin123",
    "roles": ["ROLE_ADMIN", "ROLE_USER"]
  },
  {
    "username": "john",
    "password": "password123",
    "roles": ["ROLE_USER"]
  }
]
```

### Default Users

The application comes with 5 default seed users:

| Username | Password | Roles | Access |
|----------|----------|-------|--------|
| admin | admin123 | ROLE_ADMIN, ROLE_USER | Admin dashboard + User profile |
| john | password123 | ROLE_USER | User profile only |
| jane | jane123 | ROLE_USER | User profile only |
| manager | manager123 | ROLE_MANAGER, ROLE_USER | User profile only (MANAGER role for future use) |
| testuser | test123 | ROLE_USER | User profile only |

## Management Scripts

### Windows

Run the batch script:
```bash
manage-seed-data.bat
```

Menu options:
1. **View current seed users** - Display all users in JSON format
2. **Add new seed user** - Interactive prompt to add a new user (opens JSON file for manual entry)
3. **Reset to default seed data** - Restore default users (with automatic backup)
4. **Backup seed data** - Create a timestamped backup
5. **Restore from backup** - Restore from a previous backup
6. **Edit seed file manually** - Open JSON file in Notepad
7. **Exit** - Close the script

### Unix/Linux/Mac

Run the shell script:
```bash
./manage-seed-data.sh
```

Same menu options as Windows. The script automatically detects available editors (nano/vi).

## How It Works

### Startup Flow

1. **Application starts** → Spring Boot initializes
2. **UserSeedDataLoader is triggered** (implements CommandLineRunner)
3. **Loads JSON file** from `seed-data/users.json`
4. **For each user:**
   - Checks if user already exists in repository
   - Encodes password with BCrypt
   - Stores user in UserRepository
5. **Logs user creation** with username and roles

### Authentication Flow

1. User logs in with credentials (HTTP Basic auth)
2. Spring Security calls `CustomUserDetailsService.loadUserByUsername()`
3. Service retrieves user from UserRepository
4. Converts roles to GrantedAuthority objects
5. Returns UserDetails for authentication
6. Password is verified using BCrypt encoder

## Testing Seed Data

### Using cURL

```bash
# Login as admin
curl -u admin:admin123 http://localhost:8080/api/user/profile
curl -u admin:admin123 http://localhost:8080/api/admin/dashboard

# Login as regular user
curl -u john:password123 http://localhost:8080/api/user/profile
curl -u john:password123 http://localhost:8080/api/admin/dashboard  # Will receive 403 Forbidden
```

### Using Frontend

1. Build and run the React frontend
2. Login page will appear
3. Use any of the default credentials above

## Adding Custom Users

### Method 1: Edit JSON File Directly

1. Open `src/main/resources/seed-data/users.json`
2. Add a new user entry to the JSON array:
   ```json
   {
     "username": "newuser",
     "password": "newpass123",
     "roles": ["ROLE_USER"]
   }
   ```
3. Restart the application
4. New user will be loaded at startup

### Method 2: Use Management Script

1. Run `manage-seed-data.bat` (Windows) or `manage-seed-data.sh` (Unix)
2. Select "Add new seed user"
3. Follow the interactive prompts
4. Script will show you the JSON format needed
5. Edit the file and restart application

## Available Roles

- `ROLE_USER` - Basic user access
- `ROLE_ADMIN` - Admin dashboard access + all user features
- `ROLE_MANAGER` - Manager role (for future use)

Custom roles can be added by modifying the JSON and updating SecurityConfig if needed.

## Persistence Notes

⚠️ **Important:** The current implementation uses **in-memory storage**. This means:
- Users are reset when the application restarts
- No data persists across sessions
- Only useful for development/testing

### Migrating to Database

To use a real database:
1. Add JPA/Hibernate dependency to pom.xml
2. Convert UserEntity to @Entity with @Table annotation
3. Extend UserRepository from JpaRepository
4. Create database migration scripts
5. Update SecurityConfig if needed

## Troubleshooting

### Seed data not loading

**Problem:** Users don't appear when application starts

**Solution:**
1. Check that `src/main/resources/seed-data/users.json` exists
2. Verify JSON format is valid (use online JSON validator)
3. Check application logs for errors
4. Ensure `UserSeedDataLoader` bean is created (check Spring startup logs)

### JSON parsing error

**Problem:** Error loading seed data file

**Solution:**
1. Validate JSON syntax: `{`, `}`, `[`, `]`, proper escaping
2. Use the management script to reset to defaults
3. Check for special characters in passwords that need escaping

### User login fails

**Problem:** User exists in seed file but login fails

**Solution:**
1. Verify username is exact (case-sensitive)
2. Verify password is correct (plain text in JSON, BCrypt in memory)
3. Check user roles include required roles for the endpoint
4. Check application logs for authentication errors

## Security Considerations

1. **Passwords in JSON:** Seeds are plaintext in JSON, encrypted at runtime with BCrypt
2. **Development Only:** For production, use a real database with encrypted storage
3. **Role-Based Access:** Endpoints protected with `@PreAuthorize` or SecurityConfig rules
4. **Authentication:** Uses HTTP Basic auth; use HTTPS in production

## File Encoding

- Seed file uses UTF-8 encoding
- Supports Unicode characters in usernames and passwords
- JSON must be valid UTF-8

---

**Last Updated:** April 2026  
**Related Components:** CustomUserDetailsService, SecurityConfig, UserRepository
