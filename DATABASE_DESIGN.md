# Database Design Documentation

## 📊 Overview

SkyWallet uses **PostgreSQL** as its primary database, chosen for its robustness, ACID compliance, and excellent support for financial data. This document details the complete database schema, entity relationships, and implementation strategy.

## 🗄️ Database Technology Stack

- **PostgreSQL 14+** - Primary relational database
- **Spring Data JPA** - ORM and data access
- **Hibernate** - JPA implementation
- **Flyway** - Database migration management
- **HikariCP** - Connection pooling

## 📐 Entity Relationship Diagram

### Core Domain Model (Textual ERD)

```
┌──────────────────────────────────────────────────────────────────────────────┐
│                         USER MANAGEMENT                                      │
├──────────────────────────────────────────────────────────────────────────────┤
│                                                                              │
│   ┌─────────────┐                    ┌──────────────────┐                    │
│   │    USER     │ 1                  │  USER_SESSION    │                    │
│   ├─────────────┤───────────────────*├──────────────────┤                    │
│   │ id (PK)     │                    │ id (PK)          │                    │
│   │ email (UQ)  │                    │ user_id (FK)     │                    │
│   │ password    │                    │ refresh_token    │                    │
│   │ first_name  │                    │ device_info      │                    │
│   │ last_name   │                    │ expires_at       │                    │
│   │ role        │                    │ created_at       │                    │
│   │ status      │                    └──────────────────┘                    │
│   │ timezone    │                                                            │
│   │ currency    │         ┌────────────────────────────┐                     │
│   │ created_at  │ 1       │ NOTIFICATION_PREFERENCE    │                     │
│   │ updated_at  │─────────├────────────────────────────┤                     │
│   │ deleted_at  │         │ id (PK)                    │                     │
│   └──────┬──────┘         │ user_id (FK, UQ)           │                     │
│          │                │ email_enabled              │                     │
│          │                │ push_enabled               │                     │
│          │                │ budget_alerts              │                     │
│          │                │ bill_reminders             │                     │
│          │                └────────────────────────────┘                     │
│          │                                                                   │
└──────────┼───────────────────────────────────────────────────────────────────┘
           │
           │
┌──────────┼──────────────────────────────────────────────────────────────────┐
│          │                WALLET & TRANSACTION DOMAIN                       │
├──────────┼──────────────────────────────────────────────────────────────────┤
│          │                                                                  │
│          │  ┌──────────────┐                  ┌───────────────────┐         │
│          └─*│   WALLET     │ 1                │  WALLET_MEMBER    │         │
│             ├──────────────┤─────────────────*├───────────────────┤         │
│             │ id (PK)      │                  │ id (PK)           │         │
│             │ user_id (FK) │                  │ wallet_id (FK)    │         │
│             │ name         │                  │ user_id (FK)      │         │
│             │ type         │                  │ role              │         │
│             │ currency     │                  │ permissions       │         │
│             │ balance      │                  │ invited_at        │         │
│             │ is_default   │                  │ accepted_at       │         │
│             │ is_archived  │                  └───────────────────┘         │
│             │ created_at   │                                                │
│             │ updated_at   │                                                │
│             └──────┬───────┘                                                │
│                    │                                                        │
│                    │                                                        │
│                    ├─────────*│  TRANSACTION    │                          │
│                    │          ├─────────────────┤                          │
│                    │          │ id (PK)         │                          │
│                    │          │ user_id (FK)    │───┐                      │
│                    │          │ wallet_id (FK)  │   │                      │
│                    │          │ category_id (FK)│   │                      │
│                    │          │ type            │   │                      │
│                    │ 1        ┌─────────────────┐                          │
│                    │          │ status          │   │                      │
│                    │          │ amount          │   │                      │
│                    │          │ currency        │   │                      │
│                    │          │ description     │   │                      │
│                    │          │ transaction_date│   │                      │
│                    │          │ is_recurring    │   │                      │
│                    │          │ location        │   │                      │
│                    │          │ created_at      │   │                      │
│                    │          │ updated_at      │   │                      │
│                    │          │ deleted_at      │   │                      │
│                    │          └────────┬────────┘   │                      │
│                    │                   │            │                      │
│                    │                   │ *          │ *                    │
│                    │                   │            │                      │
│                    │          ┌────────┴────────┐   │   ┌────────────┐    │
│                    │          │ TRANSACTION_TAG │   │   │    TAG     │    │
│                    │          ├─────────────────┤   └──*├────────────┤    │
│                    │          │ transaction_id  │       │ id (PK)    │    │
│                    │          │ tag_id (FK)     │───────│ user_id(FK)│    │
│                    │          │ created_at      │       │ name       │    │
│                    │          └─────────────────┘       │ color      │    │
│                    │                                    │ created_at │    │
│                    │                                    └────────────┘    │
│                    │ 1                                                    │
│                    ├─────────*┌──────────────────────┐                    │
│                    │          │ RECURRING_TRANSACTION│                    │
│                    │          ├──────────────────────┤                    │
│                    │          │ id (PK)              │                    │
│                    │          │ user_id (FK)         │                    │
│                    │          │ wallet_id (FK)       │                    │
│                    │          │ category_id (FK)     │                    │
│                    │          │ type                 │                    │
│                    │          │ amount               │                    │
│                    │          │ frequency            │                    │
│                    │          │ start_date           │                    │
│                    │          │ end_date             │                    │
│                    │          │ next_occurrence_date │                    │
│                    │          │ is_active            │                    │
│                    │          └──────────────────────┘                    │
│                    │                                                      │
└────────────────────┼──────────────────────────────────────────────────────┘
                     │
                     │
┌────────────────────┼──────────────────────────────────────────────────────┐
│                    │         CATEGORIZATION & BUDGETS                      │
├────────────────────┼──────────────────────────────────────────────────────┤
│                    │                                                       │
│                    │  ┌──────────────┐                                    │
│                    └─*│  CATEGORY    │                                    │
│                       ├──────────────┤                                    │
│                       │ id (PK)      │                                    │
│                       │ user_id (FK) │ (nullable for system categories)  │
│                       │ name         │                                    │
│                       │ icon         │                                    │
│                       │ color        │                                    │
│                       │ parent_id(FK)│───┐ (self-referencing)            │
│                       │ is_system    │   │                                │
│                       │ trans_type   │   │                                │
│                       │ sort_order   │   │                                │
│                       │ created_at   │   │                                │
│                       │ updated_at   │   │                                │
│                       └──────┬───────┘   │                                │
│                              │           │                                │
│                              └───────────┘                                │
│                              │                                            │
│                              │ 1                                          │
│                              │                                            │
│                       ┌──────┴───────┐                                    │
│                       │   BUDGET     │                                    │
│                       ├──────────────┤                                    │
│                       │ id (PK)      │                                    │
│                       │ user_id (FK) │                                    │
│                       │ category_id  │ (FK, optional)                    │
│                       │ wallet_id(FK)│ (optional)                        │
│                       │ name         │                                    │
│                       │ amount       │                                    │
│                       │ spent_amount │                                    │
│                       │ period       │ (DAILY, WEEKLY, MONTHLY...)       │
│                       │ start_date   │                                    │
│                       │ end_date     │                                    │
│                       │ alert_thresh │                                    │
│                       │ is_active    │                                    │
│                       │ created_at   │                                    │
│                       │ updated_at   │                                    │
│                       └──────────────┘                                    │
│                                                                           │
└───────────────────────────────────────────────────────────────────────────┘


┌───────────────────────────────────────────────────────────────────────────┐
│                    RECEIPTS & NOTIFICATIONS                                │
├───────────────────────────────────────────────────────────────────────────┤
│                                                                            │
│   ┌─────────────────┐  1          1 ┌─────────────────┐                 │
│   │  TRANSACTION    │───────────────│    RECEIPT      │                 │
│   └─────────────────┘               ├─────────────────┤                 │
│                                     │ id (PK)         │                 │
│                                     │ transaction_id  │ (FK, optional)  │
│                                     │ user_id (FK)    │                 │
│                                     │ file_name       │                 │
│                                     │ file_path       │                 │
│                                     │ file_size       │                 │
│                                     │ mime_type       │                 │
│                                     │ ocr_text        │                 │
│                                     │ ocr_data        │ (JSONB)         │
│                                     │ ocr_processed   │                 │
│                                     │ merchant_name   │                 │
│                                     │ receipt_date    │                 │
│                                     │ total_amount    │                 │
│                                     │ created_at      │                 │
│                                     └─────────────────┘                 │
│                                                                          │
│                                                                          │
│   ┌──────────────┐                  ┌─────────────────┐                │
│   │    USER      │ 1                │  NOTIFICATION   │                │
│   └──────────────┘─────────────────*├─────────────────┤                │
│                                     │ id (PK)         │                │
│                                     │ user_id (FK)    │                │
│                                     │ type            │ (ALERT, INFO..) │
│                                     │ status          │ (READ, UNREAD)  │
│                                     │ title           │                │
│                                     │ message         │                │
│                                     │ data            │ (JSONB)         │
│                                     │ action_url      │                │
│                                     │ read_at         │                │
│                                     │ expires_at      │                │
│                                     │ created_at      │                │
│                                     └─────────────────┘                │
│                                                                          │
└──────────────────────────────────────────────────────────────────────────┘
```

