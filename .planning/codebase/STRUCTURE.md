# Project Structure

## Root Directory

```
SkyWallet/
├── .agent/                        # GSD agent configuration
├── .git/                          # Git repository
├── .gitignore                     # Git ignore rules
├── .idea/                         # IntelliJ IDEA project files
├── .mvn/                          # Maven wrapper support files
├── .vscode/                       # VS Code settings
├── .planning/                     # GSD planning documents
│   └── codebase/                  # ← These codebase map documents
├── pom.xml                        # Maven project descriptor (dependencies, plugins)
├── mvnw / mvnw.cmd                # Maven wrapper scripts (Linux/Windows)
├── skywallet.iml                  # IntelliJ module file
├── API_STANDARDS.md               # REST API design conventions
├── ARCHITECTURE.md                # System architecture documentation
├── DATABASE_DESIGN.md             # Schema design & entity documentation
├── DEVELOPMENT_GUIDE.md           # Developer onboarding guide
├── FEATURES.md                    # Feature roadmap & implementation status
├── README.md                      # Project overview
├── src/                           # Source code
│   ├── main/                      # Production source
│   └── test/                      # Test source (mostly empty)
└── target/                        # Build output (Git-ignored)
```

## Source Code Layout

```
src/main/java/com/nerfex/skywallet/
├── SkyWalletApplication.java          # Spring Boot entry point
│
├── config/                            # Spring configuration beans
│   └── SecurityConfig.java            # Security filter chain, BCrypt, AuthManager
│
├── controller/                        # REST API endpoints
│   ├── AuthController.java            # /api/v1/auth (login, register, password, me)
│   └── UserController.java            # /api/v1/users (lookup, search, register)
│
├── dto/                               # Data Transfer Objects (flat package)
│   ├── AuthResponse.java              # JWT token response
│   ├── ForgotPasswordRequest.java     # Forgot password input
│   ├── LoginRequest.java              # Login input (identifier + password)
│   ├── RefreshTokenRequest.java       # Refresh token input
│   ├── ResetPasswordRequest.java      # Reset password input (token + new password)
│   ├── TransferRequestDTO.java        # Fund transfer input
│   ├── UserProfileResponse.java       # User profile output (with total balance)
│   └── UserRegistrationDTO.java       # Registration input (validated)
│
├── exception/                         # Custom exception classes
│   ├── GlobalExceptionHandler.java    # @RestControllerAdvice — centralized error handling
│   └── ResourceNotFoundException.java # 404 exception
│
├── model/                             # JPA entities
│   ├── User.java                      # User entity (accounts, wallets, categories, contacts)
│   ├── Account.java                   # Financial container (→ wallets)
│   ├── Wallet.java                    # Partition of account (balance, allocation)
│   ├── Transaction.java               # Income/expense/transfer record
│   ├── Category.java                  # Transaction categorization (hierarchical)
│   ├── Budget.java                    # Budget tracking (period-based)
│   ├── Contact.java                   # Address book entry (→ ledger)
│   ├── LedgerEntry.java              # Debt/credit record
│   ├── FriendGroup.java              # Splitwise-style group
│   ├── FriendGroupMember.java        # Group member (user XOR contact)
│   ├── GroupExpense.java             # Shared expense
│   ├── ExpenseSplit.java             # Per-member expense share
│   └── enums/                         # Enum types
│       ├── AllocationMode.java        # HARD, SOFT
│       ├── BudgetPeriod.java          # DAILY, WEEKLY, MONTHLY, YEARLY
│       ├── GroupMemberRole.java       # ADMIN, MEMBER
│       ├── LedgerEntryType.java       # DEBT, CREDIT
│       ├── SplitStrategy.java         # EQUAL, EXACT, PERCENTAGE
│       └── TransactionType.java       # INCOME, EXPENSE, TRANSFER
│
├── repository/                        # Spring Data JPA interfaces
│   ├── UserRepository.java           # findByEmail, findByUsername, findByResetToken
│   ├── AccountRepository.java
│   ├── WalletRepository.java
│   ├── CategoryRepository.java
│   ├── TransactionRepository.java
│   ├── BudgetRepository.java
│   ├── ContactRepository.java
│   ├── LedgerEntryRepository.java
│   ├── FriendGroupRepository.java
│   ├── FriendGroupMemberRepository.java
│   ├── GroupExpenseRepository.java
│   └── ExpenseSplitRepository.java
│
├── security/                          # Security infrastructure
│   ├── JwtTokenProvider.java          # Token creation, validation, claims extraction
│   ├── JwtAuthenticationFilter.java   # OncePerRequestFilter — Bearer token → SecurityContext
│   └── CustomUserDetailsService.java  # UserDetailsService for Spring auth manager
│
└── service/                           # Business logic
    ├── AuthService.java               # Login, refresh, password reset, user profile
    └── UserService.java               # Registration, user lookup
```

