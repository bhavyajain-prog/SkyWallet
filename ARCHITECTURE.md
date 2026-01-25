# SkyWallet Architecture Documentation

## 📐 Overview

SkyWallet follows a **Layered Architecture** pattern built on Spring Boot, promoting separation of concerns, testability, and maintainability. This document describes the system design, package structure, and architectural decisions.

## 🏛️ High-Level Architecture

```
┌────────────────────────────────────────────────────────────┐
│                    Client Applications                     │
│         (Web Browser, Mobile App, Desktop App)             │
└───────────────────────┬────────────────────────────────────┘
                        │ HTTPS/REST
                        ▼
┌────────────────────────────────────────────────────────────┐
│                   API Gateway Layer                        │
│                  (Future: Spring Cloud Gateway)            │
└───────────────────────┬────────────────────────────────────┘
                        │
                        ▼
┌────────────────────────────────────────────────────────────┐
│                 SkyWallet Spring Boot App                  │
│  ┌──────────────────────────────────────────────────────┐  │
│  │         Controller Layer (REST Endpoints)            │  │
│  │    @RestController + @RequestMapping                 │  │
│  │    - Input validation (@Valid)                       │  │
│  │    - Request/Response DTOs                           │  │
│  │    - Exception handling                              │  │
│  └────────────────┬─────────────────────────────────────┘  │
│                   │                                        │
│  ┌────────────────▼─────────────────────────────────────┐  │
│  │             Service Layer                            │  │
│  │    @Service - Business Logic                         │  │
│  │    - Transaction management (@Transactional)         │  │
│  │    - Business rules validation                       │  │
│  │    - Cross-entity operations                         │  │
│  └────────────────┬─────────────────────────────────────┘  │
│                   │                                        │
│  ┌────────────────▼─────────────────────────────────────┐  │
│  │          Repository Layer                            │  │
│  │    @Repository - Data Access                         │  │
│  │    - Spring Data JPA                                 │  │
│  │    - Custom queries (@Query)                         │  │
│  │    - Specifications for dynamic queries              │  │
│  └────────────────┬─────────────────────────────────────┘  │
│                   │                                        │
│  ┌────────────────▼─────────────────────────────────────┐  │
│  │              Entity Layer                            │  │
│  │    @Entity - Domain Models                           │  │
│  │    - JPA annotations                                 │  │
│  │    - Relationships (OneToMany, ManyToOne, etc.)      │  │
│  │    - Lifecycle callbacks                             │  │
│  └──────────────────────────────────────────────────────┘  │
└────────────────────────┬───────────────────────────────────┘
                         │ JDBC
                         ▼
┌────────────────────────────────────────────────────────────┐
│              PostgreSQL Database                           │
│  - Tables, Indexes, Constraints                            │
│  - Triggers for balance updates                            │
│  - Flyway migrations                                       │
└────────────────────────────────────────────────────────────┘

        External Services (Future Integration)
        ┌──────────────┬──────────────┬──────────────┐
        ▼              ▼              ▼              ▼
    ┌────────┐   ┌────────┐   ┌────────┐   ┌────────┐
    │  S3/   │   │  Email │   │  OCR   │   │ Redis  │
    │ Cloud  │   │ Service│   │ Service│   │ Cache  │
    │Storage │   │        │   │        │   │        │
    └────────┘   └────────┘   └────────┘   └────────┘
```

## 📦 Package Structure

