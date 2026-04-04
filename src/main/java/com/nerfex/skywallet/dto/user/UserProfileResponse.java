package com.nerfex.skywallet.dto.user;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.UUID;

/**
 * Lightweight user profile response — no partitions, no transaction logs.
 * Designed for the /me endpoint to keep payload small.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class UserProfileResponse {

    private UUID id;
    private String firstName;
    private String lastName;
    private String username;
    private String email;
    private String phone;
    private String currency;
    private BigDecimal totalBalance;
    private LocalDateTime createdAt;
}