## Resources Layout

```
src/main/resources/
├── application.properties             # Shared config (JWT, server)
├── application.properties.example     # Template for shared config
├── application-dev.properties         # Dev profile (H2, verbose logging)
├── application-dev.properties.example # Template for dev config
├── application-prod.properties        # Prod profile (PostgreSQL, HikariCP)
├── application-prod.properties.example# Template for prod config
└── db/
    └── migration/                     # Flyway SQL migrations (V1–V16)
        ├── V1__Create_Users_Table.sql
        ├── V2__Create_Accounts_Table.sql
        ├── V3__Create_Wallets_Table.sql
        ├── V4__Create_Categories_Table.sql
        ├── V5__Create_Transactions_Table.sql
        ├── V6__Create_Budgets_Table.sql
        ├── V7__Create_Contacts_Table.sql
        ├── V8__Create_Ledger_Entries_Table.sql
        ├── V9__Create_Friend_Groups_Table.sql
        ├── V10__Create_Friend_Group_Members_Table.sql
        ├── V11__Create_Group_Expenses_Table.sql
        ├── V12__Create_Expense_Splits_And_FKs.sql
        ├── V13__Add_Triggers.sql
        ├── V14__Insert_System_Categories.sql
        ├── V15__Add_Username_Phone_To_Users.sql
        └── V16__Add_Reset_Token_To_Users.sql
```

## Test Layout

```
src/test/java/com/
└── (empty — no test files exist yet)
```

## Key Locations

| What | Path |
|------|------|
| Entry point | `src/main/java/com/nerfex/skywallet/SkyWalletApplication.java` |
| Build config | `pom.xml` |
| Shared properties | `src/main/resources/application.properties` |
| Dev properties | `src/main/resources/application-dev.properties` |
| Prod properties | `src/main/resources/application-prod.properties` |
| Flyway migrations | `src/main/resources/db/migration/` |
| Security config | `src/main/java/com/nerfex/skywallet/config/SecurityConfig.java` |
| Error handling | `src/main/java/com/nerfex/skywallet/exception/GlobalExceptionHandler.java` |
| Domain models | `src/main/java/com/nerfex/skywallet/model/` |
| Repositories | `src/main/java/com/nerfex/skywallet/repository/` |

## Naming Conventions

| Type | Pattern | Example |
|------|---------|---------|
| Entity | `{Name}.java` | `Wallet.java`, `LedgerEntry.java` |
| Repository | `{Entity}Repository.java` | `WalletRepository.java` |
| Service | `{Domain}Service.java` | `AuthService.java`, `UserService.java` |
| Controller | `{Domain}Controller.java` | `AuthController.java` |
| DTO (Request) | `{Name}Request.java` or `{Name}DTO.java` | `LoginRequest.java`, `UserRegistrationDTO.java` |
| DTO (Response) | `{Name}Response.java` | `AuthResponse.java`, `UserProfileResponse.java` |
| Enum | `{Name}.java` in `model/enums/` | `TransactionType.java`, `AllocationMode.java` |
| Exception | `{Description}Exception.java` | `ResourceNotFoundException.java` |
| Config | `{Feature}Config.java` | `SecurityConfig.java` |

## File Counts

| Category | Count |
|----------|-------|
| Java source files | ~40 |
| Entities | 12 |
| Enums | 6 |
| Repositories | 12 |
| Services | 2 (implemented) |
| Controllers | 2 (implemented) |
| DTOs | 8 |
| Config classes | 1 |
| Security classes | 3 |
| Exception classes | 2 |
| Migrations | 16 |
| Documentation files | 5 (.md at root) |
