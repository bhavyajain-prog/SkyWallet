# Code Conventions

## Code Style

### Java Version Features

- **Java 21**: Uses modern Java features (records not yet adopted — sticking with Lombok `@Data`)
- **UUID for IDs**: All entity primary keys are `UUID`, not `Long`
- **BigDecimal for currency**: All monetary values use `BigDecimal` with `(15, 2)` precision
- **ISO 8601 dates**: `LocalDateTime` for timestamps, `LocalDate` for dates

### Lombok Usage (Pervasive)

Every entity and most DTOs use Lombok extensively:

```java
@Data                    // Getters, setters, equals, hashCode, toString
@Builder                 // Builder pattern constructor
@NoArgsConstructor       // JPA requires default constructor
@AllArgsConstructor      // Required for @Builder to work with @NoArgsConstructor
@Slf4j                   // Logger (on service classes)
@RequiredArgsConstructor // Constructor injection (on some controllers)
@Builder.Default         // Default values in builder (e.g., BigDecimal.ZERO)
```

### Entity Pattern

All entities follow the same template:

```java
@Entity
@Table(name = "table_name")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class EntityName {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    // ... fields with @Column annotations ...

    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;

    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;

    // ── Lifecycle ──
    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
        updatedAt = LocalDateTime.now();
    }

    @PreUpdate
    protected void onUpdate() {
        updatedAt = LocalDateTime.now();
    }
}
```

**Key conventions in entities:**
- Column names use `snake_case` (mapped via `@Column(name = ...)`)
- Java field names use `camelCase`
- `@JsonIgnore` on parent relationship fields to prevent circular serialization
- `FetchType.LAZY` on all `@ManyToOne` relationships
- `CascadeType.ALL` + `orphanRemoval = true` on `@OneToMany` owned collections
- `@Builder.Default` for fields with default values

### Dependency Injection

**Constructor injection** is the standard pattern:

```java
// Explicit constructor (most common)
public AuthService(AuthenticationManager authenticationManager,
                   UserRepository userRepository, ...) {
    this.authenticationManager = authenticationManager;
    this.userRepository = userRepository;
}

// Lombok shorthand (used in UserController)
@RequiredArgsConstructor
public class UserController {
    private final UserService userService;
}
```

No `@Autowired` field injection is used.

### DTO Pattern

**Request DTOs** use Jakarta validation annotations:

```java
@Data
public class UserRegistrationDTO {
    @NotBlank(message = "Email is required")
    @Email(message = "Email must be valid")
    private String email;

    @NotBlank(message = "Password is required")
    @Size(min = 8, max = 100, message = "Password must be 8-100 characters")
    private String password;
}
```

**Response DTOs** use Lombok `@Builder`:

```java
@Data
@Builder
public class AuthResponse {
    private String accessToken;
    private String refreshToken;
    private String tokenType;
    private long expiresIn;
}
```

**Current naming inconsistency:** Some DTOs use `*DTO` suffix (`UserRegistrationDTO`, `TransferRequestDTO`), others use `*Request`/`*Response` (newer pattern). The project is migrating toward `*Request`/`*Response`.

### Controller Response Pattern

Controllers wrap responses in `Map<String, Object>` with consistent structure:

```java
return ResponseEntity.ok(Map.of(
    "success", true,
    "timestamp", LocalDateTime.now(),
    "data", responseData
));
```

No formal `ApiResponse<T>` wrapper class exists yet — the documented pattern in `API_STANDARDS.md` hasn't been fully implemented.

### Service Pattern

- Direct implementation (no service interfaces)
- `@Transactional` on write methods, `@Transactional(readOnly = true)` on reads
- `@Slf4j` for structured logging
- `@Value("${...}")` for injecting configuration properties

```java
@Service
@Slf4j
public class AuthService {
    @Transactional
    public void resetPassword(ResetPasswordRequest request) {
        // ...
        log.info("Password reset successful for: {}", user.getEmail());
    }
}
```

### Repository Pattern

Simple Spring Data JPA — no custom repository implementations:

```java
@Repository
public interface UserRepository extends JpaRepository<User, UUID> {
    Optional<User> findByEmail(String email);
    boolean existsByEmail(String email);
}
```

## Error Handling

Centralized in `GlobalExceptionHandler.java` using `@RestControllerAdvice`:

| Exception Type | HTTP Status | Error Code |
|---------------|------------|------------|
| `ResourceNotFoundException` | 404 | `RESOURCE_NOT_FOUND` |
| `BadCredentialsException` | 401 | `INVALID_CREDENTIALS` |
| `AuthenticationException` | 401 | `AUTHENTICATION_FAILED` |
| `MethodArgumentNotValidException` | 400 | `VALIDATION_ERROR` |
| `IllegalArgumentException` | 400 | `BAD_REQUEST` |
| `Exception` (catch-all) | 500 | `INTERNAL_ERROR` |

Error responses follow consistent format:
```json
{
  "success": false,
  "timestamp": "...",
  "error": { "code": "...", "message": "..." }
}
```

## Logging

- **Framework:** SLF4J via Lombok `@Slf4j`
- **Level:** `DEBUG` for `com.nerfex.skywallet` in dev, `INFO` in prod
- **Pattern:** Key operations logged at `INFO` (login, registration, password reset)
- **Security:** JWT validation failures logged at `WARN`
- **No MDC usage** yet (documented in ARCHITECTURE.md but not implemented)

## Configuration Conventions

- Properties files follow Spring Boot standard naming
- Sensitive values (DB password, JWT secret) use environment variable fallbacks: `${ENV_VAR:default}`
- `.properties.example` files committed as templates; actual `.properties` files gitignored
- Profile-specific config via `application-{profile}.properties`