```
com.skywallet
│
├── SkyWalletApplication.java           # Main application entry point
│
├── config/                             # Configuration classes
│   ├── SecurityConfig.java            # Spring Security configuration
│   ├── JwtConfig.java                 # JWT token configuration
│   ├── DatabaseConfig.java            # DataSource and JPA config
│   ├── WebConfig.java                 # CORS, interceptors
│   ├── OpenApiConfig.java             # Swagger/OpenAPI setup
│   └── AsyncConfig.java               # Async processing config
│
├── controller/                         # REST API endpoints
│   ├── AuthController.java            # /api/v1/auth/*
│   ├── UserController.java            # /api/v1/users/*
│   ├── WalletController.java          # /api/v1/wallets/*
│   ├── TransactionController.java     # /api/v1/transactions/*
│   ├── CategoryController.java        # /api/v1/categories/*
│   ├── BudgetController.java          # /api/v1/budgets/*
│   ├── AnalyticsController.java       # /api/v1/analytics/*
│   ├── NotificationController.java    # /api/v1/notifications/*
│   └── ReceiptController.java         # /api/v1/receipts/*
│
├── service/                            # Business logic
│   ├── AuthService.java               # Authentication logic
│   ├── UserService.java               # User management
│   ├── WalletService.java             # Wallet operations
│   ├── TransactionService.java        # Transaction processing
│   ├── CategoryService.java           # Category management
│   ├── BudgetService.java             # Budget tracking
│   ├── RecurringTransactionService.java
│   ├── AnalyticsService.java          # Reports and insights
│   ├── NotificationService.java       # Notification dispatch
│   └── ReceiptService.java            # Receipt & OCR handling
│
├── repository/                         # Data access layer
│   ├── UserRepository.java            # extends JpaRepository<User, UUID>
│   ├── WalletRepository.java
│   ├── TransactionRepository.java
│   ├── CategoryRepository.java
│   ├── BudgetRepository.java
│   ├── TagRepository.java
│   ├── NotificationRepository.java
│   └── ReceiptRepository.java
│
├── model/                              # Entity models
│   ├── entity/                        # JPA entities
│   │   ├── BaseEntity.java           # Base class with id, timestamps
│   │   ├── SoftDeletableEntity.java  # Adds deletedAt
│   │   ├── User.java
│   │   ├── UserSession.java
│   │   ├── Wallet.java
│   │   ├── WalletMember.java
│   │   ├── Transaction.java
│   │   ├── RecurringTransaction.java
│   │   ├── Category.java
│   │   ├── Tag.java
│   │   ├── Budget.java
│   │   ├── Receipt.java
│   │   ├── Notification.java
│   │   └── NotificationPreference.java
│   │
│   └── enums/                         # Enum types
│       ├── UserRole.java             # USER, ADMIN, SUPER_ADMIN
│       ├── UserStatus.java           # ACTIVE, INACTIVE, etc.
│       ├── WalletType.java           # PERSONAL, SHARED, etc.
│       ├── TransactionType.java      # INCOME, EXPENSE, TRANSFER
│       ├── TransactionStatus.java    # PENDING, COMPLETED, etc.
│       ├── RecurrenceFrequency.java  # DAILY, WEEKLY, MONTHLY, etc.
│       ├── BudgetPeriod.java         # DAILY, WEEKLY, MONTHLY, etc.
│       ├── NotificationType.java     # ALERT, REMINDER, INFO, etc.
│       └── NotificationStatus.java   # UNREAD, READ, ARCHIVED
│
├── dto/                                # Data Transfer Objects
│   ├── request/                       # Request DTOs
│   │   ├── auth/
│   │   │   ├── LoginRequest.java
│   │   │   ├── RegisterRequest.java
│   │   │   └── RefreshTokenRequest.java
│   │   ├── user/
│   │   │   ├── CreateUserRequest.java
│   │   │   └── UpdateUserRequest.java
│   │   ├── wallet/
│   │   │   ├── CreateWalletRequest.java
│   │   │   └── UpdateWalletRequest.java
│   │   ├── transaction/
│   │   │   ├── CreateTransactionRequest.java
│   │   │   └── UpdateTransactionRequest.java
│   │   └── budget/
│   │       ├── CreateBudgetRequest.java
│   │       └── UpdateBudgetRequest.java
│   │
│   └── response/                      # Response DTOs
│       ├── ApiResponse.java          # Generic wrapper
│       ├── ErrorResponse.java        # Error format
│       ├── PageResponse.java         # Paginated data
│       ├── AuthResponse.java         # JWT tokens
│       ├── UserResponse.java
│       ├── WalletResponse.java
│       ├── TransactionResponse.java
│       ├── BudgetResponse.java
│       └── AnalyticsResponse.java
│
├── security/                           # Security components
│   ├── JwtTokenProvider.java         # JWT generation & validation
│   ├── JwtAuthenticationFilter.java  # Filter for JWT validation
│   ├── CustomUserDetailsService.java # Load user for authentication
│   ├── SecurityUtils.java            # Security helper methods
│   └── PasswordEncoder.java          # Password hashing
│
├── exception/                          # Exception handling
│   ├── GlobalExceptionHandler.java   # @ControllerAdvice
│   ├── ResourceNotFoundException.java
│   ├── UnauthorizedException.java
│   ├── BadRequestException.java
│   ├── ConflictException.java
│   └── InsufficientFundsException.java
│
├── validation/                         # Custom validators
│   ├── ValidCurrency.java            # Currency code validator
│   ├── ValidTransactionType.java     # Transaction type validator
│   └── ValidDateRange.java           # Date range validator
│
├── mapper/                             # Object mapping
│   ├── UserMapper.java               # Entity <-> DTO
│   ├── WalletMapper.java
│   ├── TransactionMapper.java
│   └── BudgetMapper.java
│
└── util/                               # Utility classes
    ├── DateUtils.java                # Date manipulation
    ├── CurrencyUtils.java            # Currency operations
    ├── CalculationUtils.java         # Financial calculations
    └── ValidationUtils.java          # Common validations
```

