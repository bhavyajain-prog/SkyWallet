# SkyWallet - Database Design

## 📊 Overview

SkyWallet uses a **layered financial hierarchy** that gives users fine-grained control over their money:

```
User → Account → Wallet (partition) → Transaction
```

Each user can have multiple **accounts** (e.g. "Personal", "Business"), and each account is split into **wallet partitions** — like disk partitions on a storage device — that earmark money for specific purposes (rent, food, savings, etc.).

Additionally, a **Debt/Credit Ledger** module tracks money owed to and from contacts, with **Splitwise-style friend groups** for shared expense splitting.

**Philosophy:** Model real-world financial thinking. People don't just have wallets — they mentally allocate money into categories. SkyWallet makes that explicit.

## 🗄️ Technology Stack

- **PostgreSQL** - Primary database
- **Spring Data JPA** - ORM
- **Hibernate** - JPA implementation
- **Flyway** - Database migrations
- **H2** - In-memory database for testing

## 📐 Core Entities (14 tables)

### Module 1: Financial Core (6 tables)

1. **users** - User accounts
2. **accounts** - Top-level financial containers
3. **wallets** - Partitions within an account
4. **categories** - Transaction categories
5. **transactions** - Financial transactions
6. **budgets** - Budget tracking

### Module 2: Debt/Credit Ledger (6 tables)

7. **contacts** - User's address book
8. **ledger_entries** - Debt/credit logbook
9. **friend_groups** - Splitwise-style groups
10. **friend_group_members** - Group membership
11. **group_expenses** - Shared expenses
12. **expense_splits** - Per-member expense shares

### Visual Schema

```
┌─────────────┐
│    users    │────────────────────────────────────────┐
└─────────────┘                                        │
       │ 1                                             │ 1
       │                                               │
       │ *                                             │ *
┌─────────────┐    ┌──────────────┐             ┌──────────────┐
│  accounts   │    │  categories  │             │   contacts   │
└─────────────┘    └──────────────┘             └──────────────┘
       │ 1                │ 1                          │
       │                  │                            │
       │ *                │ *                          │ 1
┌─────────────┐    ┌──────────────────┐                │
│   wallets   │◄───┤   transactions   │                │ *
│ (partitions)│    └──────────────────┘         ┌──────────────┐
└─────────────┘                                │ledger_entries │
       │                                       └──────────────┘
       │ 1
       │
       │ *
┌─────────────┐
│   budgets   │
└─────────────┘

     ─── Debt/Credit Module (Splitwise-style) ───

┌───────────────┐         ┌──────────────────────┐
│ friend_groups │────1:*──│ friend_group_members  │
└───────────────┘         └──────────────────────┘
       │ 1                         │ 1
       │                           │
       │ *                         │ *
┌───────────────┐         ┌──────────────────┐
│group_expenses │────1:*──│ expense_splits   │
└───────────────┘         └──────────────────┘
```

---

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

