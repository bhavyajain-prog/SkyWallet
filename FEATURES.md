# Features & Implementation Roadmap

## 🎯 Feature Overview

SkyWallet is designed as a comprehensive personal finance management system. This document outlines all planned features and their implementation priority.

## 🏗️ Implementation Phases

### Phase 1: Core Foundation ✅ (Current)

**Status:** In Progress  
**Timeline:** Weeks 1-2

- [x] Project setup with Spring Boot 4.1
- [x] Database schema design (v2 — accounts, partitions, ledger)
- [x] Documentation framework
- [x] Database migration setup (Flyway — 14 migrations)
- [x] Entity classes (12 entities, 6 enums)
- [x] Repository interfaces (12 repositories)
- [ ] Exception handling framework
- [ ] API response wrappers

### Phase 2: Authentication & User Management

**Status:** Not Started  
**Timeline:** Weeks 3-4

#### 2.1 User Registration & Authentication

- [ ] User registration endpoint
- [ ] Email validation
- [ ] Password hashing (BCrypt)
- [ ] JWT token generation
- [ ] Login endpoint
- [ ] Logout functionality
- [ ] Refresh token mechanism

#### 2.2 User Profile Management

- [ ] Get user profile
- [ ] Update user profile
- [ ] Change password
- [ ] Upload avatar
- [ ] User preferences (currency, timezone, locale)
- [ ] Account deletion

#### 2.3 Password Recovery

- [ ] Forgot password endpoint
- [ ] Reset password token generation
- [ ] Reset password endpoint
- [ ] Email notification service

### Phase 3: Account & Wallet Partition Management

**Status:** Schema Complete ✅ | API Not Started  
**Timeline:** Weeks 5-7

#### 3.1 Account Operations

- [x] Account entity & migration
- [ ] Create account
- [ ] List user accounts
- [ ] Get account details (with computed balance from partitions)
- [ ] Update account
- [ ] Delete account
- [ ] Set default account

#### 3.2 Wallet Partition Operations

- [x] Wallet entity refactored as partition (with account_id, allocated_amount, allocation_mode)
- [ ] Create partition within account
- [ ] List partitions for account
- [ ] Get partition details (balance, allocation, utilization %)
- [ ] Update partition (name, allocation, mode)
- [ ] Delete partition
- [ ] Set default partition per account
- [ ] Inter-partition transfers (within same account)

#### 3.3 Allocation Management

- [x] AllocationMode enum (HARD, SOFT)
- [x] HARD limit enforcement in DB trigger
- [ ] API to change allocation mode per partition
- [ ] API to resize partition allocations
- [ ] Validation: total allocations ≤ account balance

#### 3.4 Shared Wallet Collaboration (Future)

- [ ] Add wallet members
- [ ] Member permissions (viewer, editor, admin)
- [ ] Member invitation system
- [ ] Remove members
- [ ] Transfer ownership

### Phase 4: Transaction Management

**Status:** Not Started  
**Timeline:** Weeks 7-9

#### 4.1 Core Transaction Features

- [ ] Create transaction (income/expense)
- [ ] List transactions with pagination
- [ ] Get transaction details
- [ ] Update transaction
- [ ] Delete transaction
- [ ] Automatic wallet balance update

#### 4.2 Transaction Categorization

- [ ] System categories (predefined)
- [ ] User custom categories
- [ ] Category hierarchy (parent/child)
- [ ] Category icons and colors
- [ ] Auto-categorization suggestions

#### 4.3 Transaction Tagging

- [ ] Create tags
- [ ] Tag transactions
- [ ] Tag-based filtering
- [ ] Tag management

#### 4.4 Advanced Transaction Features

- [ ] Transaction transfers between wallets
- [ ] Split transactions
- [ ] Transaction location (GPS coordinates)
- [ ] Transaction notes and descriptions
- [ ] Exchange rate support
- [ ] Transaction search
- [ ] Bulk transaction import (CSV)

### Phase 5: Recurring Transactions

**Status:** Not Started  
**Timeline:** Week 10

- [ ] Create recurring transaction template
- [ ] Frequency options (daily, weekly, monthly, yearly)
- [ ] Automatic transaction generation (scheduled job)
- [ ] Edit recurring template
- [ ] Pause/resume recurring transactions
- [ ] End recurring transactions
- [ ] Recurring transaction history

### Phase 6: Budget Management

**Status:** Not Started  
**Timeline:** Weeks 11-12

#### 6.1 Budget Creation & Management

