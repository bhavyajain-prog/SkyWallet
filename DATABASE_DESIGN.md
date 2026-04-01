# SkyWallet - Simplified Database Design

## 📊 Overview

This is a **practice-focused, simplified database design** for SkyWallet that maintains flexibility while removing production complexity. Perfect for learning and iterative development.

**Philosophy:** Start simple, add complexity only when needed.

## 🗄️ Technology Stack

- **PostgreSQL** - Primary database
- **Spring Data JPA** - ORM
- **Hibernate** - JPA implementation
- **H2** - In-memory database for testing

## 📐 Core Entities (Simplified)

We'll focus on **5 core tables** to start:

1. **users** - User accounts
2. **wallets** - Financial accounts
3. **categories** - Transaction categories
4. **transactions** - Financial transactions
5. **budgets** - Budget tracking

### Visual Schema

```
┌─────────────┐
│    users    │──────┐
└─────────────┘      │
       │             │
       │ 1           │ 1
       │             │
       │ *           │ *
┌─────────────┐   ┌──────────────┐
│   wallets   │   │  categories  │
└─────────────┘   └──────────────┘
       │                  │
       │ 1                │ 1
       │                  │
       │ *                │ *
       └───┐         ┌────┘
           │         │
      ┌────▼─────────▼────┐
      │   transactions    │
      └───────────────────┘
                │
                │ *
                │
                │ 1
         ┌──────▼──────┐
         │   budgets   │
         └─────────────┘
```

## 📋 Table Definitions

### 1. Users Table

**Simple authentication and user profile.**

```sql
CREATE TABLE users (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email           VARCHAR(255) NOT NULL UNIQUE,
    password_hash   VARCHAR(255) NOT NULL,
    first_name      VARCHAR(100) NOT NULL,
    last_name       VARCHAR(100),
    currency        VARCHAR(3) NOT NULL DEFAULT 'USD',
    created_at      TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMP NOT NULL DEFAULT NOW()
);

-- Index for login
CREATE INDEX idx_users_email ON users(email);
```

**Java Entity:**

```java
@Entity
@Table(name = "users")
public class User {
    
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;
    
    @Column(nullable = false, unique = true)
    private String email;
    
    @Column(name = "password_hash", nullable = false)
    private String passwordHash;
    
    @Column(name = "first_name", nullable = false)
    private String firstName;
    
    @Column(name = "last_name")
    private String lastName;
    
    @Column(nullable = false, length = 3)
    private String currency = "USD";
    
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;
    
    // Relationships
    @OneToMany(mappedBy = "user")
    private List<Wallet> wallets;
    
    @OneToMany(mappedBy = "user")
    private List<Category> categories;
    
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

---

### 2. Wallets Table

**Simple wallet/account management.**

```sql
CREATE TABLE wallets (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name            VARCHAR(100) NOT NULL,
    balance         DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
    currency        VARCHAR(3) NOT NULL DEFAULT 'USD',
    is_default      BOOLEAN NOT NULL DEFAULT false,
    created_at      TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMP NOT NULL DEFAULT NOW()
);

-- Indexes
CREATE INDEX idx_wallets_user_id ON wallets(user_id);

-- Constraint: Only one default wallet per user
CREATE UNIQUE INDEX idx_wallets_user_default 
    ON wallets(user_id) 
    WHERE is_default = true;
```

**Java Entity:**

```java
@Entity
@Table(name = "wallets")
public class Wallet {
    
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;
    
    @Column(nullable = false)
    private String name;
    
    @Column(nullable = false, precision = 15, scale = 2)
    private BigDecimal balance = BigDecimal.ZERO;
    
    @Column(nullable = false, length = 3)
    private String currency = "USD";
    
    @Column(name = "is_default", nullable = false)
    private Boolean isDefault = false;
    
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;
    