## 📋 Entity Specifications

### 1. User Entity

```java
@Entity
@Table(name = "users", indexes = {
    @Index(name = "idx_users_email", columnList = "email"),
    @Index(name = "idx_users_status", columnList = "status"),
    @Index(name = "idx_users_deleted_at", columnList = "deleted_at")
})
public class User extends SoftDeletableEntity {
    
    @Column(nullable = false, unique = true, length = 255)
    private String email;
    
    @Column(name = "password_hash", nullable = false, length = 255)
    private String passwordHash;
    
    @Column(name = "first_name", nullable = false, length = 100)
    private String firstName;
    
    @Column(name = "last_name", length = 100)
    private String lastName;
    
    @Column(name = "avatar_url", length = 500)
    private String avatarUrl;
    
    @Column(length = 20)
    private String phone;
    
    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private UserRole role = UserRole.USER;
    
    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 30)
    private UserStatus status = UserStatus.PENDING_VERIFICATION;
    
    @Column(name = "email_verified", nullable = false)
    private Boolean emailVerified = false;
    
    @Column(name = "email_verified_at")
    private LocalDateTime emailVerifiedAt;
    
    @Column(name = "last_login_at")
    private LocalDateTime lastLoginAt;
    
    @Column(name = "preferred_currency", nullable = false, length = 3)
    private String preferredCurrency = "USD";
    
    @Column(nullable = false, length = 50)
    private String timezone = "UTC";
    
    @Column(nullable = false, length = 10)
    private String locale = "en-US";
    
    @Type(JsonBinaryType.class)
    @Column(columnDefinition = "jsonb")
    private Map<String, Object> settings = new HashMap<>();
    
    // Relationships
    @OneToMany(mappedBy = "user", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<UserSession> sessions = new ArrayList<>();
    
    @OneToMany(mappedBy = "user", cascade = CascadeType.ALL)
    private List<Wallet> wallets = new ArrayList<>();
    
    // ... more relationships
}
```

