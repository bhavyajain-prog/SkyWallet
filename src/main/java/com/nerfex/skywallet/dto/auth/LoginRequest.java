package com.nerfex.skywallet.dto.auth;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class LoginRequest {

    @NotBlank(message = "Identifier is required (email or username)")
    private String identifier;

    @NotBlank(message = "Password is required")
    private String password;
}
