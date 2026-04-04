package com.nerfex.skywallet.security;

import com.nerfex.skywallet.model.User;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import org.jspecify.annotations.NonNull;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;

import java.util.Collection;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

/**
 * Spring Security principal that carries user identity + roles.
 * Used as Authentication.getPrincipal() throughout the app.
 *
 * <p>Resolved automatically via @CurrentUser in controller methods.</p>
 */
@Getter
@Builder
@AllArgsConstructor
public class UserPrincipal implements UserDetails {

    private final UUID id;
    private final String email;
    private final String password;
    private final Collection<? extends GrantedAuthority> authorities;

    // ── Factory Methods ──

    /**
     * Build from a JPA User entity (used by CustomUserDetailsService).
     */
    public static UserPrincipal from(User user) {
        List<GrantedAuthority> authorities = user.getRoles().stream()
                .map(role -> new SimpleGrantedAuthority("ROLE_" + role.name()))
                .collect(Collectors.toList());

        return UserPrincipal.builder()
                .id(user.getId())
                .email(user.getEmail())
                .password(user.getPasswordHash())
                .authorities(authorities)
                .build();
    }

    /**
     * Build from JWT claims (used by JwtAuthenticationFilter).
     * No DB call required — roles come from the token.
     */
    public static UserPrincipal fromJwt(UUID id, String email, Collection<String> roles) {
        List<GrantedAuthority> authorities = roles.stream()
                .map(role -> new SimpleGrantedAuthority("ROLE_" + role))
                .collect(Collectors.toList());

        return UserPrincipal.builder()
                .id(id)
                .email(email)
                .password(null) // not needed post-authentication
                .authorities(authorities)
                .build();
    }

    // ── UserDetails contract ──

    @Override
    @NonNull
    public String getUsername() {
        return email; // Spring Security convention
    }

    @Override
    public boolean isAccountNonExpired() {
        return true;
    }

    @Override
    public boolean isAccountNonLocked() {
        return true;
    }

    @Override
    public boolean isCredentialsNonExpired() {
        return true;
    }

    @Override
    public boolean isEnabled() {
        return true;
    }
}