### 2. Wallet Entity

```java
@Entity
@Table(name = "wallets", indexes = {
    @Index(name = "idx_wallets_user_id", columnList = "user_id"),
    @Index(name = "idx_wallets_type", columnList = "type"),
    @Index(name = "idx_wallets_is_archived", columnList = "is_archived")
})
public class Wallet extends SoftDeletableEntity {
    
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;
    
    @Column(nullable = false, length = 100)
    private String name;
    
    @Column(length = 255)
    private String description;
    
    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private WalletType type = WalletType.PERSONAL;
    
    @Column(nullable = false, length = 3)
    private String currency = "USD";
    
    @Column(nullable = false, precision = 15, scale = 2)
    private BigDecimal balance = BigDecimal.ZERO;
    
    @Column(name = "initial_balance", nullable = false, precision = 15, scale = 2)
    private BigDecimal initialBalance = BigDecimal.ZERO;
    
    @Column(length = 50)
    private String icon;
    
    @Column(length = 7)
    private String color;
    
    @Column(name = "is_default", nullable = false)
    private Boolean isDefault = false;
    
    @Column(name = "is_archived", nullable = false)
    private Boolean isArchived = false;
    
    @Column(name = "exclude_from_stats", nullable = false)
    private Boolean excludeFromStats = false;
    
    @Column(name = "sort_order", nullable = false)
    private Integer sortOrder = 0;
    
    // Relationships
    @OneToMany(mappedBy = "wallet", cascade = CascadeType.ALL)
    private List<Transaction> transactions = new ArrayList<>();
    
    @OneToMany(mappedBy = "wallet", cascade = CascadeType.ALL)
    private List<WalletMember> members = new ArrayList<>();
    
    @OneToMany(mappedBy = "wallet", cascade = CascadeType.ALL)
    private List<Budget> budgets = new ArrayList<>();
}
```

