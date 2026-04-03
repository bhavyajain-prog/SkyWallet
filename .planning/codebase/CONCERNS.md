# Concerns

## Technical Debt

### 1. Zero Test Coverage 🔴

**Severity:** Critical  
**Location:** `src/test/` (empty)

The project has no tests whatsoever. The authentication and registration flows — the most security-critical code paths — are completely untested. This makes refactoring risky and regressions undetectable.

**Impact:** Every future change risks breaking authentication, balance calculations, or data integrity.

### 2. Incomplete API Response Abstraction 🟡

**Severity:** Medium  
**Location:** Controllers (all)

Controllers manually construct `Map<String, Object>` responses instead of using a typed `ApiResponse<T>` wrapper class. The `API_STANDARDS.md` documents a structured approach with `ApiResponse`, `PageResponse`, `ErrorResponse`, but these classes don't exist in the codebase.

**Current pattern:**
```java
return ResponseEntity.ok(Map.of("success", true, "timestamp", LocalDateTime.now(), "data", tokens));
```

**Risk:** Inconsistent response formats across endpoints as more controllers are added.

### 3. Duplicate Registration Endpoint 🟡

**Severity:** Medium  
**Location:** `AuthController.java` + `UserController.java`

User registration is exposed via two different endpoints:
- `POST /api/v1/auth/register` (AuthController)
- `POST /api/v1/users/register` (UserController)

Both call `UserService.registerUser()` but have different response formats.

### 4. Missing Mapper Layer 🟡

**Severity:** Medium  
**Location:** Service/Controller layers

The architecture documents describe a `mapper/` package with dedicated mapper classes (`UserMapper`, `AccountMapper`, etc.), but no mapper classes exist. Entity-to-DTO conversion is done inline in services. This will become problematic as entity complexity grows.

### 5. No Email Service Implementation 🟡

**Severity:** Medium  
**Location:** `AuthService.java:113`

```java
// TODO: Send email with reset link containing the token
```

The forgot-password flow generates a reset token and logs it to console. In production, this token should be sent via email. No email dependency (`spring-boot-starter-mail`) exists in `pom.xml`.

### 6. DTO Naming Inconsistency 🟢

**Severity:** Low  
**Location:** `src/main/java/com/nerfex/skywallet/dto/`

Some DTOs use `*DTO` suffix (`UserRegistrationDTO`, `TransferRequestDTO`), while newer ones use `*Request`/`*Response` (`LoginRequest`, `AuthResponse`). The project should standardize on one convention.

## Security Concerns

### 1. JWT Secret Default Value 🔴

**Severity:** Critical  
**Location:** `application.properties:18`

```properties
skywallet.jwt.secret=${JWT_SECRET:CHANGE_ME_GENERATE_A_SECURE_256_BIT_KEY}
```

The default JWT secret is a placeholder. If `JWT_SECRET` environment variable is not set, the application starts with an insecure key. The `JwtTokenProvider` Base64-decodes the secret — `CHANGE_ME...` will likely cause a runtime error (not a valid base64 string), but this should be validated at startup.

### 2. Password Reset Token Logged 🔴

**Severity:** Critical (for production)  
**Location:** `AuthService.java:110-111`

```java
log.info("Password reset token generated for: {}. Token: {} (remove in production)",
        user.getEmail(), resetToken);
```

The actual reset token value is logged at INFO level. In production, this exposes the token in server logs, allowing anyone with log access to reset any user's password.

### 3. No Rate Limiting 🟡

**Severity:** Medium  
**Location:** All endpoints

No rate limiting is implemented on any endpoint. The login and password reset endpoints are particularly vulnerable to brute-force attacks. The `API_STANDARDS.md` documents rate limiting headers but no implementation exists.

### 4. Single Role System 🟢

**Severity:** Low  
**Location:** `JwtAuthenticationFilter.java:49`

```java
List.of(new SimpleGrantedAuthority("ROLE_USER"))
```

