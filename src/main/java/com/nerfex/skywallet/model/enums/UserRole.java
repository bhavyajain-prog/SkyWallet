package com.nerfex.skywallet.model.enums;

/**
 * Application-wide user roles for authorization.
 * Stored as an @ElementCollection on the User entity,
 * which maps to a `user_roles` join table automatically.
 */
public enum UserRole {
    USER,
    ADMIN
}