### 3. Transaction Entity

```java
@Entity
@Table(name = "transactions", indexes = {
    @Index(name = "idx_transactions_user_id", columnList = "user_id"),
    @Index(name = "idx_transactions_wallet_id", columnList = "wallet_id"),
    @Index(name = "idx_transactions_category_id", columnList = "category_id"),
    @Index(name = "idx_transactions_type", columnList = "type"),
    @Index(name = "idx_transactions_status", columnList = "status"),
    @Index(name = "idx_transactions_date", columnList = "transaction_date"),
    @Index(name = "idx_transactions_user_wallet_date", 
           columnList = "user_id, wallet_id, transaction_date")
})
public class Transaction extends SoftDeletableEntity {
    
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;
    
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "wallet_id", nullable = false)
    private Wallet wallet;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "category_id")
    private Category category;
    
    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private TransactionType type;
    
    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private TransactionStatus status = TransactionStatus.COMPLETED;
    
    @Column(nullable = false, precision = 15, scale = 2)
    private BigDecimal amount;
    
    @Column(nullable = false, length = 3)
    private String currency;
    
    @Column(name = "exchange_rate", precision = 10, scale = 6)
    private BigDecimal exchangeRate = BigDecimal.ONE;
    
    @Column(length = 255)
    private String description;
    
    @Column(columnDefinition = "TEXT")
    private String notes;
    
    @Column(name = "transaction_date", nullable = false)
    private LocalDateTime transactionDate;
    
    @Column(name = "reference_number", length = 100)
    private String referenceNumber;
    
    @Column(length = 255)
    private String location;
    
    @Column(precision = 10, scale = 8)
    private BigDecimal latitude;
    
    @Column(precision = 11, scale = 8)
    private BigDecimal longitude;
    
    @Column(name = "is_recurring", nullable = false)
    private Boolean isRecurring = false;
    
    @Column(name = "recurring_transaction_id")
    private UUID recurringTransactionId;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "transfer_wallet_id")
    private Wallet transferWallet;
    
    // Many-to-Many with Tags
    @ManyToMany
    @JoinTable(
        name = "transaction_tags",
        joinColumns = @JoinColumn(name = "transaction_id"),
        inverseJoinColumns = @JoinColumn(name = "tag_id")
    )
    private Set<Tag> tags = new HashSet<>();
    
    // One-to-One with Receipt
    @OneToOne(mappedBy = "transaction", cascade = CascadeType.ALL)
    private Receipt receipt;
}
```

## 🔑 Key Database Features

### 1. Enumerations

All enums are stored as VARCHAR to avoid numeric enum issues and improve readability:

```sql
CREATE TYPE user_role AS ENUM ('USER', 'ADMIN', 'SUPER_ADMIN');
CREATE TYPE user_status AS ENUM ('ACTIVE', 'INACTIVE', 'SUSPENDED', 'PENDING_VERIFICATION');
CREATE TYPE wallet_type AS ENUM ('PERSONAL', 'SHARED', 'SAVINGS', 'BUSINESS');
CREATE TYPE transaction_type AS ENUM ('INCOME', 'EXPENSE', 'TRANSFER');
CREATE TYPE transaction_status AS ENUM ('PENDING', 'COMPLETED', 'CANCELLED', 'FAILED');
CREATE TYPE recurrence_frequency AS ENUM ('DAILY', 'WEEKLY', 'BIWEEKLY', 'MONTHLY', 'QUARTERLY', 'YEARLY');
CREATE TYPE budget_period AS ENUM ('DAILY', 'WEEKLY', 'MONTHLY', 'QUARTERLY', 'YEARLY');
CREATE TYPE notification_type AS ENUM ('ALERT', 'REMINDER', 'INFO', 'WARNING', 'SUCCESS');
CREATE TYPE notification_status AS ENUM ('UNREAD', 'READ', 'ARCHIVED');
```

### 2. Soft Deletes

Most entities support soft deletion via `deleted_at` timestamp:

```java
@MappedSuperclass
public abstract class SoftDeletableEntity extends BaseEntity {
    
    @Column(name = "deleted_at")
    private LocalDateTime deletedAt;
    
    @PreRemove
    public void preRemove() {
        this.deletedAt = LocalDateTime.now();
    }
    
    public boolean isDeleted() {
        return this.deletedAt != null;
    }
}
```

### 3. Automatic Timestamps

```java
@MappedSuperclass
public abstract class BaseEntity {
    
    @Id
    @GeneratedValue(strategy = GenerationType.AUTO)
    private UUID id;
    
    @CreatedDate
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    @LastModifiedDate
    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;
    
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

### 4. Database Triggers

#### Wallet Balance Update Trigger

Automatically updates wallet balance when transactions are inserted/updated/deleted:

```sql
CREATE OR REPLACE FUNCTION update_wallet_balance()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        IF NEW.status = 'COMPLETED' AND NEW.deleted_at IS NULL THEN
            IF NEW.type = 'INCOME' THEN
                UPDATE wallets SET balance = balance + NEW.amount 
                WHERE id = NEW.wallet_id;
            ELSIF NEW.type = 'EXPENSE' THEN
                UPDATE wallets SET balance = balance - NEW.amount 
                WHERE id = NEW.wallet_id;
            ELSIF NEW.type = 'TRANSFER' THEN
                UPDATE wallets SET balance = balance - NEW.amount 
                WHERE id = NEW.wallet_id;
                IF NEW.transfer_wallet_id IS NOT NULL THEN
                    UPDATE wallets SET balance = balance + NEW.amount 
                    WHERE id = NEW.transfer_wallet_id;
                END IF;
            END IF;
        END IF;
        RETURN NEW;
    -- Similar logic for UPDATE and DELETE
    END IF;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_wallet_balance
    AFTER INSERT OR UPDATE OR DELETE ON transactions
    FOR EACH ROW EXECUTE FUNCTION update_wallet_balance();
```

#### Budget Spent Amount Trigger

Automatically updates budget spent amount based on transactions:

```sql
CREATE OR REPLACE FUNCTION update_budget_spent_amount()
RETURNS TRIGGER AS $$
BEGIN
    -- Update matching budgets when expense transactions occur
    -- Implementation details...
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_budget_spent
    AFTER INSERT OR UPDATE ON transactions
    FOR EACH ROW EXECUTE FUNCTION update_budget_spent_amount();
```

## 🗂️ Indexing Strategy

### Primary Indexes

1. **Foreign Key Indexes** - Automatically created for all FK relationships
2. **Unique Indexes** - On email, (user_id + name) combinations
3. **Composite Indexes** - For common query patterns

### Query-Specific Indexes

```sql
-- Frequently accessed user data
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_status ON users(status);
CREATE INDEX idx_users_deleted_at ON users(deleted_at) WHERE deleted_at IS NULL;

-- Transaction queries
CREATE INDEX idx_transactions_user_wallet_date 
    ON transactions(user_id, wallet_id, transaction_date DESC);
    
CREATE INDEX idx_transactions_user_category_date 
    ON transactions(user_id, category_id, transaction_date DESC);
    
CREATE INDEX idx_transactions_type_status 
    ON transactions(type, status) WHERE deleted_at IS NULL;

-- Budget tracking
CREATE INDEX idx_budgets_user_active 
    ON budgets(user_id, is_active) WHERE deleted_at IS NULL;
    
-- Notifications
CREATE INDEX idx_notifications_user_unread 
    ON notifications(user_id, status) WHERE status = 'UNREAD';
```

## 🔐 Database Security

### Row-Level Security (Future Enhancement)

```sql
-- Example: Users can only access their own data
CREATE POLICY user_isolation_policy ON transactions
    FOR ALL
    TO app_user
    USING (user_id = current_setting('app.current_user_id')::UUID);
```

### Encrypted Columns (Sensitive Data)

```java
@Entity
public class User {
    // Encrypted at application level
    @Convert(converter = CryptoConverter.class)
    @Column(name = "ssn")
    private String socialSecurityNumber;
}
```

## 🔄 Database Migrations

### Flyway Migration Strategy

```
src/main/resources/db/migration/
├── V1__Initial_Schema.sql                # Core tables
├── V2__Add_Indexes.sql                   # Performance indexes
├── V3__Add_Triggers.sql                  # Business logic triggers
├── V4__Seed_System_Categories.sql        # Initial data
├── V5__Add_Notifications.sql             # New feature
└── V6__Alter_Transaction_Add_Location.sql # Schema evolution
```

### Migration Naming Convention

```
V{version}__{description}.sql

