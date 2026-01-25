# Development Guide

## 🛠️ Development Environment Setup

### Prerequisites

- **Java Development Kit (JDK) 21**

  ```bash
  # Verify Java version
  java -version
  # Should show: openjdk version "21.x.x"

  # Download from: https://adoptium.net/
  ```

- **Maven 3.9+** (via wrapper - included)

  ```bash
  # Maven wrapper is included in the project
  ./mvnw --version
  ```

- **PostgreSQL 14+**

  ```bash
  # Install PostgreSQL
  # Ubuntu/Debian
  sudo apt-get install postgresql-14

  # macOS
  brew install postgresql@14

  # Start PostgreSQL
  sudo systemctl start postgresql  # Linux
  brew services start postgresql@14  # macOS
  ```

- **IDE** (Choose one)
  - IntelliJ IDEA (Recommended)
  - Eclipse with Spring Tools
  - VS Code with Java extensions

- **Git**
  ```bash
  git --version
  ```

### Initial Setup

#### 1. Clone Repository

```bash
git clone <repository-url>
cd SkyWallet
git checkout development
```

#### 2. Database Setup

```bash
# Connect to PostgreSQL
psql -U postgres

# Create database
CREATE DATABASE skywallet_db;

# Create user (optional)
CREATE USER skywallet WITH ENCRYPTED PASSWORD 'your_password';
GRANT ALL PRIVILEGES ON DATABASE skywallet_db TO skywallet;

# Exit
\q
```

#### 3. Configure Application

Create `src/main/resources/application-dev.properties`:

```properties
# Database Configuration
spring.datasource.url=jdbc:postgresql://localhost:5432/skywallet_db
spring.datasource.username=skywallet
spring.datasource.password=your_password
spring.datasource.driver-class-name=org.postgresql.Driver

# JPA/Hibernate
spring.jpa.database=POSTGRESQL
spring.jpa.show-sql=true
spring.jpa.hibernate.ddl-auto=validate
spring.jpa.properties.hibernate.dialect=org.hibernate.dialect.PostgreSQLDialect
spring.jpa.properties.hibernate.format_sql=true

# Flyway (Database Migrations)
spring.flyway.enabled=true
spring.flyway.locations=classpath:db/migration
spring.flyway.baseline-on-migrate=true

# Logging
logging.level.root=INFO
logging.level.com.skywallet=DEBUG
logging.level.org.springframework.web=DEBUG
logging.level.org.hibernate.SQL=DEBUG
logging.level.org.hibernate.type.descriptor.sql.BasicBinder=TRACE

# Server
server.port=8080
server.error.include-message=always
server.error.include-stacktrace=on_param

# JWT Configuration (to be implemented)
jwt.secret=your-secret-key-change-in-production
jwt.expiration=86400000

# File Upload
spring.servlet.multipart.max-file-size=5MB
spring.servlet.multipart.max-request-size=5MB

# Actuator
management.endpoints.web.exposure.include=health,info,metrics
management.endpoint.health.show-details=when-authorized
```

#### 4. Build Project

```bash
# Clean and build
./mvnw clean install

# Skip tests (faster)
./mvnw clean install -DskipTests
```

#### 5. Run Application

```bash
# Using Maven
./mvnw spring-boot:run

# With specific profile
./mvnw spring-boot:run -Dspring-boot.run.profiles=dev

# Or run the JAR
java -jar target/skywallet-0.0.1-SNAPSHOT.jar
```

## 📁 Project Structure Guide

### Package Organization

```
com.skywallet
├── controller/     # REST endpoints (Presentation Layer)
├── service/        # Business logic (Service Layer)
├── repository/     # Data access (Persistence Layer)
├── model/          # Entities and enums
├── dto/            # Data Transfer Objects
├── config/         # Configuration classes
├── security/       # Security components
├── exception/      # Custom exceptions
├── validation/     # Custom validators
├── mapper/         # Entity-DTO mappers
└── util/           # Utility classes
```

### Naming Conventions

#### Classes