- [ ] Create budget (by category/wallet)
- [ ] Budget periods (daily, weekly, monthly, yearly)
- [ ] Budget limits
- [ ] Budget rollover feature
- [ ] Update budget
- [ ] Delete budget

#### 6.2 Budget Tracking

- [ ] Real-time budget utilization
- [ ] Budget alerts (threshold-based)
- [ ] Budget progress indicators
- [ ] Budget vs actual comparison
- [ ] Budget history

### Phase 7: Notifications System

**Status:** Not Started  
**Timeline:** Week 13

#### 7.1 Notification Types

- [ ] Budget limit alerts (80%, 100%, over budget)
- [ ] Bill reminders
- [ ] Recurring transaction notifications
- [ ] Low balance alerts
- [ ] Unusual spending alerts

#### 7.2 Notification Delivery

- [ ] In-app notifications
- [ ] Email notifications
- [ ] Push notifications (future)
- [ ] Notification preferences
- [ ] Mark as read/unread
- [ ] Notification history

### Phase 8: Receipt Management

**Status:** Not Started  
**Timeline:** Weeks 14-15

- [ ] Upload receipt images
- [ ] Link receipts to transactions
- [ ] Receipt storage (local/S3)
- [ ] Receipt thumbnail generation
- [ ] Receipt OCR integration
  - [ ] Merchant name extraction
  - [ ] Amount extraction
  - [ ] Date extraction
- [ ] Receipt search
- [ ] Receipt download

### Phase 9: Analytics & Insights

**Status:** Not Started  
**Timeline:** Weeks 16-18

#### 9.1 Basic Analytics

- [ ] Spending by category
- [ ] Income vs expenses
- [ ] Monthly spending trends
- [ ] Wallet balance history
- [ ] Top spending categories
- [ ] Average daily/monthly spending

#### 9.2 Advanced Analytics

- [ ] Year-over-year comparison
- [ ] Spending forecasting
- [ ] Budget adherence score
- [ ] Spending patterns detection
- [ ] Savings rate calculation
- [ ] Financial health score

#### 9.3 Reports

- [ ] Monthly summary report
- [ ] Category breakdown report
- [ ] Custom date range reports
- [ ] Export reports (PDF, CSV)
- [ ] Scheduled report generation
- [ ] Email report delivery

### Phase 10: Advanced Features

**Status:** Not Started  
**Timeline:** Weeks 19-22

#### 10.1 Data Import/Export

- [ ] CSV import
- [ ] Excel import
- [ ] PDF export
- [ ] Backup data export
- [ ] Data restore

#### 10.2 AI Features (Future)

- [ ] Automatic transaction categorization
- [ ] Spending prediction
- [ ] Budget recommendations
- [ ] Anomaly detection
- [ ] Smart savings suggestions

#### 10.3 Multi-Currency

- [ ] Currency conversion
- [ ] Real-time exchange rates
- [ ] Multi-currency wallets
- [ ] Currency preference per wallet

#### 10.4 Goals & Savings

- [ ] Savings goals
- [ ] Goal progress tracking
- [ ] Goal milestones
- [ ] Goal achievement notifications

### Phase 11: Debt/Credit Ledger 🆕

**Status:** Schema Complete ✅ | API Not Started  
**Timeline:** Weeks 23-25

#### 11.1 Contact Management

- [x] Contact entity & migration
- [x] Contact-to-user linking (linked_user_id)
- [ ] Create contact
- [ ] List contacts
- [ ] Search contacts
- [ ] Update contact
- [ ] Delete contact
- [ ] Auto-link when contact email matches a SkyWallet user

#### 11.2 Ledger Entry Management

- [x] LedgerEntry entity & migration (DEBT/CREDIT types)
- [ ] Create debt entry ("I owe them")
- [ ] Create credit entry ("They owe me")
- [ ] List all entries per contact
- [ ] List all unsettled entries
- [ ] Settle an entry (mark paid)
- [ ] Partial settlement
- [ ] Net balance calculation per contact
- [ ] Total debts/credits dashboard

#### 11.3 Settlement Features

- [ ] Settle up with a contact (mark all entries settled)
- [ ] Settlement history
- [ ] Due date reminders
- [ ] Overdue alerts

### Phase 12: Friend Groups & Expense Splitting 🆕

**Status:** Schema Complete ✅ | API Not Started  
**Timeline:** Weeks 26-28

#### 12.1 Group Management

- [x] FriendGroup entity & migration
- [x] FriendGroupMember entity with XOR constraint (user OR contact)
- [ ] Create group
- [ ] Add members (users or contacts)
- [ ] Remove members
- [ ] List user's groups
- [ ] Group admin management