V = Versioned migration
{version} = Sequential number (1, 2, 3...)
__ = Separator (two underscores)
{description} = Snake_case description
```

### Example Migration

```sql
-- V1__Initial_Schema.sql
-- Description: Create core tables for SkyWallet

-- Enable extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Create users table
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100),
    role VARCHAR(20) NOT NULL DEFAULT 'USER',
    status VARCHAR(30) NOT NULL DEFAULT 'PENDING_VERIFICATION',
    preferred_currency VARCHAR(3) NOT NULL DEFAULT 'USD',
    timezone VARCHAR(50) NOT NULL DEFAULT 'UTC',
    locale VARCHAR(10) NOT NULL DEFAULT 'en-US',
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMP
);

-- Create wallets table
-- ...more tables
```

## 📊 Database Performance Tuning

### Connection Pooling (HikariCP)

```properties
# application.properties
spring.datasource.hikari.maximum-pool-size=10
spring.datasource.hikari.minimum-idle=5
spring.datasource.hikari.connection-timeout=20000
spring.datasource.hikari.idle-timeout=300000
spring.datasource.hikari.max-lifetime=1200000
spring.datasource.hikari.leak-detection-threshold=60000
```

### Query Performance

```java
// Use pagination for large result sets
Page<Transaction> findByUserId(UUID userId, Pageable pageable);

// Use fetch joins to prevent N+1 queries
@Query("SELECT t FROM Transaction t JOIN FETCH t.wallet JOIN FETCH t.category WHERE t.userId = :userId")
List<Transaction> findByUserIdWithDetails(@Param("userId") UUID userId);

// Use projections for read-only queries
interface TransactionSummary {
    UUID getId();
    BigDecimal getAmount();
    String getDescription();
}
```

## 🧪 Test Data Strategy

### H2 for Testing

```properties
# application-test.properties
spring.datasource.url=jdbc:h2:mem:testdb
spring.datasource.driver-class-name=org.h2.Driver
spring.jpa.database-platform=org.hibernate.dialect.H2Dialect
spring.jpa.hibernate.ddl-auto=create-drop
```

### Test Data Builders

```java
@Component
public class TestDataFactory {
    
    public User createTestUser(String email) {
        return User.builder()
            .email(email)
            .passwordHash("$2a$10$...")
            .firstName("Test")
            .lastName("User")
            .role(UserRole.USER)
            .status(UserStatus.ACTIVE)
            .build();
    }
    
    public Wallet createTestWallet(User user, String name) {
        return Wallet.builder()
            .user(user)
            .name(name)
            .type(WalletType.PERSONAL)
            .currency("USD")
            .balance(BigDecimal.valueOf(1000))
            .build();
    }
}
```

## 📈 Monitoring & Maintenance

### Database Health Checks

```sql
-- Connection count
SELECT count(*) FROM pg_stat_activity WHERE datname = 'skywallet_db';

-- Slow queries
SELECT query, mean_exec_time, calls 
FROM pg_stat_statements 
ORDER BY mean_exec_time DESC 
LIMIT 10;

-- Table sizes
SELECT 
    schemaname,
    tablename,
    pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) AS size
FROM pg_tables
WHERE schemaname = 'public'
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;

-- Index usage
SELECT 
    schemaname,
    tablename,
    indexname,
    idx_scan,
    idx_tup_read,
    idx_tup_fetch
FROM pg_stat_user_indexes
ORDER BY idx_scan DESC;
```

## 🔮 Future Enhancements

1. **Partitioning** - Partition transactions table by date for better performance
2. **Read Replicas** - For read-heavy analytics queries
3. **Sharding** - Horizontal partitioning by user_id for extreme scale
4. **Time-Series DB** - Separate analytics data to TimescaleDB
5. **Full-Text Search** - PostgreSQL full-text search for transactions
6. **Audit Logging** - Temporal tables for change tracking

---

**Note:** This schema is designed for OLTP workloads. For OLAP (analytics), consider creating separate materialized views or an OLAP database.
