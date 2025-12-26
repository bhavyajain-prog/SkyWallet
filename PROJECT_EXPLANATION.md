# SkyWallet - Complete Project Explanation

## 📌 What is SkyWallet?

SkyWallet is a **personal finance management system** - an API backend that helps users track their expenses, manage multiple wallets, set budgets, and analyze their spending patterns. Think of it as the backend for an app like Mint or YNAB (You Need A Budget).

## 🎯 What You're Building

A **RESTful API** that will:

- Let users create accounts and log in securely
- Track income and expenses across multiple wallets
- Categorize transactions automatically
- Set budgets and send alerts when exceeded
- Generate spending reports and analytics
- Handle receipt images with OCR
- Sync data across multiple devices

## 🛠️ Technology Stack Explained

### NestJS Framework

**What it is**: A modern Node.js framework for building scalable server-side applications
**Why we use it**:

- Built with TypeScript (type safety)
- Well-structured and organized code
- Dependency injection for easy testing
- Large ecosystem of packages

### TypeScript

**What it is**: JavaScript with type checking
**Why we use it**:

- Catches errors before runtime
- Better IDE support (autocomplete)
- More maintainable code
- Industry standard for large projects

### PostgreSQL (Database - to be added)

**What it is**: Powerful relational database
**Why we use it**:

- Reliable and ACID compliant
- Good for financial data
- Supports complex queries
- Free and open source

## 📂 Current Project Structure

```
SkyWallet/
│
├── 📄 Configuration Files (Root Level)
│   ├── package.json           → Project info & dependencies
│   ├── tsconfig.json          → TypeScript settings
│   ├── nest-cli.json          → NestJS CLI config
│   ├── eslint.config.mjs      → Code quality rules
│   ├── .prettierrc            → Code formatting rules
│   ├── .env                   → Environment variables (local)
│   ├── .env.example           → Environment template
│   └── .gitignore             → Files to exclude from git
│
├── 📚 Documentation
│   ├── README.md              → Project overview
│   ├── FEATURES.md            → Feature requirements
│   ├── ARCHITECTURE.md        → System design
│   ├── DEVELOPMENT.md         → Development guide
│   └── PROJECT_EXPLANATION.md → This file!
│
├── 📁 src/ (Application Code)
│   │
│   ├── 🚀 Core Files
│   │   ├── main.ts            → App entry point & bootstrap
│   │   ├── app.module.ts      → Root module
│   │   ├── app.controller.ts  → Base controller
│   │   └── app.service.ts     → Base service
│   │
│   ├── 📁 config/             → Configuration management
│   │   ├── config.module.ts   → Config module
│   │   └── config.service.ts  → Config service
│   │
│   ├── 📁 common/             → Shared utilities
│   │   ├── decorators/        → Custom decorators
│   │   ├── filters/           → Exception handlers
│   │   ├── guards/            → Auth & permission checks
│   │   ├── interceptors/      → Request/response modifiers
│   │   └── pipes/             → Input validators
│   │
│   └── 📁 modules/            → Feature modules (to be added)
│       ├── auth/              → Login & registration
│       ├── users/             → User management
│       ├── wallets/           → Wallet operations
│       ├── transactions/      → Income/expense tracking
│       ├── categories/        → Transaction categories
│       ├── budgets/           → Budget management
│       └── analytics/         → Reports & insights
│
├── 📁 test/                   → End-to-end tests
│   ├── app.e2e-spec.ts        → E2E test example
│   └── jest-e2e.json          → E2E test config
│
├── 📁 postman/                → API testing
│   ├── collections/           → Postman collections
│   ├── environments/          → Environment configs
│   └── globals/               → Global variables
│
├── 📁 dist/                   → Compiled code (generated)
└── 📁 node_modules/           → Dependencies (generated)
```

## 🔍 File-by-File Explanation

### Configuration Files

#### `package.json`

**Purpose**: Defines project metadata and dependencies
**Key Sections**:

- `dependencies`: Packages needed to run the app
- `devDependencies`: Packages needed for development only
- `scripts`: Commands you can run (npm run start, etc.)

**Current dependencies**:

- `@nestjs/*`: Core NestJS packages
- `reflect-metadata`: Required for decorators
- `rxjs`: Reactive programming library

#### `tsconfig.json`

**Purpose**: Tells TypeScript how to compile your code
**Key Settings**:

- Target: ES2021 (modern JavaScript)
- Module: CommonJS (Node.js style)
- Strict: true (maximum type safety)

#### `.env`

**Purpose**: Stores environment-specific configuration
**Contains**:

- Database credentials
- API keys
- Port number
- JWT secrets
  **⚠️ Never commit this to git!** (already in .gitignore)

#### `.prettierrc`

**Purpose**: Automatic code formatting
**Settings**:

- Single quotes
- Semicolons
- 100 character line width
- 2 space indentation

### Source Code Files

#### `src/main.ts` - Application Entry Point

**What it does**:

1. Creates the NestJS application
2. Configures global middleware:
   - Sets API prefix (/api/v1)
   - Enables CORS (cross-origin requests)
   - Adds validation pipe (automatic input validation)
3. Starts the HTTP server on port 3000

**When it runs**: Every time you start the app

#### `src/app.module.ts` - Root Module

**What it does**:

- Central hub that imports all feature modules
- Currently empty, will grow as we add features

**Structure**:

```typescript
@Module({
  imports: [/* other modules go here */],
  controllers: [/* controllers */],
  providers: [/* services */],
})
```

#### `src/app.controller.ts` - Base Controller

**What it does**:

- Handles HTTP requests
- Currently has one GET / endpoint (returns "Hello World!")
- Can be used for health checks

**How it works**:

```typescript
@Controller()  // Makes this a controller
@Get()  // Handles GET requests
getHello() { return 'Hello World!'; }
```

#### `src/app.service.ts` - Base Service

**What it does**:

- Contains business logic
- Currently just returns a string
- Services are injected into controllers

### Configuration Module

#### `src/config/config.service.ts`

**Purpose**: Centralized access to environment variables
**Features**:

- Type-safe config access
- Default values
- Helper methods (getNumber, getBoolean)
- Environment checks (isProduction, isDevelopment)

**Usage**:

```typescript
const port = this.configService.getNumber('PORT', 3000);
```

### Common Utilities

#### `src/common/filters/all-exceptions.filter.ts`

**Purpose**: Catches all errors and formats them consistently
**What it does**:

1. Catches any exception thrown in the app
2. Extracts status code and message
3. Returns formatted JSON error response
4. Logs error for debugging

**Example Response**:

```json
{
  "statusCode": 404,
  "timestamp": "2025-12-14T10:30:00.000Z",
  "path": "/api/v1/wallets/999",
  "message": "Wallet not found"
}
```

#### `src/common/interceptors/logging.interceptor.ts`

**Purpose**: Logs all HTTP requests
**What it logs**:

- Request method (GET, POST, etc.)
- Request URL
- Response status code
- Response time in milliseconds

**Example Log**:

```
[HTTP] GET /api/v1/wallets 200 - 45ms
```

#### `src/common/interceptors/transform.interceptor.ts`

**Purpose**: Wraps all successful responses in a standard format
**Transforms**:

```typescript
// From
{ id: 1, name: "My Wallet" }

// To
{
  "data": { id: 1, name: "My Wallet" },
  "message": "Success",
  "timestamp": "2025-12-14T10:30:00.000Z"
}
```

## 🔄 Request Flow Explained

Let's trace what happens when a user makes a request:

```
1. HTTP Request arrives
   ↓
2. Logging Interceptor logs the request
   ↓
3. Validation Pipe validates input data
   ↓
4. Guard checks if user is authenticated (future)
   ↓
5. Controller receives the request
   ↓
6. Controller calls Service
   ↓
7. Service executes business logic
   ↓
8. Service returns data
   ↓
9. Transform Interceptor wraps response
   ↓
10. Response sent back to client

If error occurs at any step:
   → Exception Filter catches it
   → Formats error
   → Returns to client
```

## 🎨 Design Patterns Used

### 1. Module Pattern

**What**: Group related code into modules
**Why**: Organized, maintainable, reusable
**Example**: All wallet-related code in `wallets` module

### 2. Dependency Injection

**What**: Automatic injection of dependencies
**Why**: Loose coupling, easy testing
**Example**:

```typescript
constructor(private userService: UserService) {}
// UserService automatically provided by NestJS
```

### 3. DTO Pattern (Data Transfer Object)

**What**: Define shape of data for API endpoints
**Why**: Validation, documentation, type safety
**Example**:

```typescript
class CreateWalletDto {
  @IsString() name: string;
  @IsNumber() balance: number;
}
```

### 4. Repository Pattern (future)

**What**: Separate data access from business logic
**Why**: Easier to test, change database
**Example**: WalletRepository handles all DB operations

## 🚦 Development Workflow

### Adding a New Feature

Let's say you want to add "Wallets" feature:

1. **Generate Module**:

```bash
nest generate resource modules/wallets
```

2. **Create Entity** (database model):

```typescript
class Wallet {
  id: number;
  name: string;
  balance: number;
  userId: number;
}
```

3. **Create DTOs** (input validation):

```typescript
class CreateWalletDto {
  @IsString() name: string;
  @IsNumber() initialBalance: number;
}
```

4. **Implement Service** (business logic):

```typescript
async createWallet(dto: CreateWalletDto) {
  // Validate, save to DB, return wallet
}
```

5. **Add Controller Endpoint**:

```typescript
@Post()
create(@Body() dto: CreateWalletDto) {
  return this.walletService.createWallet(dto);
}
```

6. **Write Tests**:

```typescript
it('should create a wallet', async () => {
  const wallet = await service.create({...});
  expect(wallet.name).toBe('My Wallet');
});
```

## 🔐 Security Features (Current & Planned)

### Currently Implemented

- ✅ Input validation (ValidationPipe)
- ✅ Error handling (ExceptionFilter)
- ✅ CORS configuration
- ✅ Environment variable management

