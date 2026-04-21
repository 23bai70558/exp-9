package com.rbac.app.service;

import com.rbac.app.model.UserEntity;
import com.rbac.app.repository.UserRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UsernameNotFoundException;

import static org.junit.jupiter.api.Assertions.*;

/**
 * Integration tests to verify seed data loads correctly
 * Run with: mvn test -Dtest=UserSeedDataTest
 */
@SpringBootTest
public class UserSeedDataTest {

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private CustomUserDetailsService customUserDetailsService;

    private static final String[] EXPECTED_USERS = {"admin", "john", "jane", "manager", "testuser"};

    @BeforeEach
    void setUp() {
        // Clear and reload seed data
        userRepository.clear();
    }

    @Test
    public void testDefaultSeedUsersExist() {
        for (String username : EXPECTED_USERS) {
            assertTrue(userRepository.existsByUsername(username),
                "Expected user '" + username + "' not found in repository");
        }
    }

    @Test
    public void testAdminUserHasCorrectRoles() {
        UserEntity admin = userRepository.findByUsername("admin")
            .orElseThrow(() -> new AssertionError("Admin user not found"));

        assertTrue(admin.getRoles().contains("ROLE_ADMIN"),
            "Admin user should have ROLE_ADMIN");
        assertTrue(admin.getRoles().contains("ROLE_USER"),
            "Admin user should have ROLE_USER");
    }

    @Test
    public void testRegularUserHasOnlyUserRole() {
        UserEntity john = userRepository.findByUsername("john")
            .orElseThrow(() -> new AssertionError("John user not found"));

        assertTrue(john.getRoles().contains("ROLE_USER"),
            "John should have ROLE_USER");
        assertFalse(john.getRoles().contains("ROLE_ADMIN"),
            "John should not have ROLE_ADMIN");
    }

    @Test
    public void testManagerUserHasManagerRole() {
        UserEntity manager = userRepository.findByUsername("manager")
            .orElseThrow(() -> new AssertionError("Manager user not found"));

        assertTrue(manager.getRoles().contains("ROLE_MANAGER"),
            "Manager user should have ROLE_MANAGER");
        assertTrue(manager.getRoles().contains("ROLE_USER"),
            "Manager user should have ROLE_USER");
    }

    @Test
    public void testLoadUserByUsernameReturnsCorrectUser() {
        UserDetails userDetails = customUserDetailsService.loadUserByUsername("john");

        assertNotNull(userDetails, "UserDetails should not be null");
        assertEquals("john", userDetails.getUsername(), "Username should be 'john'");
        assertTrue(userDetails.isAccountNonExpired(), "Account should not be expired");
        assertTrue(userDetails.isAccountNonLocked(), "Account should not be locked");
        assertTrue(userDetails.isEnabled(), "Account should be enabled");
    }

    @Test
    public void testLoadUserByUsernameThrowsExceptionForInvalidUser() {
        assertThrows(UsernameNotFoundException.class, () -> {
            customUserDetailsService.loadUserByUsername("nonexistent");
        });
    }

    @Test
    public void testPasswordsAreNotNull() {
        for (String username : EXPECTED_USERS) {
            UserEntity user = userRepository.findByUsername(username)
                .orElseThrow(() -> new AssertionError("User " + username + " not found"));

            assertNotNull(user.getPassword(),
                "Password should not be null for user: " + username);
            assertFalse(user.getPassword().isEmpty(),
                "Password should not be empty for user: " + username);
        }
    }

    @Test
    public void testUserDetailsAuthoritiesAreCorrect() {
        UserDetails adminDetails = customUserDetailsService.loadUserByUsername("admin");

        assertEquals(2, adminDetails.getAuthorities().size(),
            "Admin should have 2 authorities");

        assertTrue(adminDetails.getAuthorities().stream()
                .anyMatch(auth -> auth.getAuthority().equals("ROLE_ADMIN")),
            "Admin should have ROLE_ADMIN authority");

        assertTrue(adminDetails.getAuthorities().stream()
                .anyMatch(auth -> auth.getAuthority().equals("ROLE_USER")),
            "Admin should have ROLE_USER authority");
    }

    @Test
    public void testFindAllReturnsAllUsers() {
        var allUsers = userRepository.findAll();

        assertEquals(EXPECTED_USERS.length, allUsers.size(),
            "Should have " + EXPECTED_USERS.length + " users");

        for (String username : EXPECTED_USERS) {
            assertTrue(allUsers.containsKey(username),
                "Repository should contain user: " + username);
        }
    }

    @Test
    public void testUserPasswordsAreDifferent() {
        var allUsers = userRepository.findAll();
        var passwords = allUsers.values().stream()
            .map(UserEntity::getPassword)
            .distinct()
            .count();

        assertEquals(EXPECTED_USERS.length, passwords,
            "All users should have different passwords");
    }
}