- **Controllers**: `{Resource}Controller.java` (e.g., `WalletController.java`)
- **Services**: `{Resource}Service.java` (e.g., `WalletService.java`)
- **Service Implementations**: `{Resource}ServiceImpl.java`
- **Repositories**: `{Entity}Repository.java` (e.g., `WalletRepository.java`)
- **Entities**: `{Entity}.java` (e.g., `Wallet.java`)
- **DTOs**:
  - Request: `Create{Entity}Request.java`, `Update{Entity}Request.java`
  - Response: `{Entity}Response.java`
- **Mappers**: `{Entity}Mapper.java`
- **Exceptions**: `{Issue}Exception.java` (e.g., `ResourceNotFoundException.java`)

#### Methods

- **CRUD Operations**:
  - Create: `create{Resource}()`, `save{Resource}()`
  - Read: `get{Resource}()`, `find{Resource}()`, `list{Resources}()`
  - Update: `update{Resource}()`, `modify{Resource}()`
  - Delete: `delete{Resource}()`, `remove{Resource}()`

- **Boolean Methods**: `is{Condition}()`, `has{Property}()`
- **Validation**: `validate{Aspect}()`
- **Calculation**: `calculate{Value}()`

#### REST Endpoints

```
GET    /api/v1/wallets              - List all wallets
GET    /api/v1/wallets/{id}         - Get specific wallet
POST   /api/v1/wallets              - Create new wallet
PUT    /api/v1/wallets/{id}         - Update wallet (full)
PATCH  /api/v1/wallets/{id}         - Update wallet (partial)
DELETE /api/v1/wallets/{id}         - Delete wallet
```

## 🏗️ Creating New Features

### Step-by-Step Guide: Adding a New Module

Let's walk through adding a "Budget" feature:

#### 1. Create Entity

```java
// src/main/java/com/skywallet/model/entity/Budget.java
@Entity
@Table(name = "budgets")
@Getter @Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Budget extends SoftDeletableEntity {

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "category_id")
    private Category category;

    @Column(nullable = false)
    private String name;

    @Column(nullable = false, precision = 15, scale = 2)
    private BigDecimal amount;

    @Column(name = "spent_amount", precision = 15, scale = 2)
    private BigDecimal spentAmount = BigDecimal.ZERO;

    @Enumerated(EnumType.STRING)
    private BudgetPeriod period;

    // ... more fields
}
```

#### 2. Create Repository

```java
// src/main/java/com/skywallet/repository/BudgetRepository.java
@Repository
public interface BudgetRepository extends JpaRepository<Budget, UUID> {

    List<Budget> findByUserId(UUID userId);

    @Query("SELECT b FROM Budget b WHERE b.userId = :userId AND b.isActive = true")
    List<Budget> findActiveBudgetsByUser(@Param("userId") UUID userId);

    Optional<Budget> findByIdAndUserId(UUID id, UUID userId);
}
```

#### 3. Create DTOs

```java
// src/main/java/com/skywallet/dto/request/budget/CreateBudgetRequest.java
@Data
@Builder
public class CreateBudgetRequest {

    @NotBlank(message = "Budget name is required")
    @Size(max = 100, message = "Name must not exceed 100 characters")
    private String name;

    @NotNull(message = "Amount is required")
    @DecimalMin(value = "0.01", message = "Amount must be greater than 0")
    private BigDecimal amount;

    private UUID categoryId;

    private UUID walletId;

    @NotNull(message = "Period is required")
    private BudgetPeriod period;

    @NotNull(message = "Start date is required")
    private LocalDate startDate;

    private LocalDate endDate;

    private Integer alertThreshold = 80;
}
```

```java
// src/main/java/com/skywallet/dto/response/BudgetResponse.java
@Data
@Builder
public class BudgetResponse {
    private UUID id;
    private String name;
    private BigDecimal amount;
    private BigDecimal spentAmount;
    private BigDecimal remainingAmount;
    private Double percentageUsed;
    private String currency;
    private BudgetPeriod period;
    private LocalDate startDate;
    private LocalDate endDate;
    private Boolean isActive;
    private CategoryResponse category;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
}
```

#### 4. Create Mapper

