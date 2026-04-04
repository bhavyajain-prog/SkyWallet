package com.nerfex.skywallet.security;

import lombok.extern.slf4j.Slf4j;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;

import java.util.UUID;

/**
 * Reusable authorization utility for resource-ownership checks.
 *
 * <p>Inject this into any service that needs to verify "does the current user
 * own this resource?" ADMIN users bypass ownership checks.</p>
 *
 * <h3>Usage:</h3>
 * <pre>{@code
 * @Service
 * public class AccountService {
 *     private final ResourceOwnershipChecker ownershipChecker;
 *
 *     public AccountResponse getAccount(UUID accountId, UUID currentUserId) {
 *         Account account = accountRepository.findById(accountId).orElseThrow(...);
 *         ownershipChecker.verifyOwnership(account.getUser().getId(), currentUserId);
 *         return mapper.toResponse(account);
 *     }
 * }
 * }</pre>
 */
@Component
@Slf4j
public class ResourceOwnershipChecker {

    /**
     * Verifies that the current user owns the resource.
     * ADMIN users bypass the check.
     *
     * @param resourceOwnerId the UUID of the user who owns the resource
     * @param currentUserId   the UUID of the authenticated user
     * @throws AccessDeniedException if ownership fails and user is not ADMIN
     */
    public void verifyOwnership(UUID resourceOwnerId, UUID currentUserId) {
        if (resourceOwnerId.equals(currentUserId)) {
            return; // owner — allowed
        }

        // Check if current user is ADMIN
        if (hasRole("ROLE_ADMIN")) {
            log.debug("ADMIN override: user {} accessing resource owned by {}",
                    currentUserId, resourceOwnerId);
            return;
        }

        log.warn("Ownership denied: user {} tried to access resource owned by {}",
                currentUserId, resourceOwnerId);
        throw new AccessDeniedException(
                "You do not have permission to access this resource");
    }

    private boolean hasRole(String role) {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth == null) return false;

        return auth.getAuthorities().stream()
                .map(GrantedAuthority::getAuthority)
                .anyMatch(role::equals);
    }
}
