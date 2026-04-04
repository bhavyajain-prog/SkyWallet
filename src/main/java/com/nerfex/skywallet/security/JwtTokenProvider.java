package com.nerfex.skywallet.security;

import io.jsonwebtoken.*;
import io.jsonwebtoken.security.Keys;
import lombok.Getter;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import javax.crypto.SecretKey;
import java.util.*;
import java.util.stream.Collectors;

@Component
@Slf4j
public class JwtTokenProvider {

    private final SecretKey signingKey;
    @Getter
    private final long accessExpirationMs;
    private final long refreshExpirationMs;

    public JwtTokenProvider(
            @Value("${skywallet.jwt.secret}") String secret,
            @Value("${skywallet.jwt.expiration-ms}") long accessExpirationMs,
            @Value("${skywallet.jwt.refresh-expiration-ms}") long refreshExpirationMs) {
        this.signingKey = Keys.hmacShaKeyFor(Base64.getDecoder().decode(secret));
        this.accessExpirationMs = accessExpirationMs;
        this.refreshExpirationMs = refreshExpirationMs;
    }

    /**
     * Generate an access token with roles embedded.
     */
    public String generateAccessToken(UUID userId, String email, Collection<String> roles) {
        return buildToken(userId, email, roles, accessExpirationMs, "access");
    }

    /**
     * Generate a refresh token (roles not needed — re-read on refresh).
     */
    public String generateRefreshToken(UUID userId, String email) {
        return buildToken(userId, email, Collections.emptyList(), refreshExpirationMs, "refresh");
    }

    private String buildToken(UUID userId, String email, Collection<String> roles,
                              long expirationMs, String tokenType) {
        Date now = new Date();
        Date expiry = new Date(now.getTime() + expirationMs);

        var builder = Jwts.builder()
                .subject(userId.toString())
                .claim("email", email)
                .claim("type", tokenType)
                .issuedAt(now)
                .expiration(expiry)
                .signWith(signingKey);

        if (roles != null && !roles.isEmpty()) {
            builder.claim("roles", String.join(",", roles));
        }

        return builder.compact();
    }

    // ── Token Parsing ──

    public UUID getUserIdFromToken(String token) {
        return UUID.fromString(parseToken(token).getSubject());
    }

    public String getEmailFromToken(String token) {
        return parseToken(token).get("email", String.class);
    }

    public String getTokenType(String token) {
        return parseToken(token).get("type", String.class);
    }

    /**
     * Extract roles from the JWT. Returns empty list if no roles claim present.
     */
    public List<String> getRolesFromToken(String token) {
        String rolesStr = parseToken(token).get("roles", String.class);
        if (rolesStr == null || rolesStr.isBlank()) {
            return List.of("USER"); // fallback default
        }
        return Arrays.stream(rolesStr.split(","))
                .map(String::trim)
                .filter(s -> !s.isEmpty())
                .collect(Collectors.toList());
    }

    public boolean validateToken(String token) {
        try {
            parseToken(token);
            return true;
        } catch (ExpiredJwtException e) {
            log.warn("JWT expired: {}", e.getMessage());
        } catch (UnsupportedJwtException e) {
            log.warn("Unsupported JWT: {}", e.getMessage());
        } catch (MalformedJwtException e) {
            log.warn("Malformed JWT: {}", e.getMessage());
        } catch (SecurityException e) {
            log.warn("Invalid JWT signature: {}", e.getMessage());
        } catch (IllegalArgumentException e) {
            log.warn("Empty JWT: {}", e.getMessage());
        }
        return false;
    }

    private Claims parseToken(String token) {
        return Jwts.parser()
                .verifyWith(signingKey)
                .build()
                .parseSignedClaims(token)
                .getPayload();
    }
}