## 🔄 Request Flow

### Example: Creating a Transaction

```
1. Client Request
   POST /api/v1/transactions
   Authorization: Bearer <jwt_token>
   Body: CreateTransactionRequest

2. JwtAuthenticationFilter
   ├─ Validate JWT token
   ├─ Extract user info
   └─ Set SecurityContext

3. TransactionController.createTransaction()
   ├─ @Valid - Validate request DTO
   ├─ Extract authenticated user
   └─ Call TransactionService

4. TransactionService.createTransaction()
   ├─ Verify wallet ownership
   ├─ Check wallet balance (for expenses)
   ├─ Apply business rules
   ├─ Create transaction entity
   ├─ Update wallet balance
   ├─ Update budget spent amount
   ├─ @Transactional - Save changes
   └─ Send notification (async)

5. TransactionRepository.save()
   ├─ JPA persist entity
   └─ Database triggers execute

6. Response Transformation
   ├─ Entity → DTO mapping
   ├─ Wrap in ApiResponse
   └─ Return HTTP 201 Created
```

## 🔐 Security Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     Security Filter Chain                   │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  1. CorsFilter                                              │
│     └─ Allow configured origins                             │
│                                                             │
│  2. JwtAuthenticationFilter (Custom)                        │
│     ├─ Extract JWT from Authorization header                │
│     ├─ Validate token signature & expiration                │
│     ├─ Load user details                                    │
│     └─ Set SecurityContextHolder                            │
│                                                             │
│  3. UsernamePasswordAuthenticationFilter (login only)       │
│     └─ Handle /api/v1/auth/login                            │
│                                                             │
│  4. AuthorizationFilter                                     │
│     ├─ Check user roles (ADMIN, USER)                       │
│     ├─ Verify resource ownership                            │
│     └─ Allow/Deny access                                    │
│                                                             │
│  5. ExceptionTranslationFilter                              │
│     └─ Handle security exceptions                           │
│                                                             │
└─────────────────────────────────────────────────────────────┘