```java
// src/main/java/com/skywallet/mapper/BudgetMapper.java
@Component
public class BudgetMapper {

    @Autowired
    private CategoryMapper categoryMapper;

    public BudgetResponse toResponse(Budget budget) {
        if (budget == null) return null;

        BigDecimal remaining = budget.getAmount().subtract(budget.getSpentAmount());
        double percentage = budget.getAmount().compareTo(BigDecimal.ZERO) > 0
            ? budget.getSpentAmount().divide(budget.getAmount(), 4, RoundingMode.HALF_UP)
                .multiply(BigDecimal.valueOf(100)).doubleValue()
            : 0.0;

        return BudgetResponse.builder()
            .id(budget.getId())
            .name(budget.getName())
            .amount(budget.getAmount())
            .spentAmount(budget.getSpentAmount())
            .remainingAmount(remaining)
            .percentageUsed(percentage)
            .currency(budget.getCurrency())
            .period(budget.getPeriod())
            .startDate(budget.getStartDate())
            .endDate(budget.getEndDate())
            .isActive(budget.getIsActive())
            .category(budget.getCategory() != null
                ? categoryMapper.toResponse(budget.getCategory()) : null)
            .createdAt(budget.getCreatedAt())
            .updatedAt(budget.getUpdatedAt())
            .build();
    }

    public Budget toEntity(CreateBudgetRequest request, User user) {
        return Budget.builder()
            .user(user)
            .name(request.getName())
            .amount(request.getAmount())
            .spentAmount(BigDecimal.ZERO)
            .period(request.getPeriod())
            .startDate(request.getStartDate())
            .endDate(request.getEndDate())
            .alertThreshold(request.getAlertThreshold())
            .isActive(true)
            .build();
    }
}
```

#### 5. Create Service

```java
// src/main/java/com/skywallet/service/BudgetService.java
public interface BudgetService {
    BudgetResponse createBudget(UUID userId, CreateBudgetRequest request);
    BudgetResponse getBudget(UUID userId, UUID budgetId);
    List<BudgetResponse> getAllBudgets(UUID userId);
    BudgetResponse updateBudget(UUID userId, UUID budgetId, UpdateBudgetRequest request);
    void deleteBudget(UUID userId, UUID budgetId);
}
```

```java
// src/main/java/com/skywallet/service/impl/BudgetServiceImpl.java
@Service
@Transactional
@RequiredArgsConstructor
@Slf4j
public class BudgetServiceImpl implements BudgetService {

    private final BudgetRepository budgetRepository;
    private final CategoryRepository categoryRepository;
    private final BudgetMapper budgetMapper;

    @Override
    public BudgetResponse createBudget(UUID userId, CreateBudgetRequest request) {
        log.info("Creating budget for user: {}", userId);

        User user = userRepository.findById(userId)
            .orElseThrow(() -> new ResourceNotFoundException("User not found"));

        // Validate category belongs to user if provided
        if (request.getCategoryId() != null) {
            Category category = categoryRepository.findById(request.getCategoryId())
                .orElseThrow(() -> new ResourceNotFoundException("Category not found"));

            if (!category.getUserId().equals(userId) && !category.getIsSystem()) {
                throw new UnauthorizedException("Category does not belong to user");
            }
        }

        Budget budget = budgetMapper.toEntity(request, user);
        budget = budgetRepository.save(budget);

        log.info("Budget created successfully with ID: {}", budget.getId());
        return budgetMapper.toResponse(budget);
    }

    @Override
    @Transactional(readOnly = true)
    public BudgetResponse getBudget(UUID userId, UUID budgetId) {
        Budget budget = budgetRepository.findByIdAndUserId(budgetId, userId)
            .orElseThrow(() -> new ResourceNotFoundException("Budget not found"));

        return budgetMapper.toResponse(budget);
    }

    @Override
    @Transactional(readOnly = true)
    public List<BudgetResponse> getAllBudgets(UUID userId) {
        return budgetRepository.findByUserId(userId).stream()
            .map(budgetMapper::toResponse)
            .collect(Collectors.toList());
    }

    // ... other methods
}
```

#### 6. Create Controller

