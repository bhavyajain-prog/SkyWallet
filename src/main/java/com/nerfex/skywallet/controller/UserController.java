package com.nerfex.skywallet.controller;

import com.nerfex.skywallet.dto.UserRegistrationDTO;
import com.nerfex.skywallet.model.User;
import com.nerfex.skywallet.service.UserService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/users")
@RequiredArgsConstructor
public class UserController {

    private final UserService userService;

    @GetMapping("/{id}")
    public ResponseEntity<Map<String, Object>> findById(@PathVariable UUID id) {
        User user = userService.findById(id);
        return ResponseEntity.ok(wrapSuccess(user, "User retrieved successfully"));
    }

    @GetMapping("/search")
    public ResponseEntity<Map<String, Object>> searchUser(@RequestParam String email) {
        User user = userService.findByEmail(email);
        return ResponseEntity.ok(wrapSuccess(user, "User found"));
    }

    @PostMapping("/register")
    public ResponseEntity<Map<String, Object>> register(@Valid @RequestBody UserRegistrationDTO dto) {
        User registeredUser = userService.registerUser(dto);
        return ResponseEntity
                .status(HttpStatus.CREATED)
                .body(wrapSuccess(registeredUser, "User registered successfully"));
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
