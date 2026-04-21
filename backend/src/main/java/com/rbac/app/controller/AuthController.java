package com.rbac.app.controller;

import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.HashMap;
import java.util.Map;

@RestController
public class AuthController {

    @GetMapping("/api/user/profile")
    public Map<String, String> getUserProfile(Authentication authentication) {
        Map<String, String> response = new HashMap<>();
        response.put("message", "User profile accessed successfully!");
        response.put("username", authentication.getName());
        response.put("role", authentication.getAuthorities().toString());
        return response;
    }

    @GetMapping("/api/admin/dashboard")
    public Map<String, String> getAdminDashboard(Authentication authentication) {
        Map<String, String> response = new HashMap<>();
        response.put("message", "Admin dashboard accessed successfully!");
        response.put("username", authentication.getName());
        response.put("role", authentication.getAuthorities().toString());
        response.put("adminData", "Confidential admin information");
        return response;
    }

}