Public Endpoints (No Auth Required):
  - POST /api/v1/auth/register
  - POST /api/v1/auth/login
  - GET  /actuator/health
  - GET  /swagger-ui/**
  - GET  /v3/api-docs/**

Protected Endpoints (Require JWT):
  - All other /api/v1/** endpoints

Role-Based Access:
  - ADMIN: Full access to all resources
  - USER: Access to own resources only
```

## 💾 Data Layer Design

### Entity Relationships Diagram (Textual)

```
User (1) ──────────── (*) Wallet
  │                         │
  │                         │
  ├─── (*) Category         ├─── (*) Transaction
  │                         │
  ├─── (*) Tag              ├─── (*) Budget
  │                         │
  ├─── (*) UserSession      └─── (*) WalletMember
  │
  ├─── (*) Notification
  │
  ├─── (1) NotificationPreference
  │
  └─── (*) Receipt

Transaction (*) ────── (*) Tag (Many-to-Many)
Transaction (1) ────── (1) Receipt (Optional)
Transaction (*) ────── (1) Category
Transaction (*) ────── (1) Wallet

Budget (*) ────── (1) Category (Optional)
Budget (*) ────── (1) Wallet (Optional)
Budget (*) ────── (1) User

RecurringTransaction (*) ────── (1) User
RecurringTransaction (*) ────── (1) Wallet
RecurringTransaction (*) ────── (1) Category (Optional)
```

### Repository Pattern

```java
// Example: TransactionRepository
@Repository
public interface TransactionRepository extends JpaRepository<Transaction, UUID> {

    // Spring Data JPA method query
    List<Transaction> findByUserIdAndWalletId(UUID userId, UUID walletId);

    // Custom JPQL query
    @Query("SELECT t FROM Transaction t WHERE t.userId = :userId " +
           "AND t.transactionDate BETWEEN :startDate AND :endDate " +
           "ORDER BY t.transactionDate DESC")
    List<Transaction> findTransactionsByDateRange(
        @Param("userId") UUID userId,
        @Param("startDate") LocalDateTime startDate,
        @Param("endDate") LocalDateTime endDate
    );

    // Native query for complex operations
    @Query(value = "SELECT category_id, SUM(amount) as total " +
                   "FROM transactions WHERE user_id = :userId " +
                   "AND type = 'EXPENSE' GROUP BY category_id",
           nativeQuery = true)
    List<Object[]> getExpenseByCategory(@Param("userId") UUID userId);

    // Specification for dynamic queries
    Page<Transaction> findAll(Specification<Transaction> spec, Pageable pageable);
}
```

## 🔄 Transaction Management

### Database Transaction Strategy

```java
@Service
@Transactional // Class-level: All methods are transactional
public class WalletService {

    // Read-only transaction (optimization)
    @Transactional(readOnly = true)
    public WalletResponse getWallet(UUID walletId) {
        // Read operation
    }

    // Write transaction with custom settings
    @Transactional(
        propagation = Propagation.REQUIRED,
        isolation = Isolation.READ_COMMITTED,
        rollbackFor = Exception.class
    )
    public TransactionResponse transferFunds(
        UUID fromWalletId,
        UUID toWalletId,
        BigDecimal amount
    ) {
        // 1. Deduct from source wallet
        // 2. Add to destination wallet
        // 3. Create transaction record
        // All or nothing - automatic rollback on exception
    }
}
```

## 🚀 Performance Considerations

### 1. Database Indexing Strategy

- Index on foreign keys (user_id, wallet_id, category_id)
- Composite indexes for common queries
- Covering indexes for read-heavy operations

### 2. Caching Layers (Future)

```
┌──────────────────────────────────────────┐
│  L1: JPA Second-Level Cache (Hibernate)  │
│  - Entity caching                        │
│  - Query result caching                  │
└──────────────────────────────────────────┘
                    ↓
┌──────────────────────────────────────────┐
│  L2: Application Cache (Caffeine)        │
│  - User preferences                      │
│  - System categories                     │
│  - Budget limits                         │
└──────────────────────────────────────────┘
                    ↓
┌──────────────────────────────────────────┐
│  L3: Distributed Cache (Redis)           │
│  - Session data                          │
│  - JWT blacklist                         │
│  - Rate limiting counters                │
└──────────────────────────────────────────┘
```

### 3. Query Optimization

- Use pagination for list endpoints
- Fetch joins for N+1 prevention
- DTOs for read-only queries
- Database connection pooling (HikariCP)

## 📊 Monitoring & Observability

### Spring Boot Actuator Endpoints

```
/actuator/health        - Application health status
/actuator/metrics       - Application metrics
/actuator/info          - Application information
/actuator/env           - Environment properties
/actuator/loggers       - Log level configuration
```

### Logging Strategy

```java
// Structured logging with MDC (Mapped Diagnostic Context)
import org.slf4j.MDC;

@Service
public class TransactionService {
    private static final Logger log = LoggerFactory.getLogger(TransactionService.class);

    public void processTransaction(UUID userId, TransactionRequest request) {
        MDC.put("userId", userId.toString());
        MDC.put("transactionType", request.getType().toString());

        try {
            log.info("Processing transaction");
            // Business logic
            log.info("Transaction completed successfully");
        } catch (Exception e) {
            log.error("Transaction failed", e);
            throw e;
        } finally {
            MDC.clear();
        }
    }
}
```

## 🧪 Testing Architecture

```
┌─────────────────────────────────────────────────────┐
│              Testing Pyramid                        │
├─────────────────────────────────────────────────────┤
│                                                     │
│         E2E Tests (5%)                              │
│    @SpringBootTest + TestRestTemplate               │
│    - Full application context                       │
│    - Real HTTP calls                                │
│    - Database integration                           │
│                                                     │
├─────────────────────────────────────────────────────┤
│                                                     │
│      Integration Tests (15%)                        │
│    @DataJpaTest, @WebMvcTest                        │
│    - Repository layer tests                         │
│    - Controller layer tests (MockMvc)               │
│    - Service integration tests                      │
│                                                     │
├─────────────────────────────────────────────────────┤
│                                                     │
│          Unit Tests (80%)                           │
│    @Mock, @InjectMocks (Mockito)                    │
│    - Service logic tests                            │
│    - Utility method tests                           │
│    - Validation tests                               │
│    - Fast execution                                 │
│                                                     │
└─────────────────────────────────────────────────────┘
```

## 🔮 Future Enhancements

### Microservices Migration Path

```
Current: Monolithic Application
    ↓
Phase 1: Extract Background Jobs
    ├─ Notification Service
    └─ Receipt OCR Service
    ↓
Phase 2: Extract Heavy Operations
    ├─ Analytics Service
    └─ Report Generation Service
    ↓
Phase 3: Core Domain Services
    ├─ User Service
    ├─ Wallet Service
    └─ Transaction Service
```

### Event-Driven Architecture (Future)

```
┌──────────────┐      Event       ┌──────────────┐
│ Transaction  │  ────────────>   │   Message    │
│   Service    │                  │    Broker    │
└──────────────┘                  │  (RabbitMQ/  │
                                  │    Kafka)    │
                                  └──────┬───────┘
                                         │
                    ┌────────────────────┼────────────────────┐
                    │                    │                    │
                    ▼                    ▼                    ▼
            ┌──────────────┐    ┌──────────────┐    ┌──────────────┐
            │ Notification │    │   Budget     │    │  Analytics   │
            │   Service    │    │   Service    │    │   Service    │
            └──────────────┘    └──────────────┘    └──────────────┘
```

## 📚 Design Patterns Used

1. **Layered Architecture** - Separation of concerns
2. **Repository Pattern** - Data access abstraction
3. **DTO Pattern** - API contract decoupling
4. **Dependency Injection** - Loose coupling via Spring
5. **Builder Pattern** - Complex object construction
6. **Strategy Pattern** - Payment method handling (future)
7. **Factory Pattern** - Notification creation
8. **Observer Pattern** - Event listeners (Spring Events)

## 🎯 Architectural Principles

1. **SOLID Principles**
   - Single Responsibility
   - Open/Closed
   - Liskov Substitution
   - Interface Segregation
   - Dependency Inversion

2. **12-Factor App** (for cloud deployment)
   - Codebase in version control
   - Dependencies explicitly declared
   - Config in environment
   - Backing services as attached resources
   - Stateless processes

3. **Domain-Driven Design** (Light)
   - Clear bounded contexts
   - Rich domain models
   - Ubiquitous language

---

**Note:** This architecture is designed to evolve. Start simple with a monolith, then extract services as needed based on actual requirements and scale.