```java
// src/main/java/com/skywallet/controller/BudgetController.java
@RestController
@RequestMapping("/api/v1/budgets")
@RequiredArgsConstructor
@Slf4j
@Tag(name = "Budget", description = "Budget management APIs")
public class BudgetController {

    private final BudgetService budgetService;

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    @Operation(summary = "Create a new budget")
    public ApiResponse<BudgetResponse> createBudget(
            @AuthenticationPrincipal UserPrincipal currentUser,
            @Valid @RequestBody CreateBudgetRequest request) {

        log.info("Creating budget for user: {}", currentUser.getId());
        BudgetResponse response = budgetService.createBudget(currentUser.getId(), request);
        return ApiResponse.success(response, "Budget created successfully");
    }

    @GetMapping
    @Operation(summary = "Get all budgets")
    public ApiResponse<List<BudgetResponse>> getAllBudgets(
            @AuthenticationPrincipal UserPrincipal currentUser) {

        List<BudgetResponse> budgets = budgetService.getAllBudgets(currentUser.getId());
        return ApiResponse.success(budgets);
    }

    @GetMapping("/{id}")
    @Operation(summary = "Get budget by ID")
    public ApiResponse<BudgetResponse> getBudget(
            @AuthenticationPrincipal UserPrincipal currentUser,
            @PathVariable UUID id) {

        BudgetResponse response = budgetService.getBudget(currentUser.getId(), id);
        return ApiResponse.success(response);
    }

    @PutMapping("/{id}")
    @Operation(summary = "Update budget")
    public ApiResponse<BudgetResponse> updateBudget(
            @AuthenticationPrincipal UserPrincipal currentUser,
            @PathVariable UUID id,
            @Valid @RequestBody UpdateBudgetRequest request) {

        BudgetResponse response = budgetService.updateBudget(currentUser.getId(), id, request);
        return ApiResponse.success(response, "Budget updated successfully");
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @Operation(summary = "Delete budget")
    public void deleteBudget(
            @AuthenticationPrincipal UserPrincipal currentUser,
            @PathVariable UUID id) {

        budgetService.deleteBudget(currentUser.getId(), id);
    }
}
```

#### 7. Write Tests

```java
// src/test/java/com/skywallet/service/BudgetServiceTest.java
@ExtendWith(MockitoExtension.class)
class BudgetServiceTest {

    @Mock
    private BudgetRepository budgetRepository;

    @Mock
    private CategoryRepository categoryRepository;

    @Mock
    private BudgetMapper budgetMapper;

    @InjectMocks
    private BudgetServiceImpl budgetService;

    private UUID userId;
    private User user;

    @BeforeEach
    void setUp() {
        userId = UUID.randomUUID();
        user = User.builder()
            .id(userId)
            .email("test@example.com")
            .build();
    }

    @Test
    @DisplayName("Should create budget successfully")
    void shouldCreateBudgetSuccessfully() {
        // Given
        CreateBudgetRequest request = CreateBudgetRequest.builder()
            .name("Monthly Groceries")
            .amount(BigDecimal.valueOf(500))
            .period(BudgetPeriod.MONTHLY)
            .startDate(LocalDate.now())
            .build();

        Budget budget = Budget.builder()
            .id(UUID.randomUUID())
            .user(user)
            .name(request.getName())
            .amount(request.getAmount())
            .build();

        when(budgetMapper.toEntity(request, user)).thenReturn(budget);
        when(budgetRepository.save(any(Budget.class))).thenReturn(budget);
        when(budgetMapper.toResponse(budget)).thenReturn(BudgetResponse.builder()
            .id(budget.getId())
            .name(budget.getName())
            .build());

        // When
        BudgetResponse response = budgetService.createBudget(userId, request);

        // Then
        assertNotNull(response);
        assertEquals(budget.getName(), response.getName());
        verify(budgetRepository, times(1)).save(any(Budget.class));
    }

    // ... more tests
}
```

## 🧪 Testing Strategy

### Unit Tests

```bash
# Run all tests
./mvnw test

# Run specific test class
./mvnw test -Dtest=BudgetServiceTest

# Run specific test method
./mvnw test -Dtest=BudgetServiceTest#shouldCreateBudgetSuccessfully
```

### Integration Tests