    // Relationships
    @OneToMany(mappedBy = "wallet")
    private List<Transaction> transactions;
    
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

---

### 3. Categories Table

**Simple category system with optional parent-child relationship.**

```sql
CREATE TABLE categories (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID REFERENCES users(id) ON DELETE CASCADE,
    name            VARCHAR(100) NOT NULL,
    type            VARCHAR(20) NOT NULL CHECK (type IN ('INCOME', 'EXPENSE')),
    icon            VARCHAR(50),
    color           VARCHAR(7),
    parent_id       UUID REFERENCES categories(id) ON DELETE SET NULL,
    is_system       BOOLEAN NOT NULL DEFAULT false,
    created_at      TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMP NOT NULL DEFAULT NOW(),
    
    -- Either system category (user_id = NULL) or user category
    CONSTRAINT chk_category_owner CHECK (
        (is_system = true AND user_id IS NULL) OR 
        (is_system = false AND user_id IS NOT NULL)
    )
);

-- Indexes
CREATE INDEX idx_categories_user_id ON categories(user_id);
CREATE INDEX idx_categories_type ON categories(type);
CREATE INDEX idx_categories_parent_id ON categories(parent_id);
```

**Java Entity:**

```java
@Entity
@Table(name = "categories")
public class Category {
    
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id")
    private User user;
    
    @Column(nullable = false)
    private String name;
    
    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private TransactionType type;
    
    private String icon;
    private String color;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "parent_id")
    private Category parent;
    
    @OneToMany(mappedBy = "parent")
    private List<Category> subcategories;
    
    @Column(name = "is_system", nullable = false)
    private Boolean isSystem = false;
    
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;
    
    // Relationships
    @OneToMany(mappedBy = "category")
    private List<Transaction> transactions;
    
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

---

### 4. Transactions Table

**Core transaction tracking.**

```sql
CREATE TABLE transactions (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id             UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    wallet_id           UUID NOT NULL REFERENCES wallets(id) ON DELETE CASCADE,
    category_id         UUID REFERENCES categories(id) ON DELETE SET NULL,
    type                VARCHAR(20) NOT NULL CHECK (type IN ('INCOME', 'EXPENSE', 'TRANSFER')),
    amount              DECIMAL(15, 2) NOT NULL CHECK (amount > 0),
    description         VARCHAR(255),
    transaction_date    TIMESTAMP NOT NULL DEFAULT NOW(),
    created_at          TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMP NOT NULL DEFAULT NOW()
);

-- Indexes for common queries
CREATE INDEX idx_transactions_user_id ON transactions(user_id);
CREATE INDEX idx_transactions_wallet_id ON transactions(wallet_id);
CREATE INDEX idx_transactions_category_id ON transactions(category_id);
CREATE INDEX idx_transactions_date ON transactions(transaction_date);
CREATE INDEX idx_transactions_type ON transactions(type);

-- Composite index for user's transactions by date
CREATE INDEX idx_transactions_user_date 
    ON transactions(user_id, transaction_date DESC);
```

**Java Entity:**

```java
@Entity
@Table(name = "transactions")
public class Transaction {
    
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "wallet_id", nullable = false)
    private Wallet wallet;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "category_id")
    private Category category;
    
    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private TransactionType type;
    
    @Column(nullable = false, precision = 15, scale = 2)
    private BigDecimal amount;
    
    private String description;
    
    @Column(name = "transaction_date", nullable = false)
    private LocalDateTime transactionDate;
    
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;
    
    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
        updatedAt = LocalDateTime.now();
        if (transactionDate == null) {
            transactionDate = LocalDateTime.now();
        }
    }
    
    @PreUpdate
    protected void onUpdate() {
        updatedAt = LocalDateTime.now();
    }
}
```

---

### 5. Budgets Table

**Simple budget tracking.**

```sql
CREATE TABLE budgets (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    category_id     UUID REFERENCES categories(id) ON DELETE CASCADE,
    wallet_id       UUID REFERENCES wallets(id) ON DELETE CASCADE,
    name            VARCHAR(100) NOT NULL,
    amount          DECIMAL(15, 2) NOT NULL CHECK (amount > 0),
    period          VARCHAR(20) NOT NULL CHECK (period IN ('DAILY', 'WEEKLY', 'MONTHLY', 'YEARLY')),
    start_date      DATE NOT NULL,
    end_date        DATE,
    is_active       BOOLEAN NOT NULL DEFAULT true,
    created_at      TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMP NOT NULL DEFAULT NOW(),
    
    -- Budget must be for either category or wallet, not both
    CONSTRAINT chk_budget_scope CHECK (
        (category_id IS NOT NULL AND wallet_id IS NULL) OR
        (category_id IS NULL AND wallet_id IS NOT NULL)
    )
);

