package com.nerfex.skywallet.controller;

import com.nerfex.skywallet.model.User;
import com.nerfex.skywallet.security.CurrentUser;
import com.nerfex.skywallet.security.UserPrincipal;
import com.nerfex.skywallet.service.UserService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.Map;
import java.util.UUID;

/**
 * User management endpoints.
 *
 * <p>All endpoints require authentication (enforced by SecurityConfig's
 * {@code anyRequest().authenticated()} rule).</p>
 */
@RestController
@RequestMapping("/api/v1/users")
@RequiredArgsConstructor
public class UserController {

    private final UserService userService;

    /**
     * GET /api/v1/users/{id}
     * Retrieve a user by ID. Uses @CurrentUser for audit/authorization context.
     */
    @GetMapping("/{id}")
    public ResponseEntity<Map<String, Object>> findById(
            @CurrentUser UserPrincipal currentUser,
            @PathVariable UUID id) {
        User user = userService.findById(id);
        return ResponseEntity.ok(wrapSuccess(user, "User retrieved successfully"));
    }

    /**
     * GET /api/v1/users/search?email=...
     * Search for a user by email.
     */
    @GetMapping("/search")
    public ResponseEntity<Map<String, Object>> searchUser(
            @CurrentUser UserPrincipal currentUser,
            @RequestParam String email) {
        User user = userService.findByEmail(email);
        return ResponseEntity.ok(wrapSuccess(user, "User found"));
    }

    // ── Helper ──

    private Map<String, Object> wrapSuccess(Object data, String message) {
        return Map.of(
                "success", true,
                "message", message,
                "data", data,
                "timestamp", LocalDateTime.now()
        );
    }
}