#### 12.2 Group Expenses

- [x] GroupExpense entity & migration
- [x] ExpenseSplit entity & migration
- [x] Split strategies: EQUAL, EXACT, PERCENTAGE
- [ ] Add group expense
- [ ] Auto-calculate equal splits
- [ ] Custom splits (exact amounts / percentages)
- [ ] Mark individual splits as settled
- [ ] Group expense history

#### 12.3 Settlement & Simplification

- [ ] Net settlement calculation across group
- [ ] Debt simplification algorithm (minimize transactions)
- [ ] "Settle up" per member
- [ ] Auto-create ledger entries from group expenses
- [ ] Group balance summary

## 📊 Feature Details

### 🔐 Authentication Features

**User Registration**

- Email-based registration
- Password strength validation
- Email verification
- Terms acceptance

**Login**

- Email + password authentication
- JWT token generation (1 hour expiry)
- Refresh token (30 days)
- Device tracking
- Session management

**Security**

- Password hashing (BCrypt)
- JWT blacklisting on logout
- Session expiry
- Failed login attempt tracking
- Account lockout after multiple failures

### 💰 Transaction Features

**Transaction Types**

- **Income**: Salary, freelance, investment returns, gifts
- **Expense**: Food, transport, shopping, bills, etc.
- **Transfer**: Between wallets

**Transaction Properties**

- Amount (decimal, 2 precision)
- Currency (ISO 4217 codes)
- Description
- Notes
- Category
- Tags (multiple)
- Date & time
- Location (optional)
- Receipt (optional)
- Status (pending, completed, cancelled, failed)

**Filtering & Search**

- By date range
- By amount range
- By type (income/expense/transfer)
- By category
- By tags
- By wallet
- By status
- By description (full-text search)

### 📈 Budget Features

**Budget Types**

- Category-based budgets
- Wallet-based budgets
- Overall spending limit

**Budget Periods**

- Daily
- Weekly
- Monthly
- Quarterly
- Yearly

**Budget Alerts**

- 50% threshold warning
- 80% threshold warning
- 100% reached
- Over budget alert

### 🔔 Notification Features

**Notification Channels**

- In-app (real-time)
- Email
- Push notifications (mobile app)

**User Preferences**

- Enable/disable by type
- Quiet hours
- Frequency settings
- Delivery channel preferences

## 🎨 UI/UX Considerations (Frontend)

While this is a backend API, these features should support frontend needs:

**Dashboard**

- Total balance across wallets
- Recent transactions
- Budget status
- Quick actions
- Spending chart

**Transaction List**

- Infinite scroll
- Pull to refresh
- Swipe actions
- Quick filters

**Analytics**

- Interactive charts
- Date range selector
- Category drill-down
- Export options

## 🔮 Future Enhancements (Post-MVP)

### Phase 11+: Extended Features

**Investment Tracking**

- Stock portfolio
- Crypto holdings
- Investment returns
- Portfolio analytics

**Bill Management**

- Bill tracking
- Due date reminders
- Auto-payment integration

**Merchant Integration**

- Merchant directory
- Merchant-based insights
- Loyalty programs

**Social Features**

- Expense splitting with friends
- Group expenses
- Settle up functionality

**Advanced AI**

- Conversational AI assistant
- Voice commands
- Predictive analytics
- Personalized insights

**Integration APIs**

- Bank account sync
- Credit card integration
- Payment gateway integration
- Accounting software export

## 📋 Technical Requirements

### Performance

- API response time < 200ms (95th percentile)
- Support 1000 concurrent users
- Database query optimization
- Caching strategy (Redis)

### Security

- HTTPS only
- API rate limiting
- Input validation
- SQL injection prevention
- XSS protection
- CSRF protection

### Scalability

- Horizontal scaling support
- Database connection pooling
- Async processing for heavy operations
- Message queue for notifications

### Monitoring

- Application metrics
- Error tracking
- Performance monitoring
- User analytics

## ✅ Definition of Done

Each feature is considered complete when:

- [ ] Implementation matches requirements
- [ ] Unit tests written (>80% coverage)
- [ ] Integration tests written
- [ ] API documented (Swagger)
- [ ] Code reviewed
- [ ] Manual testing completed
- [ ] Performance acceptable
- [ ] Security review passed

---

**Note:** This roadmap is flexible and may be adjusted based on priorities, feedback, and technical discoveries during implementation.