CREATE INDEX idx_users_email ON users(email);
```

**Java Entity:**

```java
@Entity
@Table(name = "users")
public class User {
    @Id @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;
    private String email;
    private String passwordHash;
    private String firstName;
    private String lastName;
    private String currency = "USD";
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    // Relationships
    @OneToMany(mappedBy = "user") private List<Account> accounts;
    @OneToMany(mappedBy = "user") private List<Wallet> wallets;      // denormalized
    @OneToMany(mappedBy = "user") private List<Category> categories;
    @OneToMany(mappedBy = "user") private List<Contact> contacts;
}
```

---

### 2. Accounts Table

**Top-level financial container. Each user has multiple accounts (Personal, Business, Savings, etc.).**

The account's balance is computed as `SUM(wallets.balance)` — it doesn't store a balance directly.

```sql
CREATE TABLE accounts (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID         NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name            VARCHAR(100) NOT NULL,
    description     VARCHAR(255),
    currency        VARCHAR(3)   NOT NULL DEFAULT 'USD',
    icon            VARCHAR(50),
    color           VARCHAR(7),
    is_default      BOOLEAN      NOT NULL DEFAULT false,
    created_at      TIMESTAMP    NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMP    NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_accounts_user_id ON accounts(user_id);
CREATE UNIQUE INDEX idx_accounts_user_default
    ON accounts(user_id) WHERE is_default = true;
```

**Java Entity:**

```java
@Entity
@Table(name = "accounts")
public class Account {
    @Id @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    private String name;
    private String description;
    private String currency = "USD";
    private String icon;
    private String color;
    private Boolean isDefault = false;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    @OneToMany(mappedBy = "account")
    private List<Wallet> wallets;
}
```

---

### 3. Wallets Table (Partitions)

**Partitions within an account — like disk partitions of a storage device.**

Each partition gets an `allocated_amount` that earmarks a portion of the account's total for a specific purpose. The `allocation_mode` controls whether this is a hard limit (blocks transactions) or soft limit (advisory).

```sql
CREATE TABLE wallets (
    id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id           UUID           NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    account_id        UUID           NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
    name              VARCHAR(100)   NOT NULL,
    description       VARCHAR(255),
    balance           DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
    allocated_amount  DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
    allocation_mode   VARCHAR(10)    NOT NULL DEFAULT 'HARD'
                      CHECK (allocation_mode IN ('HARD', 'SOFT')),
    currency          VARCHAR(3)     NOT NULL DEFAULT 'USD',
    icon              VARCHAR(50),
    color             VARCHAR(7),
    is_default        BOOLEAN        NOT NULL DEFAULT false,
    created_at        TIMESTAMP      NOT NULL DEFAULT NOW(),
    updated_at        TIMESTAMP      NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_wallets_user_id ON wallets(user_id);
CREATE INDEX idx_wallets_account_id ON wallets(account_id);
CREATE UNIQUE INDEX idx_wallets_account_default
    ON wallets(account_id) WHERE is_default = true;
```

**Key fields:**

| Field | Purpose |
|---|---|
| `balance` | Actual current balance (updated by triggers on transaction insert/delete) |
| `allocated_amount` | How much of the account's total is earmarked for this partition |
| `allocation_mode` | `HARD` (default) = block transactions exceeding allocation; `SOFT` = advisory only |
| `user_id` | Denormalized for query performance (canonical path: `account.user_id`) |

**Java Entity:**

```java
@Entity
@Table(name = "wallets")
public class Wallet {
    @Id @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne private User user;        // denormalized
    @ManyToOne private Account account;  // partition belongs to this account

    private String name;
    private String description;
    private BigDecimal balance = BigDecimal.ZERO;
    private BigDecimal allocatedAmount = BigDecimal.ZERO;
    private AllocationMode allocationMode = AllocationMode.HARD;
    private String currency = "USD";
    private String icon;
    private String color;
    private Boolean isDefault = false;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    @OneToMany(mappedBy = "wallet") private List<Transaction> transactions;
}
```

---

### 4. Categories Table

**Hierarchical category system (unchanged from original).**

```sql
CREATE TABLE categories (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID REFERENCES users(id) ON DELETE CASCADE,
    name            VARCHAR(100) NOT NULL,
    type            VARCHAR(20)  NOT NULL CHECK (type IN ('INCOME', 'EXPENSE')),
    icon            VARCHAR(50),
    color           VARCHAR(7),
    parent_id       UUID REFERENCES categories(id) ON DELETE SET NULL,
    is_system       BOOLEAN      NOT NULL DEFAULT false,
    created_at      TIMESTAMP    NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMP    NOT NULL DEFAULT NOW(),

    CONSTRAINT chk_category_owner CHECK (
        (is_system = true AND user_id IS NULL) OR
        (is_system = false AND user_id IS NOT NULL)
    )
);
```

---

### 5. Transactions Table

**Core transaction tracking — now with denormalized `account_id`.**

```sql
CREATE TABLE transactions (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id             UUID           NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    account_id          UUID           REFERENCES accounts(id) ON DELETE SET NULL,
    wallet_id           UUID           NOT NULL REFERENCES wallets(id) ON DELETE CASCADE,
    category_id         UUID           REFERENCES categories(id) ON DELETE SET NULL,
    type                VARCHAR(20)    NOT NULL CHECK (type IN ('INCOME', 'EXPENSE', 'TRANSFER')),
    amount              DECIMAL(15, 2) NOT NULL CHECK (amount > 0),
    description         VARCHAR(255),
    transaction_date    TIMESTAMP      NOT NULL DEFAULT NOW(),
    created_at          TIMESTAMP      NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMP      NOT NULL DEFAULT NOW()
);
```

---

### 6. Budgets Table

**Budget tracking — now with optional `account_id` scope.**

```sql
CREATE TABLE budgets (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID           NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    category_id     UUID           REFERENCES categories(id) ON DELETE CASCADE,
    account_id      UUID           REFERENCES accounts(id) ON DELETE CASCADE,
    wallet_id       UUID           REFERENCES wallets(id) ON DELETE CASCADE,
    name            VARCHAR(100)   NOT NULL,
    amount          DECIMAL(15, 2) NOT NULL CHECK (amount > 0),
    period          VARCHAR(20)    NOT NULL CHECK (period IN ('DAILY', 'WEEKLY', 'MONTHLY', 'YEARLY')),
    start_date      DATE           NOT NULL,
    end_date        DATE,
    is_active       BOOLEAN        NOT NULL DEFAULT true,
    created_at      TIMESTAMP      NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMP      NOT NULL DEFAULT NOW()
);
```

---

### 7. Contacts Table

**User's address book for the debt/credit ledger.**

```sql
CREATE TABLE contacts (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID         NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name            VARCHAR(150) NOT NULL,
    email           VARCHAR(255),
    phone           VARCHAR(20),
    notes           TEXT,
    linked_user_id  UUID         REFERENCES users(id) ON DELETE SET NULL,
    created_at      TIMESTAMP    NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMP    NOT NULL DEFAULT NOW()
);

CREATE UNIQUE INDEX idx_contacts_user_email
    ON contacts(user_id, email) WHERE email IS NOT NULL;
```

**Key field:** `linked_user_id` — if the contact is also a SkyWallet user, this enables two-sided debt visibility.

---

### 8. Ledger Entries Table

**The debt/credit logbook — tracks money owed to/from contacts.**

```sql
CREATE TABLE ledger_entries (
    id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id           UUID           NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    contact_id        UUID           NOT NULL REFERENCES contacts(id) ON DELETE CASCADE,
    type              VARCHAR(10)    NOT NULL CHECK (type IN ('DEBT', 'CREDIT')),
    amount            DECIMAL(15, 2) NOT NULL CHECK (amount > 0),
    currency          VARCHAR(3)     NOT NULL DEFAULT 'USD',
    description       VARCHAR(255),
    due_date          DATE,
    is_settled        BOOLEAN        NOT NULL DEFAULT false,
    settled_at        TIMESTAMP,
    group_expense_id  UUID REFERENCES group_expenses(id) ON DELETE SET NULL,
    created_at        TIMESTAMP      NOT NULL DEFAULT NOW(),
    updated_at        TIMESTAMP      NOT NULL DEFAULT NOW()
);
```

**Semantics:**
- `DEBT` = I owe them (money to be given)
- `CREDIT` = They owe me (money to be received)
- Net balance with a contact = `SUM(credits) - SUM(debts)` where `is_settled = false`

---

### 9. Friend Groups Table

**Splitwise-style groups for shared expense management.**

```sql
CREATE TABLE friend_groups (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name            VARCHAR(100) NOT NULL,
    description     VARCHAR(255),
    icon            VARCHAR(50),
    color           VARCHAR(7),
    created_by      UUID         NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    currency        VARCHAR(3)   NOT NULL DEFAULT 'USD',
    created_at      TIMESTAMP    NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMP    NOT NULL DEFAULT NOW()
);
```

---

### 10. Friend Group Members Table

**Links users or external contacts to groups.**

```sql
CREATE TABLE friend_group_members (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id        UUID         NOT NULL REFERENCES friend_groups(id) ON DELETE CASCADE,
    user_id         UUID         REFERENCES users(id) ON DELETE CASCADE,
    contact_id      UUID         REFERENCES contacts(id) ON DELETE CASCADE,
    role            VARCHAR(20)  NOT NULL DEFAULT 'MEMBER'
                    CHECK (role IN ('ADMIN', 'MEMBER')),
    joined_at       TIMESTAMP    NOT NULL DEFAULT NOW(),

    -- XOR: must be either user OR contact, not both
    CONSTRAINT chk_member_identity CHECK (
        (user_id IS NOT NULL AND contact_id IS NULL) OR
        (user_id IS NULL AND contact_id IS NOT NULL)
    )
);
```

---

### 11. Group Expenses Table

**A shared expense within a friend group.**

```sql
CREATE TABLE group_expenses (
    id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id          UUID           NOT NULL REFERENCES friend_groups(id) ON DELETE CASCADE,
    paid_by_member_id UUID           NOT NULL REFERENCES friend_group_members(id) ON DELETE CASCADE,
    description       VARCHAR(255)   NOT NULL,
    total_amount      DECIMAL(15, 2) NOT NULL CHECK (total_amount > 0),
    currency          VARCHAR(3)     NOT NULL DEFAULT 'USD',
    split_strategy    VARCHAR(20)    NOT NULL DEFAULT 'EQUAL'
                      CHECK (split_strategy IN ('EQUAL', 'EXACT', 'PERCENTAGE')),
    expense_date      TIMESTAMP      NOT NULL DEFAULT NOW(),
    created_at        TIMESTAMP      NOT NULL DEFAULT NOW(),
    updated_at        TIMESTAMP      NOT NULL DEFAULT NOW()
);
```

**Split strategies:**
- `EQUAL` — Divide total equally among all members
- `EXACT` — Each member owes a specific amount
- `PERCENTAGE` — Each member owes a % of the total

---

### 12. Expense Splits Table

**Each member's share of a group expense.**

```sql
CREATE TABLE expense_splits (
    id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    group_expense_id  UUID           NOT NULL REFERENCES group_expenses(id) ON DELETE CASCADE,
    member_id         UUID           NOT NULL REFERENCES friend_group_members(id) ON DELETE CASCADE,
    owed_amount       DECIMAL(15, 2) NOT NULL CHECK (owed_amount >= 0),
    is_settled        BOOLEAN        NOT NULL DEFAULT false,
    settled_at        TIMESTAMP,
    created_at        TIMESTAMP      NOT NULL DEFAULT NOW()
);
```

---

## 🎯 Enumerations

```java
public enum TransactionType { INCOME, EXPENSE, TRANSFER }
public enum BudgetPeriod { DAILY, WEEKLY, MONTHLY, YEARLY }
public enum AllocationMode { HARD, SOFT }
public enum LedgerEntryType { DEBT, CREDIT }
public enum SplitStrategy { EQUAL, EXACT, PERCENTAGE }
public enum GroupMemberRole { ADMIN, MEMBER }
```

---

## 🔧 Database Triggers

### Partition-Aware Wallet Balance Trigger

The trigger automatically updates wallet partition balances on transaction insert/delete. When `allocation_mode = 'HARD'`, it blocks expenses that would cause the balance to go below zero.

```sql
CREATE OR REPLACE FUNCTION update_wallet_balance()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        IF NEW.type = 'INCOME' THEN
            UPDATE wallets SET balance = balance + NEW.amount, updated_at = NOW()
            WHERE id = NEW.wallet_id;
        ELSIF NEW.type = 'EXPENSE' THEN
            -- Enforce HARD allocation limit
            DECLARE wallet_record RECORD;
            BEGIN
                SELECT allocation_mode, allocated_amount, balance
                INTO wallet_record FROM wallets WHERE id = NEW.wallet_id;

                IF wallet_record.allocation_mode = 'HARD'
                   AND wallet_record.allocated_amount > 0
                   AND (wallet_record.balance - NEW.amount) < 0 THEN
                    RAISE EXCEPTION 'Transaction exceeds partition allocation (HARD limit)';
                END IF;
            END;
            UPDATE wallets SET balance = balance - NEW.amount, updated_at = NOW()
            WHERE id = NEW.wallet_id;
        END IF;
    ELSIF TG_OP = 'DELETE' THEN
        -- Reverse the balance change
        ...
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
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
├── V2__Create_Accounts_Table.sql
├── V3__Create_Wallets_Table.sql            (partitions)
├── V4__Create_Categories_Table.sql
├── V5__Create_Transactions_Table.sql       (+account_id)
├── V6__Create_Budgets_Table.sql            (+account_id)
├── V7__Create_Contacts_Table.sql
├── V8__Create_Ledger_Entries_Table.sql
├── V9__Create_Friend_Groups_Table.sql
├── V10__Create_Friend_Group_Members_Table.sql
├── V11__Create_Group_Expenses_Table.sql
├── V12__Create_Expense_Splits_And_FKs.sql
├── V13__Add_Triggers.sql
└── V14__Insert_System_Categories.sql
```

---

## 🧪 Sample Queries

### Get Account Balance (computed from partitions)

```sql
SELECT
    a.name AS account_name,
    SUM(w.balance) AS total_balance,
    a.currency
FROM accounts a
LEFT JOIN wallets w ON w.account_id = a.id
WHERE a.user_id = ?
GROUP BY a.id, a.name, a.currency;
```

### Get Partition Utilization

```sql
SELECT
    w.name AS partition_name,
    w.balance,
    w.allocated_amount,
    w.allocation_mode,
    CASE WHEN w.allocated_amount > 0
         THEN ROUND((w.balance / w.allocated_amount) * 100, 2)
         ELSE NULL END AS utilization_pct
FROM wallets w
WHERE w.account_id = ?
ORDER BY w.name;
```

### Net Balance With All Contacts (Ledger Summary)

```sql
SELECT
    c.name AS contact_name,
    SUM(CASE WHEN le.type = 'CREDIT' THEN le.amount ELSE 0 END) AS they_owe_me,
    SUM(CASE WHEN le.type = 'DEBT' THEN le.amount ELSE 0 END) AS i_owe_them,
    SUM(CASE WHEN le.type = 'CREDIT' THEN le.amount ELSE -le.amount END) AS net_balance
FROM ledger_entries le
JOIN contacts c ON c.id = le.contact_id
WHERE le.user_id = ? AND le.is_settled = false
GROUP BY c.id, c.name
ORDER BY net_balance DESC;
```

### Group Expense Settlement Summary

```sql
SELECT
    fgm.id AS member_id,
    COALESCE(u.first_name, c.name) AS member_name,
    SUM(es.owed_amount) FILTER (WHERE es.is_settled = false) AS total_unsettled
FROM friend_group_members fgm
LEFT JOIN users u ON u.id = fgm.user_id
LEFT JOIN contacts c ON c.id = fgm.contact_id
LEFT JOIN expense_splits es ON es.member_id = fgm.id
WHERE fgm.group_id = ?
GROUP BY fgm.id, u.first_name, c.name;
```

---

## 💡 Key Concepts

### Account Partitions (Disk Partition Analogy)

```
┌──────────────────────────── Account: "Personal" ─────────────────────────────┐
│  Total Balance: ₹50,000 (computed)                                           │
│                                                                              │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐    │
│  │  🏠 Rent     │  │  🍔 Food    │  │  💰 Savings  │  │  🎮 Fun     │    │
│  │  ₹20,000     │  │  ₹12,000    │  │  ₹10,000     │  │  ₹8,000     │    │
│  │  HARD limit  │  │  SOFT limit │  │  HARD limit  │  │  SOFT limit │    │
│  └──────────────┘  └──────────────┘  └──────────────┘  └──────────────┘    │
└──────────────────────────────────────────────────────────────────────────────┘
```

### Debt/Credit Ledger Flow

```
User A adds expense → Creates ledger entries:
  - Contact "Bob": CREDIT ₹200 (Bob owes me)
  - Contact "Alice": CREDIT ₹200 (Alice owes me)

Bob settles → Mark ledger entry as settled
Alice partially settles → Create new DEBT entry for remainder
```

---

## 🎓 Learning Path

1. ✅ **Start here** — Implement 6 core financial tables + 6 ledger tables
2. ✅ Build CRUD operations for accounts and wallet partitions
3. ✅ Implement basic authentication
4. ✅ Create transaction APIs (now partition-aware)
5. ✅ Add budget APIs (now account-scoped)
6. ✅ Implement contact management
7. ✅ Build ledger entry CRUD
8. ⏭️ **Then expand** — Friend groups, group expenses, expense splitting
9. ⏭️ **Advanced** — Net settlement calculation, group balance optimization

---

**Remember:** The partition system models how people actually think about money. The ledger module solves the universal problem of tracking "who owes whom." Together, they make SkyWallet uniquely powerful.