### To Be Implemented

- 🔜 JWT authentication
- 🔜 Password hashing (bcrypt)
- 🔜 Rate limiting
- 🔜 Helmet (security headers)
- 🔜 Role-based access control
- 🔜 SQL injection prevention (TypeORM)

## 📊 Database Design (Planned)

### Core Tables

```
users
├── id (PK)
├── email
├── password_hash
├── name
└── created_at

wallets
├── id (PK)
├── user_id (FK → users.id)
├── name
├── balance
├── currency
└── created_at

transactions
├── id (PK)
├── wallet_id (FK → wallets.id)
├── category_id (FK → categories.id)
├── amount
├── type (income/expense)
├── description
├── date
└── created_at

categories
├── id (PK)
├── name
├── type
└── icon

budgets
├── id (PK)
├── user_id (FK → users.id)
├── category_id (FK → categories.id)
├── amount
├── period (monthly/yearly)
└── created_at
```

## 🧪 Testing Strategy

### Unit Tests (\*.spec.ts)

**Test**: Individual functions/methods
**Location**: Next to source files
**Example**: wallet.service.spec.ts tests wallet service methods

### E2E Tests (test/\*.e2e-spec.ts)

**Test**: Complete API endpoints
**Location**: /test directory
**Example**: Test POST /wallets creates wallet in DB

### Coverage Goal: >80%

## 🚀 Next Steps

To start building the features, follow this order:

1. **Database Setup**
   - Install TypeORM and PostgreSQL
   - Create database connection
   - Set up migrations

2. **Authentication Module**
   - User registration
   - Login with JWT
   - Password hashing
   - Auth guards

3. **Users Module**
   - User profile management
   - Update user info
   - User preferences

4. **Wallets Module**
   - Create/read/update/delete wallets
   - Multiple wallets per user
   - Balance calculations

5. **Categories Module**
   - Predefined categories
   - Custom categories
   - Category icons

6. **Transactions Module**
   - Add income/expenses
   - Transaction history
   - Search and filter
   - Bulk import

7. **Budgets Module**
   - Set monthly budgets
   - Track budget usage
   - Alerts on overspending

8. **Analytics Module**
   - Monthly reports
   - Category breakdown
   - Spending trends
   - Forecasting

9. **Advanced Features**
   - Receipt OCR
   - AI categorization
   - Multi-currency support
   - Export to CSV/PDF

## 💡 Key Concepts to Understand

### 1. Decorators

**What**: Special syntax with @ that adds metadata
**Examples**:

- `@Controller()` - Makes a class a controller
- `@Get()` - Handles GET requests
- `@Injectable()` - Makes a class injectable
- `@IsString()` - Validates string input

### 2. Async/Await

**What**: Handles asynchronous operations
**Why**: Database operations, API calls take time
**Example**:

```typescript
async getWallet(id: number) {
  return await this.db.findOne(id);
}
```

### 3. Dependency Injection

**What**: NestJS automatically provides dependencies
**How**: Constructor parameters
**Example**:

```typescript
constructor(
  private walletService: WalletService,
  private configService: ConfigService,
) {}
// Both services automatically provided
```

## 📚 Important Commands

```bash
# Development
npm install              # Install dependencies
npm run start:dev        # Start with hot-reload
npm run build            # Build for production
npm run start:prod       # Run production build

# Code Quality
npm run lint             # Check code quality
npm run format           # Format code
npm run test             # Run tests
npm run test:cov         # Test coverage

# NestJS CLI
nest generate module <name>     # Generate module
nest generate controller <name> # Generate controller
nest generate service <name>    # Generate service
nest generate resource <name>   # Generate all above
```

## 🎓 Learning Path

1. **Understand NestJS Basics**
   - Modules, Controllers, Services
   - Dependency Injection
   - Decorators

2. **Learn TypeScript**
   - Types and Interfaces
   - Classes
   - Async/Await

3. **Database Integration**
   - TypeORM basics
   - Entities and Repositories
   - Migrations

4. **Authentication**
   - JWT tokens
   - Guards
   - Passport.js

5. **Testing**
   - Jest framework
   - Unit tests
   - E2E tests

6. **Advanced Topics**
   - Interceptors
   - Pipes
   - Custom decorators
   - Microservices

## 🆘 Common Issues & Solutions

### Port Already in Use

```bash
# Kill process on port 3000
lsof -ti:3000 | xargs kill -9
```

### Module Not Found

```bash
# Reinstall dependencies
rm -rf node_modules package-lock.json
npm install
```

### TypeScript Errors

```bash
# Check for errors
npx tsc --noEmit
```

## 📖 Resources

- [NestJS Docs](https://docs.nestjs.com/)
- [TypeScript Handbook](https://www.typescriptlang.org/docs/)
- [TypeORM Docs](https://typeorm.io/)
- [Postman Docs](https://learning.postman.com/)

---

**Remember**: This is a production-ready structure. Start simple, add features incrementally, write tests, and keep code clean!