-- Indexes
CREATE INDEX idx_budgets_user_id ON budgets(user_id);
CREATE INDEX idx_budgets_category_id ON budgets(category_id);
CREATE INDEX idx_budgets_wallet_id ON budgets(wallet_id);
CREATE INDEX idx_budgets_active ON budgets(is_active) WHERE is_active = true;
```

**Java Entity:**

```java
@Entity
@Table(name = "budgets")
public class Budget {
    
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "category_id")
    private Category category;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "wallet_id")
    private Wallet wallet;
    
    @Column(nullable = false)
    private String name;
    
    @Column(nullable = false, precision = 15, scale = 2)
    private BigDecimal amount;
    
    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private BudgetPeriod period;
    
    @Column(name = "start_date", nullable = false)
    private LocalDate startDate;
    
    @Column(name = "end_date")
    private LocalDate endDate;
    
    @Column(name = "is_active", nullable = false)
    private Boolean isActive = true;
    
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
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

---

## 🎯 Enumerations (Simplified)

```java
public enum TransactionType {
    INCOME,
    EXPENSE,
    TRANSFER
}

public enum BudgetPeriod {
    DAILY,
    WEEKLY,
    MONTHLY,
    YEARLY
}
```

---

## 🔧 Database Triggers (Optional)

### Auto-update Wallet Balance

```sql
CREATE OR REPLACE FUNCTION update_wallet_balance()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        IF NEW.type = 'INCOME' THEN
            UPDATE wallets 
            SET balance = balance + NEW.amount,
                updated_at = NOW()
            WHERE id = NEW.wallet_id;
        ELSIF NEW.type = 'EXPENSE' THEN
            UPDATE wallets 
            SET balance = balance - NEW.amount,
                updated_at = NOW()
            WHERE id = NEW.wallet_id;
        END IF;
    ELSIF TG_OP = 'DELETE' THEN
        IF OLD.type = 'INCOME' THEN
            UPDATE wallets 
            SET balance = balance - OLD.amount,
                updated_at = NOW()
            WHERE id = OLD.wallet_id;
        ELSIF OLD.type = 'EXPENSE' THEN
            UPDATE wallets 
            SET balance = balance + OLD.amount,
                updated_at = NOW()
            WHERE id = OLD.wallet_id;
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_update_wallet_balance
    AFTER INSERT OR DELETE ON transactions
    FOR EACH ROW EXECUTE FUNCTION update_wallet_balance();
```

---

## 📝 Initial Data (System Categories)

```sql
-- System Income Categories
INSERT INTO categories (name, type, icon, color, is_system) VALUES
('Salary', 'INCOME', '💼', '#10B981', true),
('Freelance', 'INCOME', '💻', '#059669', true),
('Investment', 'INCOME', '📈', '#34D399', true),
('Gift', 'INCOME', '🎁', '#6EE7B7', true),
('Other Income', 'INCOME', '💰', '#A7F3D0', true);

-- System Expense Categories
INSERT INTO categories (name, type, icon, color, is_system) VALUES
('Food & Dining', 'EXPENSE', '🍔', '#EF4444', true),
('Transportation', 'EXPENSE', '🚗', '#F97316', true),
('Shopping', 'EXPENSE', '🛍️', '#F59E0B', true),
('Entertainment', 'EXPENSE', '🎬', '#8B5CF6', true),
('Bills & Utilities', 'EXPENSE', '📱', '#3B82F6', true),
('Healthcare', 'EXPENSE', '🏥', '#EC4899', true),
('Education', 'EXPENSE', '📚', '#06B6D4', true),
('Other Expense', 'EXPENSE', '💸', '#6B7280', true);
```

---

## 🔄 Migration Strategy

### Using Flyway

```
src/main/resources/db/migration/
├── V1__Create_Users_Table.sql
├── V2__Create_Wallets_Table.sql
├── V3__Create_Categories_Table.sql
├── V4__Create_Transactions_Table.sql
├── V5__Create_Budgets_Table.sql
├── V6__Add_Triggers.sql
└── V7__Insert_System_Categories.sql
```

**Example Migration - V1__Create_Users_Table.sql:**

```sql
CREATE TABLE users (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email           VARCHAR(255) NOT NULL UNIQUE,
    password_hash   VARCHAR(255) NOT NULL,
    first_name      VARCHAR(100) NOT NULL,
    last_name       VARCHAR(100),
    currency        VARCHAR(3) NOT NULL DEFAULT 'USD',
    created_at      TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_users_email ON users(email);
```

