# Technology Stack

## Language & Runtime

| Aspect | Value |
|--------|-------|
| Language | Java |
| Version | 21 (LTS) |
| Build System | Maven 3.9+ (via `mvnw` wrapper) |
| Package | `com.nerfex.skywallet` |

## Framework

| Component | Technology | Version |
|-----------|-----------|---------|
| Core Framework | Spring Boot | 4.0.2 |
| Web Layer | Spring WebMVC (`spring-boot-starter-webmvc`) | — |
| Data Access | Spring Data JPA (`spring-boot-starter-data-jpa`) | — |
| Validation | Spring Validation (`spring-boot-starter-validation`) | — |
| Security | Spring Security (`spring-boot-starter-security`) | — |
| Monitoring | Spring Actuator (`spring-boot-starter-actuator`) | — |

## Dependencies

### Core Dependencies

| Dependency | Purpose | Scope |
|-----------|---------|-------|
| `spring-boot-starter-data-jpa` | JPA/Hibernate ORM | compile |
| `spring-boot-starter-webmvc` | REST API (MVC) | compile |
| `spring-boot-starter-validation` | Bean validation (`@Valid`, `@NotBlank`, etc.) | compile |
| `spring-boot-starter-actuator` | Health checks, metrics | compile |
| `spring-boot-starter-security` | Authentication/authorization | compile |

### Security Dependencies

| Dependency | Purpose | Version |
|-----------|---------|---------|
| `jjwt-api` | JWT token API | 0.12.6 |
| `jjwt-impl` | JWT token implementation | 0.12.6 (runtime) |
| `jjwt-jackson` | JWT JSON serialization | 0.12.6 (runtime) |

### Database Dependencies

| Dependency | Purpose | Scope |
|-----------|---------|-------|
| `postgresql` | Production database driver | runtime |
| `h2` | Development/test in-memory database | runtime |
| `flyway-core` | Database schema migrations | compile |
| `flyway-database-postgresql` | Flyway PostgreSQL support | compile |

### Dev Tools

| Dependency | Purpose | Scope |
|-----------|---------|-------|
| `spring-boot-devtools` | Auto-restart, live reload | runtime (optional) |
| `lombok` | Boilerplate reduction (`@Data`, `@Builder`, `@Slf4j`) | compile (optional) |

### Test Dependencies

| Dependency | Purpose | Scope |
|-----------|---------|-------|
| `spring-boot-starter-data-jpa-test` | JPA test utilities (`@DataJpaTest`) | test |
| `spring-boot-starter-webmvc-test` | MVC test utilities (`@WebMvcTest`, `MockMvc`) | test |

## Build Configuration

### Maven Plugins

- **`maven-compiler-plugin`**: Configured with Lombok annotation processor path
- **`spring-boot-maven-plugin`**: Excludes Lombok from production JAR

### Build Commands

```bash
./mvnw clean install              # Full build
./mvnw clean install -DskipTests  # Build without tests
./mvnw spring-boot:run            # Run development server (port 8080)
./mvnw spring-boot:run -Dspring-boot.run.profiles=dev  # Dev profile
```

## Configuration

### Profiles

| Profile | Database | Flyway | DDL Strategy | Purpose |
|---------|----------|--------|-------------|---------|
| `dev` (default) | H2 in-memory | Disabled | `create-drop` | Local development |
| `prod` | PostgreSQL | Enabled | `validate` | Production deployment |

### Key Configuration Files

- `src/main/resources/application.properties` — Shared settings (JWT, server basics)
- `src/main/resources/application-dev.properties` — H2, verbose logging, all actuator endpoints
- `src/main/resources/application-prod.properties` — PostgreSQL, HikariCP pool, minimal logging

### Environment Variables (Production)

| Variable | Default | Purpose |
|----------|---------|---------|
| `DB_URL` | `jdbc:postgresql://localhost:5432/skywallet_db` | Database URL |
| `DB_USER` | `skywallet_app` | Database username |
| `DB_PASS` | (empty) | Database password |
| `JWT_SECRET` | `CHANGE_ME...` | JWT signing key (base64-encoded 256-bit) |
| `PORT` | `8080` | Server port |

### Application Properties (Shared)

| Property | Value | Note |
|----------|-------|------|
| `spring.jpa.open-in-view` | `false` | Prevents lazy-loading in controller layer |
| `skywallet.jwt.expiration-ms` | `3600000` | 1 hour access token |
| `skywallet.jwt.refresh-expiration-ms` | `2592000000` | 30 day refresh token |
| `server.error.include-message` | `always` | Include error messages in responses |

## Database Migrations

**16 Flyway migrations** in `src/main/resources/db/migration/`:

| Migration | Description |
|-----------|-------------|
| `V1` | Create users table |
| `V2` | Create accounts table |
| `V3` | Create wallets table (partitions) |
| `V4` | Create categories table |
| `V5` | Create transactions table |
| `V6` | Create budgets table |
| `V7` | Create contacts table |
| `V8` | Create ledger_entries table |
| `V9` | Create friend_groups table |
| `V10` | Create friend_group_members table |
| `V11` | Create group_expenses table |
| `V12` | Create expense_splits and foreign keys |
| `V13` | Add database triggers (wallet balance) |
| `V14` | Insert system categories (seed data) |
| `V15` | Add username & phone to users |
| `V16` | Add reset_token to users |
