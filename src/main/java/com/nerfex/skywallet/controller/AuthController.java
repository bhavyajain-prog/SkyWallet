package com.nerfex.skywallet.controller;

import com.nerfex.skywallet.dto.auth.*;
import com.nerfex.skywallet.dto.user.UserProfileResponse;
import com.nerfex.skywallet.dto.user.UserRegistrationDTO;
import com.nerfex.skywallet.security.CurrentUser;
import com.nerfex.skywallet.security.UserPrincipal;
import com.nerfex.skywallet.service.AuthService;
import com.nerfex.skywallet.service.UserService;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.Map;

@RestController
@RequestMapping("/api/v1/auth")
public class AuthController {

    private final AuthService authService;
    private final UserService userService;

    public AuthController(AuthService authService, UserService userService) {
        this.authService = authService;
        this.userService = userService;
    }

    /**
     * POST /api/v1/auth/login
     * Accepts email or username as "identifier" + password.
     */
    @PostMapping("/login")
    public ResponseEntity<Map<String, Object>> login(@Valid @RequestBody LoginRequest request) {
        AuthResponse tokens = authService.login(request);

        return ResponseEntity.ok(Map.of(
                "success", true,
                "timestamp", LocalDateTime.now(),
                "data", tokens
        ));
    }

    /**
     * POST /api/v1/auth/register
     * Public registration endpoint.
     */
    @PostMapping("/register")
    public ResponseEntity<Map<String, Object>> register(
            @Valid @RequestBody UserRegistrationDTO request) {
        var user = userService.registerUser(request);

        return ResponseEntity.status(201).body(Map.of(
                "success", true,
                "timestamp", LocalDateTime.now(),
                "data", Map.of(
                        "id", user.getId(),
                        "email", user.getEmail(),
                        "username", user.getUsername(),
                        "message", "Registration successful. Please log in."
                )
        ));
    }

    /**
     * POST /api/v1/auth/refresh
     * Exchange a valid refresh token for a new access token.
     */
    @PostMapping("/refresh")
    public ResponseEntity<Map<String, Object>> refreshToken(
            @Valid @RequestBody RefreshTokenRequest request) {
        AuthResponse tokens = authService.refreshToken(request);

        return ResponseEntity.ok(Map.of(
                "success", true,
                "timestamp", LocalDateTime.now(),
                "data", tokens
        ));
    }

    /**
     * POST /api/v1/auth/forgot-password
     * Generates a reset token (sent via email in production).
     * Always returns 200 to prevent email enumeration.
     */
    @PostMapping("/forgot-password")
    public ResponseEntity<Map<String, Object>> forgotPassword(
            @Valid @RequestBody ForgotPasswordRequest request) {
        authService.forgotPassword(request);

        return ResponseEntity.ok(Map.of(
                "success", true,
                "timestamp", LocalDateTime.now(),
                "data", Map.of(
                        "message", "If the email exists, a password reset link has been sent."
                )
        ));
    }

    /**
     * POST /api/v1/auth/reset-password
     * Resets password using a valid reset token.
     */
    @PostMapping("/reset-password")
    public ResponseEntity<Map<String, Object>> resetPassword(
            @Valid @RequestBody ResetPasswordRequest request) {
        authService.resetPassword(request);

        return ResponseEntity.ok(Map.of(
                "success", true,
                "timestamp", LocalDateTime.now(),
                "data", Map.of(
                        "message", "Password has been reset successfully. Please log in."
                )
        ));
    }

    /**
     * GET /api/v1/auth/me
     * Returns lightweight user profile — name, username, email, phone, total balance.
     * Requires authentication (Bearer token).
     *
     * <p>Uses @CurrentUser to resolve the authenticated UserPrincipal — no manual casting.</p>
     */
    @GetMapping("/me")
    public ResponseEntity<Map<String, Object>> me(@CurrentUser UserPrincipal user) {
        UserProfileResponse profile = authService.getCurrentUserProfile(user.getId());

        return ResponseEntity.ok(Map.of(
                "success", true,
                "timestamp", LocalDateTime.now(),
                "data", profile
        ));
    }
}
