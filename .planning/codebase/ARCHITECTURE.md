# Architecture

## Pattern

**Layered (N-Tier) Architecture** — a Spring Boot monolith with clean separation between presentation, business logic, data access, and domain layers.

```
┌─────────────────────────────────────────────┐
│  Controller Layer  (@RestController)        │  ← HTTP request/response handling
│  DTOs, validation, response wrapping        │
├─────────────────────────────────────────────┤
│  Service Layer     (@Service)               │  ← Business logic, transactions
│  Entity orchestration, rules enforcement    │
├─────────────────────────────────────────────┤
│  Repository Layer  (@Repository)            │  ← Data access abstraction
│  Spring Data JPA, custom queries            │
├─────────────────────────────────────────────┤
│  Entity Layer      (@Entity)                │  ← Domain model / JPA entities
│  Relationships, lifecycle callbacks         │
├─────────────────────────────────────────────┤
│  Database          (PostgreSQL / H2)        │  ← Persistence, triggers, migrations
└─────────────────────────────────────────────┘
```

## Layers

### 1. Controller Layer

- **Location:** `src/main/java/com/nerfex/skywallet/controller/`
- **Pattern:** `@RestController` with `@RequestMapping` prefixes
- **Responsibilities:**
  - HTTP method routing
  - Input validation via `@Valid`
  - Authentication principal extraction (`Authentication.getPrincipal()` → `UUID`)
  - Response wrapping in `Map<String, Object>` with `success`, `timestamp`, `data` keys
  - Delegates all logic to service layer

**Active controllers:**
- `AuthController.java` (`/api/v1/auth`) — login, register, refresh, password reset, profile
- `UserController.java` (`/api/v1/users`) — user lookup, search

### 2. Service Layer

- **Location:** `src/main/java/com/nerfex/skywallet/service/`
- **Pattern:** `@Service` classes, direct implementation (no interfaces)
- **Responsibilities:**
  - Business rule enforcement
  - Cross-entity operations
  - Transaction management (`@Transactional`)
  - DTO ↔ Entity conversion (inline, not via separate mapper classes)

**Active services:**
- `AuthService.java` — Login, token refresh, password flows, user profile
- `UserService.java` — Registration (creates User → Account → Wallet chain)

### 3. Repository Layer

- **Location:** `src/main/java/com/nerfex/skywallet/repository/`
- **Pattern:** Interfaces extending `JpaRepository<Entity, UUID>`
- **Query Methods:** Spring Data derived queries (e.g. `findByEmail`, `findByUserId`)

**12 repository interfaces defined** (all extend `JpaRepository`):
- `UserRepository`, `AccountRepository`, `WalletRepository`, `CategoryRepository`
- `TransactionRepository`, `BudgetRepository`, `ContactRepository`, `LedgerEntryRepository`
- `FriendGroupRepository`, `FriendGroupMemberRepository`, `GroupExpenseRepository`, `ExpenseSplitRepository`

### 4. Entity Layer

- **Location:** `src/main/java/com/nerfex/skywallet/model/`
- **Pattern:** JPA `@Entity` classes with Lombok `@Data`, `@Builder`, `@NoArgsConstructor`, `@AllArgsConstructor`
- **ID Strategy:** UUID (`@GeneratedValue(strategy = GenerationType.UUID)`)
- **Timestamps:** `@PrePersist` and `@PreUpdate` lifecycle callbacks (not Hibernate `@CreationTimestamp`)

### 5. Security Layer

- **Location:** `src/main/java/com/nerfex/skywallet/security/`
- **Components:**
  - `JwtTokenProvider.java` — Token generation, validation, claims extraction
  - `JwtAuthenticationFilter.java` — `OncePerRequestFilter` that validates Bearer tokens
  - `CustomUserDetailsService.java` — `UserDetailsService` for Spring Security auth manager
- **Config:** `src/main/java/com/nerfex/skywallet/config/SecurityConfig.java`

## Data Flow

### Request Processing Pipeline

```
HTTP Request
    │
    ▼
[JwtAuthenticationFilter]  ── validates Bearer token, sets SecurityContext
    │
    ▼
[SecurityFilterChain]  ── checks public/protected endpoint rules
    │
    ▼
[@RestController method]  ── @Valid validates request body
    │                       ── extracts UUID from Authentication.getPrincipal()
    ▼
[@Service method]  ── @Transactional wraps DB operations
    │               ── business rule validation
    │               ── entity creation/modification
    ▼
[JpaRepository]  ── Spring Data JPA query execution
    │
    ▼
[Hibernate / JDBC]  ── SQL generation, connection pool
    │
    ▼
[PostgreSQL / H2]  ── DB triggers (e.g., wallet balance update)
```

### Registration Flow (Example)

```
POST /api/v1/auth/register
    │
    ▼
AuthController.register()
    │  validates UserRegistrationDTO
    ▼
UserService.registerUser()
    │  checks email uniqueness
    │  auto-generates username if needed
    │  hashes password (BCrypt)
    │  saves User entity
    │  creates default "Personal" Account
    │  creates default "General" Wallet partition
    ▼
Returns { success: true, data: { id, email, username } }
```

## Domain Model

### Two Modules

**Module 1 — Financial Core (6 entities):**
```
User (1) → (*) Account (1) → (*) Wallet (1) → (*) Transaction
                                   │
                                   └→ (*) Budget
User (1) → (*) Category → (*) Transaction
```

**Module 2 — Debt/Credit Ledger (6 entities):**
```
User (1) → (*) Contact (1) → (*) LedgerEntry
User (1) → (*) FriendGroup (1) → (*) FriendGroupMember
                               └→ (*) GroupExpense (1) → (*) ExpenseSplit
```

### Key Design Decisions

1. **Account-Wallet partition model:** Wallets are "partitions" within accounts (like disk partitions). Account balance = `SUM(wallet.balance)`.
2. **Denormalized `user_id` on Wallet:** Canonical path is `account.user`, but `wallet.user_id` exists for query performance.
3. **Denormalized `account_id` on Transaction:** For account-level aggregation queries.
4. **DB triggers for balance updates:** Wallet balances are maintained by PostgreSQL triggers on transaction insert/delete, not application code.
5. **XOR constraints for group members:** `FriendGroupMember` references EITHER a `User` OR a `Contact`, enforced by DB CHECK constraint.

## Entry Points

| Entry Point | File | Purpose |
|-------------|------|---------|
| Application main | `src/main/java/com/nerfex/skywallet/SkyWalletApplication.java` | `@SpringBootApplication` bootstrap |
| Security filter chain | `src/main/java/com/nerfex/skywallet/config/SecurityConfig.java` | HTTP security rules |
| JWT filter | `src/main/java/com/nerfex/skywallet/security/JwtAuthenticationFilter.java` | Per-request auth |
| Global exception handler | `src/main/java/com/nerfex/skywallet/exception/GlobalExceptionHandler.java` | Centralized error handling |

## Design Patterns in Use

| Pattern | Implementation |
|---------|---------------|
| Layered Architecture | Controller → Service → Repository → Entity |
| Repository Pattern | Spring Data JPA interfaces |
| Builder Pattern | Lombok `@Builder` on all entities and DTOs |
| Filter Chain | `JwtAuthenticationFilter` → Spring Security filters |
| Template Method | `@PrePersist` / `@PreUpdate` lifecycle hooks on entities |