All authenticated users get the same `ROLE_USER` authority. There's no admin role or fine-grained permissions despite the `ARCHITECTURE.md` mentioning "ADMIN" and "USER" roles. The User entity has no `role` field.

### 5. No JWT Blacklisting 🟡

**Severity:** Medium  
**Location:** Security layer

When logging out or resetting passwords, previously issued tokens remain valid until expiration. No token blacklist mechanism exists. The architecture docs mention Redis for JWT blacklisting, but Redis isn't integrated.

### 6. User Lookup Endpoints Exposed 🟡

**Severity:** Medium  
**Location:** `UserController.java`

`GET /api/v1/users/{id}` and `GET /api/v1/users/search?email=` return full User entities (including relationship collections) to any authenticated user. These should be scoped to the authenticated user only, or return limited data, and should not expose other users' data.

## Performance Concerns

### 1. No Index on Frequently Queried Columns 🟡

**Severity:** Medium  
**Location:** Flyway migrations

While the migrations define indexes on primary key and email columns, many relationship columns that will be queried frequently (e.g., `wallet.account_id`, `transaction.wallet_id`) may lack appropriate composite indexes for common query patterns.

### 2. Eager Collection Loading Risk 🟡

**Severity:** Medium  
**Location:** Entity relationships

The `User` entity has 4 `@OneToMany` collections (accounts, wallets, categories, contacts). While relationships use `FetchType.LAZY`, the `UserController.GET /{id}` endpoint returns the full User entity (not a DTO), which can trigger Hibernate lazy-loading exceptions or N+1 queries depending on serialization.

### 3. No Caching 🟢

**Severity:** Low (current scale)  
**Location:** Global

No caching layer exists (no Caffeine, no Redis, no Hibernate L2 cache). Acceptable at current scale but will need attention as user count grows.

## Fragile Areas

### 1. Registration Auto-Provisioning Chain 🟡

**Location:** `UserService.registerUser()`

Registration creates 3 entities in a single `@Transactional` method: User → Account → Wallet. If any step fails, the entire transaction rolls back correctly, but there's no retry logic. If the DB has unique constraint violations (rare username collisions), the username suffix loop (`baseUsername + attempt`) could theoretically loop many times.

### 2. Balance Calculation via DB Trigger 🟡

**Location:** `V13__Add_Triggers.sql`

Wallet balances are maintained by PostgreSQL triggers. This means:
- Balance logic is split between Java (application) and SQL (database)
- H2 (dev database) doesn't use Flyway → triggers don't exist in dev
- Balance behavior in dev vs prod may differ significantly
- Testing balance updates requires a PostgreSQL instance

### 3. Documentation-Code Divergence 🟡

**Location:** Root `.md` files vs actual code

The `ARCHITECTURE.md`, `DATABASE_DESIGN.md`, and `DEVELOPMENT_GUIDE.md` describe a much larger system than what's actually implemented. Many documented packages (`mapper/`, `util/`), classes, and patterns don't exist yet. This creates false expectations when onboarding or planning.

Documented but non-existent:
- `mapper/` package (UserMapper, AccountMapper, etc.)
- `util/` package (DateUtils, CurrencyUtils, etc.)
- `config/DatabaseConfig.java`, `WebConfig.java`, `OpenApiConfig.java`, `AsyncConfig.java`, `JwtConfig.java`
- Multiple service classes (AccountService, WalletService, TransactionService, etc.)
- Multiple controller classes (AccountController, WalletController, TransactionController, etc.)
- Numerous DTO request/response classes

## Summary

| Category | Critical 🔴 | Medium 🟡 | Low 🟢 |
|----------|------------|-----------|--------|
| Technical Debt | 1 (no tests) | 4 | 1 |
| Security | 2 (JWT secret, token logging) | 3 | 1 |
| Performance | 0 | 2 | 1 |
| Fragile Areas | 0 | 3 | 0 |
| **Total** | **3** | **12** | **3** |