---

## 🧪 Sample Queries

### Get User's Total Balance

```sql
SELECT 
    u.email,
    SUM(w.balance) as total_balance,
    u.currency
FROM users u
LEFT JOIN wallets w ON w.user_id = u.id
WHERE u.id = ?
GROUP BY u.id, u.email, u.currency;
```

### Get Monthly Spending by Category

```sql
SELECT 
    c.name as category,
    SUM(t.amount) as total_spent,
    COUNT(t.id) as transaction_count
FROM transactions t
JOIN categories c ON c.id = t.category_id
WHERE t.user_id = ?
  AND t.type = 'EXPENSE'
  AND t.transaction_date >= date_trunc('month', CURRENT_DATE)
  AND t.transaction_date < date_trunc('month', CURRENT_DATE) + INTERVAL '1 month'
GROUP BY c.id, c.name
ORDER BY total_spent DESC;
```

### Check Budget Status

```sql
SELECT 
    b.name,
    b.amount as budget_amount,
    COALESCE(SUM(t.amount), 0) as spent_amount,
    b.amount - COALESCE(SUM(t.amount), 0) as remaining,
    ROUND((COALESCE(SUM(t.amount), 0) / b.amount) * 100, 2) as usage_percentage
FROM budgets b
LEFT JOIN transactions t ON 
    t.category_id = b.category_id
    AND t.type = 'EXPENSE'
    AND t.transaction_date >= b.start_date
    AND (b.end_date IS NULL OR t.transaction_date <= b.end_date)
WHERE b.user_id = ?
  AND b.is_active = true
GROUP BY b.id, b.name, b.amount;
```

---

## 🚀 What We Simplified

### Removed from Original Design

1. ❌ Soft deletes (`deleted_at`)
2. ❌ User sessions table
3. ❌ Notification preferences
4. ❌ Wallet members (shared wallets)
5. ❌ Transaction tags
6. ❌ Recurring transactions table
7. ❌ Receipts table
8. ❌ Notifications table
9. ❌ Complex wallet types
10. ❌ Transaction status (always completed)
11. ❌ Exchange rates
12. ❌ Location tracking
13. ❌ Reference numbers

### Kept for Flexibility

✅ User profiles
✅ Multiple wallets
✅ Transaction categorization (with hierarchy)
✅ Budget tracking
✅ Basic timestamps
✅ Transaction types (income, expense, transfer)

---

## 🎯 When to Add Complexity

Add these features **only when needed**:

| Feature                | When to Add                                      |
|------------------------|--------------------------------------------------|
| Soft Deletes           | When users need to restore deleted data          |
| Tags                   | When categories aren't flexible enough           |
| Shared Wallets         | When multiple users need same wallet             |
| Recurring Transactions | When automation is essential                     |
| Receipts               | When expense documentation is required           |
| Notifications          | When real-time alerts are needed                 |
| Sessions               | When you need multi-device tracking              |
| Transaction Status     | When you have pending/scheduled transactions     |
| Location Tracking      | When GPS-based insights are valuable             |
| Audit Logs             | When compliance or debugging history is required |

---

## 📊 Quick Setup Commands

```sql
-- Create database
CREATE DATABASE skywallet_db;

-- Create user
CREATE USER skywallet_user WITH PASSWORD 'your_password';

-- Grant permissions
GRANT ALL PRIVILEGES ON DATABASE skywallet_db TO skywallet_user;

-- Connect to database
\c skywallet_db

-- Run migrations (handled by Flyway in Spring Boot)
```

---

## 🎓 Learning Path

1. ✅ **Start here** - Implement these 5 core tables
2. ✅ Build CRUD operations for each entity
3. ✅ Implement basic authentication
4. ✅ Create transaction and budget APIs
5. ✅ Add validation and error handling
6. ✅ Write unit and integration tests
7. ⏭️ **Then expand** - Add features from "When to Add Complexity"

---

## 💡 Key Principles

1. **Start Simple** - Get core functionality working first
2. **Add Incrementally** - Add complexity based on real needs
3. **Test Often** - Verify each addition works correctly
4. **Document Changes** - Keep track of schema evolution
5. **Performance Later** - Optimize after it works

---

**Remember:** This design gives you everything needed for a functional expense tracker while remaining simple enough to understand and modify quickly. Add complexity only when you hit real limitations!