```java
@SpringBootTest
@AutoConfigureMockMvc
@Transactional
class BudgetControllerIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Test
    void shouldCreateBudget() throws Exception {
        CreateBudgetRequest request = CreateBudgetRequest.builder()
            .name("Test Budget")
            .amount(BigDecimal.valueOf(1000))
            .period(BudgetPeriod.MONTHLY)
            .startDate(LocalDate.now())
            .build();

        mockMvc.perform(post("/api/v1/budgets")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(request)))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.data.name").value("Test Budget"));
    }
}
```

### Test Coverage

```bash
# Generate coverage report
./mvnw test jacoco:report

# View report at: target/site/jacoco/index.html
```

## 🔧 Common Development Tasks

### Adding Dependencies

Edit `pom.xml`:

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-mail</artifactId>
</dependency>
```

Then rebuild:

```bash
./mvnw clean install
```

### Database Migrations

Create new migration file:

```sql
-- src/main/resources/db/migration/V7__Add_Budget_Notifications.sql
ALTER TABLE budgets ADD COLUMN notification_enabled BOOLEAN DEFAULT true;
CREATE INDEX idx_budgets_notification ON budgets(notification_enabled);
```

Flyway will automatically apply it on next startup.

### Lombok Usage

```java
@Data                    // Generates getters, setters, toString, equals, hashCode
@Builder                 // Builder pattern
@NoArgsConstructor      // Default constructor
@AllArgsConstructor     // Constructor with all fields
@RequiredArgsConstructor // Constructor for @NonNull and final fields
@Slf4j                  // Logger instance
```

### Exception Handling

```java
@RestControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(ResourceNotFoundException.class)
    public ResponseEntity<ErrorResponse> handleResourceNotFound(
            ResourceNotFoundException ex) {
        ErrorResponse error = ErrorResponse.builder()
            .timestamp(LocalDateTime.now())
            .message(ex.getMessage())
            .status(HttpStatus.NOT_FOUND.value())
            .build();
        return ResponseEntity.status(HttpStatus.NOT_FOUND).body(error);
    }
}
```

## 🐛 Debugging

### IntelliJ IDEA

1. Set breakpoints by clicking left gutter
2. Click Debug button or press Shift+F9
3. Use Debug panel to inspect variables

### Logging

```java
@Slf4j
public class MyService {
    public void myMethod() {
        log.debug("Debug message");
        log.info("Info message");
        log.warn("Warning message");
        log.error("Error message", exception);
    }
}
```

### Actuator Endpoints

```bash
# Health check
curl http://localhost:8080/actuator/health

# Application metrics
curl http://localhost:8080/actuator/metrics

# Specific metric
curl http://localhost:8080/actuator/metrics/jvm.memory.used
```

## 📝 Code Quality

### Checkstyle (Future)

```bash
./mvnw checkstyle:check
```

### SonarQube (Future)

```bash
./mvnw sonar:sonar
```

## 🚀 Build & Deploy

### Build Production JAR

```bash
./mvnw clean package -Pproduction
```

### Run with Profile

```bash
# Development
java -jar -Dspring.profiles.active=dev target/skywallet-0.0.1-SNAPSHOT.jar

# Production
java -jar -Dspring.profiles.active=prod target/skywallet-0.0.1-SNAPSHOT.jar
```

### Docker Build (Future)

```bash
./mvnw spring-boot:build-image
docker run -p 8080:8080 skywallet:0.0.1-SNAPSHOT
```

## 🔍 Troubleshooting

### Port Already in Use

```bash
# Find process using port 8080
lsof -i :8080

# Kill the process
kill -9 <PID>
```

### Database Connection Issues

1. Check PostgreSQL is running
2. Verify credentials in application.properties
3. Ensure database exists
4. Check firewall settings

### Build Failures

```bash
# Clean and rebuild
./mvnw clean install -U

# Clear local Maven repository
rm -rf ~/.m2/repository
```

---

**Tip:** Use Spring DevTools for automatic restart during development. Add to pom.xml:

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-devtools</artifactId>
    <scope>runtime</scope>
    <optional>true</optional>
</dependency>
```
