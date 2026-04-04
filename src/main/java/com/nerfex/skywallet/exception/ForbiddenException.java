package com.nerfex.skywallet.exception;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.ResponseStatus;

/**
 * Thrown when an authenticated user lacks permission for a specific operation.
 * Maps to HTTP 403 Forbidden.
 */
@ResponseStatus(HttpStatus.FORBIDDEN)
public class ForbiddenException extends RuntimeException {

    public ForbiddenException(String resourceName, String field, Object value) {
        super(String.format("Access denied to %s with %s: %s", resourceName, field, value));
    }
}
