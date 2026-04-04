package com.nerfex.skywallet.security;

import org.springframework.security.core.annotation.AuthenticationPrincipal;

import java.lang.annotation.*;

/**
 * Resolves the current authenticated {@link UserPrincipal} in controller methods.
 *
 * <p>Usage:</p>
 * <pre>{@code
 * @GetMapping("/me")
 * public ResponseEntity<?> me(@CurrentUser UserPrincipal user) {
 *     UUID id = user.getId();
 *     String email = user.getEmail();
 * }
 * }</pre>
 *
 * <p>Eliminates manual casting from {@code Authentication.getPrincipal()}.</p>
 */
@Target(ElementType.PARAMETER)
@Retention(RetentionPolicy.RUNTIME)
@Documented
@AuthenticationPrincipal
public @interface CurrentUser {
}
