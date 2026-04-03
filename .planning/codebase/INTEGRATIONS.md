# External Integrations

## Database

### PostgreSQL (Production)

| Aspect | Detail |
|--------|--------|
| Driver | `org.postgresql.Driver` |
| Default URL | `jdbc:postgresql://localhost:5432/skywallet_db` |
| Connection Pool | HikariCP (10 max, 5 min idle) |
| Migration Tool | Flyway (`classpath:db/migration`) |
| ORM | Hibernate (JPA provider via Spring Data JPA) |

**Connection pool settings (production):**
```properties
spring.datasource.hikari.maximum-pool-size=10
spring.datasource.hikari.minimum-idle=5
spring.datasource.hikari.idle-timeout=300000
spring.datasource.hikari.connection-timeout=20000
```

### H2 (Development)

| Aspect | Detail |
|--------|--------|
| URL | `jdbc:h2:mem:skywallet_dev` |
| Console | `http://localhost:8080/h2-console` |
| Schema | Auto-generated from entities (`create-drop`) |
| Flyway | Disabled (Hibernate DDL handles schema) |

## Authentication & Security

### JWT (JSON Web Tokens)

| Aspect | Detail |
|--------|--------|
| Library | `io.jsonwebtoken` (JJWT) v0.12.6 |
| Algorithm | HMAC-SHA (256-bit secret key, base64-encoded) |
| Access Token | 1 hour expiry, `type: "access"` claim |
| Refresh Token | 30 day expiry, `type: "refresh"` claim |
| Token Subject | User UUID |
| Custom Claims | `email`, `type` |

**Token flow:**
1. Login → `JwtTokenProvider.generateAccessToken()` + `generateRefreshToken()`
2. API calls → `JwtAuthenticationFilter` validates token, sets `SecurityContextHolder`
3. Refresh → `/api/v1/auth/refresh` exchanges refresh token for new pair

**Implementation files:**
- `src/main/java/com/nerfex/skywallet/security/JwtTokenProvider.java` — Token generation & validation
- `src/main/java/com/nerfex/skywallet/security/JwtAuthenticationFilter.java` — Request filter (OncePerRequestFilter)
- `src/main/java/com/nerfex/skywallet/security/CustomUserDetailsService.java` — UserDetailsService implementation

### Spring Security

| Aspect | Detail |
|--------|--------|
| Password Hashing | BCrypt (`BCryptPasswordEncoder`) |
| Session Management | Stateless (`SessionCreationPolicy.STATELESS`) |
| CSRF | Disabled (stateless API) |

**Public endpoints (no auth required):**
- `POST /api/v1/auth/login`
- `POST /api/v1/auth/register`
- `POST /api/v1/auth/refresh`
- `POST /api/v1/auth/forgot-password`
- `POST /api/v1/auth/reset-password`
- `GET /actuator/health`
- `/h2-console/**`
- `/swagger-ui/**`, `/v3/api-docs/**`

**Configuration file:** `src/main/java/com/nerfex/skywallet/config/SecurityConfig.java`

## Monitoring

### Spring Boot Actuator

| Environment | Exposed Endpoints |
|-------------|-------------------|
| Development | All (`*`) with full health details |
| Production | `health`, `info` (details when authorized) |

## External Services (Not Yet Integrated)

The following are documented as future integrations in `ARCHITECTURE.md` but have **no current implementation**:

| Service | Status | Purpose |
|---------|--------|---------|
| Email Service | ❌ Not implemented | Password reset emails (TODO in `AuthService.java:113`) |
| S3 / Cloud Storage | ❌ Not implemented | Receipt image storage |
| OCR Service | ❌ Not implemented | Receipt data extraction |
| Redis Cache | ❌ Not implemented | Session data, JWT blacklist, rate limiting |
| Message Broker (RabbitMQ/Kafka) | ❌ Not implemented | Event-driven notifications |
| OpenAPI / Swagger | ❌ Not implemented | API documentation (dependency not in pom.xml) |

## API Endpoints (Implemented)

### Auth Controller (`/api/v1/auth`)

| Method | Path | Auth | Description |
|--------|------|------|-------------|
| POST | `/login` | No | Login with email/username + password |
| POST | `/register` | No | User registration |
| POST | `/refresh` | No | Refresh access token |
| POST | `/forgot-password` | No | Request password reset |
| POST | `/reset-password` | No | Reset password with token |
| GET | `/me` | Yes | Current user profile |

### User Controller (`/api/v1/users`)

| Method | Path | Auth | Description |
|--------|------|------|-------------|
| GET | `/{id}` | Yes | Get user by ID |
| GET | `/search?email=` | Yes | Search user by email |
| POST | `/register` | Yes | Register user (duplicate of auth) |

## Response Format

All API responses follow consistent structure:

```json
// Success
{
  "success": true,
  "timestamp": "2026-01-23T10:30:00",
  "data": { ... }
}

// Error
{
  "success": false,
  "timestamp": "2026-01-23T10:30:00",
  "error": {
    "code": "RESOURCE_NOT_FOUND",
    "message": "..."
  }
}
```

Handled by `GlobalExceptionHandler` in `src/main/java/com/nerfex/skywallet/exception/GlobalExceptionHandler.java`.
