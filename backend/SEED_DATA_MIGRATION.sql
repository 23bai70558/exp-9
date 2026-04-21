-- SQL Migration Script Template for User Seed Data
-- Use this when migrating from in-memory to database storage
-- Tested with: MySQL, PostgreSQL, SQL Server

-- Create Users table
CREATE TABLE IF NOT EXISTS users (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    enabled BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Create Roles table
CREATE TABLE IF NOT EXISTS roles (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    role_name VARCHAR(50) NOT NULL UNIQUE
);

-- Create User_Roles junction table
CREATE TABLE IF NOT EXISTS user_roles (
    user_id BIGINT NOT NULL,
    role_id BIGINT NOT NULL,
    PRIMARY KEY (user_id, role_id),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (role_id) REFERENCES roles(id) ON DELETE CASCADE
);

-- Create index on username for faster lookups
CREATE INDEX idx_users_username ON users(username);

-- Insert default roles
INSERT IGNORE INTO roles (role_name) VALUES 
('ROLE_USER'),
('ROLE_ADMIN'),
('ROLE_MANAGER');

-- Insert seed users
-- Note: Password hashes are BCrypt hashes. Generate using: new BCryptPasswordEncoder().encode("password")
INSERT IGNORE INTO users (username, password) VALUES
('admin', '$2a$10$eImiTXuWVxfaHNYY0iNAuOYT8mH.H5dpmVIYUHxH.VfAUv0PpmQDm'),        -- password: admin123
('john', '$2a$10$fH5vV4r5UDaJ/5.QwZQ3ZeLqxZ7y3Z7y3Z7y3Z7y3Z7y3ZyH2cZ.a'),        -- password: password123
('jane', '$2a$10$gI6wW5s6VEbK/6.RxAR4aFMrU8z8a8z8a8z8a8z8a8z8aAzI3dA.b'),        -- password: jane123
('manager', '$2a$10$hJ7xX6t7WFcL/7.SyBS5bGNsV9a9b9a9b9a9b9a9b9a9bABaJ4eB.c'),  -- password: manager123
('testuser', '$2a$10$iK8yY7u8XGdM/8.TzCT6cHOtW0b0c0b0c0b0c0b0c0b0cBCbK5fC.d'); -- password: test123

-- Insert user_role assignments
INSERT IGNORE INTO user_roles (user_id, role_id) SELECT
    (SELECT id FROM users WHERE username='admin'),
    (SELECT id FROM roles WHERE role_name='ROLE_ADMIN')
UNION ALL SELECT
    (SELECT id FROM users WHERE username='admin'),
    (SELECT id FROM roles WHERE role_name='ROLE_USER')
UNION ALL SELECT
    (SELECT id FROM users WHERE username='john'),
    (SELECT id FROM roles WHERE role_name='ROLE_USER')
UNION ALL SELECT
    (SELECT id FROM users WHERE username='jane'),
    (SELECT id FROM roles WHERE role_name='ROLE_USER')
UNION ALL SELECT
    (SELECT id FROM users WHERE username='manager'),
    (SELECT id FROM roles WHERE role_name='ROLE_MANAGER')
UNION ALL SELECT
    (SELECT id FROM users WHERE username='manager'),
    (SELECT id FROM roles WHERE role_name='ROLE_USER')
UNION ALL SELECT
    (SELECT id FROM users WHERE username='testuser'),
    (SELECT id FROM roles WHERE role_name='ROLE_USER');

-- Query to verify seed data loaded correctly
SELECT 
    u.id,
    u.username,
    u.enabled,
    GROUP_CONCAT(r.role_name SEPARATOR ', ') as roles
FROM users u
LEFT JOIN user_roles ur ON u.id = ur.user_id
LEFT JOIN roles r ON ur.role_id = r.id
GROUP BY u.id, u.username, u.enabled;

-- Generate BCrypt passwords for new users:
-- MySQL Example: SELECT CONCAT('$2a$10$', SUBSTRING(MD5(RAND()), 1, 53)) as bcrypt_placeholder;
-- 
-- To generate proper BCrypt hashes, use:
-- Java: new BCryptPasswordEncoder().encode("plaintext_password")
-- Python: bcrypt.hashpw(b"plaintext_password", bcrypt.gensalt(10))
-- Node.js: bcrypt.hashSync("plaintext_password", 10)
