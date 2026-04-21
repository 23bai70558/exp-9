#!/bin/bash

# User Seed Data Management Script for Unix/Linux/Mac
# This script helps manage user seed data

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SEED_FILE="$SCRIPT_DIR/src/main/resources/seed-data/users.json"
BACKUP_DIR="$SCRIPT_DIR/.seed-backups"

# Create backup directory if it doesn't exist
mkdir -p "$BACKUP_DIR"

show_menu() {
    clear
    echo
    echo "========================================"
    echo "  RBAC User Seed Data Manager"
    echo "========================================"
    echo
    echo "1. View current seed users"
    echo "2. Add new seed user"
    echo "3. Reset to default seed data"
    echo "4. Backup seed data"
    echo "5. Restore from backup"
    echo "6. Edit seed file manually"
    echo "7. Exit"
    echo
}

view_users() {
    clear
    echo
    echo "Current Seed Users:"
    echo "====================================="
    if [ -f "$SEED_FILE" ]; then
        cat "$SEED_FILE" | jq . 2>/dev/null || cat "$SEED_FILE"
    else
        echo "Seed file not found!"
    fi
    echo
    read -p "Press Enter to continue..."
}

add_user() {
    clear
    echo
    echo "Add New Seed User"
    echo "====================================="
    read -p "Enter username: " username
    read -sp "Enter password: " password
    echo
    read -p "Enter roles (comma-separated, e.g., ROLE_USER,ROLE_ADMIN): " roles

    echo
    echo "Username: $username"
    echo "Password: (hidden)"
    echo "Roles: $roles"
    read -p "Is this correct? (y/n): " confirm

    if [ "$confirm" = "y" ] || [ "$confirm" = "Y" ]; then
        echo
        echo "User entry template:"
        echo "{"
        echo "  \"username\": \"$username\","
        echo "  \"password\": \"$password\","
        echo "  \"roles\": [\"${roles//,/\", \"}\"]"
        echo "}"
        echo
        echo "Please manually add this to $SEED_FILE in the JSON array."
        
        # Try to open editor
        if command -v nano &> /dev/null; then
            nano "$SEED_FILE"
        elif command -v vi &> /dev/null; then
            vi "$SEED_FILE"
        else
            echo "Please edit $SEED_FILE manually."
        fi
    fi
}

reset_seed_data() {
    clear
    echo
    echo "Reset to Default Seed Data"
    echo "====================================="
    read -p "Are you sure? This will overwrite current seed data (y/n): " confirm

    if [ "$confirm" = "y" ] || [ "$confirm" = "Y" ]; then
        backup_seed_file
        
        mkdir -p "$(dirname "$SEED_FILE")"
        cat > "$SEED_FILE" << 'EOF'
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
  },
  {
    "username": "jane",
    "password": "jane123",
    "roles": ["ROLE_USER"]
  },
  {
    "username": "manager",
    "password": "manager123",
    "roles": ["ROLE_MANAGER", "ROLE_USER"]
  },
  {
    "username": "testuser",
    "password": "test123",
    "roles": ["ROLE_USER"]
  }
]
EOF
        echo
        echo "Seed data reset to defaults!"
        echo
    fi
    read -p "Press Enter to continue..."
}

backup_seed_file() {
    if [ -f "$SEED_FILE" ]; then
        local timestamp=$(date +%Y%m%d_%H%M%S)
        local backup_file="$BACKUP_DIR/users_${timestamp}.json"
        cp "$SEED_FILE" "$backup_file"
        echo "Backup created: $backup_file"
    fi
}

backup_menu() {
    clear
    echo
    echo "Backup Seed Data"
    echo "====================================="
    if [ -f "$SEED_FILE" ]; then
        backup_seed_file
        echo
    else
        echo "Seed file not found!"
        echo
    fi
    read -p "Press Enter to continue..."
}

restore_menu() {
    clear
    echo
    echo "Restore from Backup"
    echo "====================================="
    echo "Available backups:"
    echo

    if [ -d "$BACKUP_DIR" ] && [ -n "$(ls -1 "$BACKUP_DIR"/*.json 2>/dev/null)" ]; then
        ls -1 "$BACKUP_DIR"/*.json | xargs -n1 basename
        echo
        read -p "Enter backup filename to restore: " backup_name
        if [ -f "$BACKUP_DIR/$backup_name" ]; then
            cp "$BACKUP_DIR/$backup_name" "$SEED_FILE"
            echo "Restored from: $backup_name"
        else
            echo "Backup file not found!"
        fi
    else
        echo "No backups found!"
    fi
    echo
    read -p "Press Enter to continue..."
}

edit_menu() {
    clear
    echo
    echo "Edit Seed File"
    echo "====================================="
    echo "Opening seed file in editor..."
    echo

    mkdir -p "$(dirname "$SEED_FILE")"
    
    if command -v nano &> /dev/null; then
        nano "$SEED_FILE"
    elif command -v vi &> /dev/null; then
        vi "$SEED_FILE"
    else
        echo "No suitable text editor found. Please edit manually:"
        echo "$SEED_FILE"
    fi
}

# Main loop
while true; do
    show_menu
    read -p "Enter your choice (1-7): " choice

    case $choice in
        1) view_users ;;
        2) add_user ;;
        3) reset_seed_data ;;
        4) backup_menu ;;
        5) restore_menu ;;
        6) edit_menu ;;
        7) 
            echo
            echo "Goodbye!"
            echo
            exit 0
            ;;
        *)
            echo "Invalid choice. Please try again."
            sleep 2
            ;;
    esac
done
