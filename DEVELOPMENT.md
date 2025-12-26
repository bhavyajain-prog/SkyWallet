# Development Guide

## 🛠️ Setup for Development

### 1. Clone and Install

```bash
# Clone the repository
git clone <repository-url>
cd SkyWallet

# Install dependencies
npm install
```

### 2. Environment Setup

```bash
# Copy environment template
cp .env.example .env

# Edit .env with your local configuration
nano .env
```

### 3. Database Setup

```bash
# Make sure PostgreSQL is running
sudo systemctl start postgresql

# Create database
createdb skywallet_db

# Run migrations (once implemented)
npm run migration:run
```

### 4. Start Development Server

```bash
# Start with hot-reload
npm run start:dev

# The API will be available at http://localhost:3000/api/v1
```

## 📁 Project Structure Explained

### Root Level Files

- **package.json**: Lists all dependencies and npm scripts
- **tsconfig.json**: TypeScript compiler configuration
- **nest-cli.json**: NestJS CLI settings
- **eslint.config.mjs**: Code linting rules
- **.env**: Environment variables (not committed to git)
- **.gitignore**: Files to exclude from version control

### Source Code Organization

#### `/src` - Main Application Code

- **main.ts**: Application entry point, bootstraps the NestJS app
- **app.module.ts**: Root module that imports all feature modules
- **app.controller.ts**: Basic controller (can be used for health checks)
- **app.service.ts**: Basic service

#### `/src/config` - Configuration Management

Contains configuration services and modules for managing environment variables and app settings.

#### `/src/common` - Shared Code

- **decorators/**: Custom decorators (e.g., @CurrentUser)
- **filters/**: Exception filters for error handling
- **guards/**: Route guards (authentication, authorization)
- **interceptors/**: Request/response interceptors
- **pipes/**: Custom validation pipes

#### `/src/modules` - Feature Modules

Each feature is organized as a module containing:

- **module.ts**: Module definition
- **controller.ts**: HTTP endpoints
- **service.ts**: Business logic
- **dto/**: Data Transfer Objects for validation
- **entities/**: Database models

### Testing Structure

- **/test**: End-to-end tests
- **/\*.spec.ts**: Unit tests (located next to source files)

## 🏗️ Creating a New Module

Use NestJS CLI to generate module scaffolding:

```bash
# Generate a complete module with controller, service, and tests
nest generate resource modules/wallet

# Individual components
nest generate module modules/wallet
nest generate controller modules/wallet
nest generate service modules/wallet
```

## 🔧 Common Development Tasks

### Creating a New Endpoint

1. **Define DTO** (Data Transfer Object):

```typescript
// src/modules/wallet/dto/create-wallet.dto.ts
export class CreateWalletDto {
  @IsString()
  @IsNotEmpty()
  name: string;

  @IsNumber()
  @IsOptional()
  initialBalance?: number;
}
```

2. **Add Controller Method**:

```typescript
// src/modules/wallet/wallet.controller.ts
@Post()
async create(@Body() createWalletDto: CreateWalletDto) {
  return this.walletService.create(createWalletDto);
}
```

3. **Implement Service Logic**:

```typescript
// src/modules/wallet/wallet.service.ts
async create(createWalletDto: CreateWalletDto) {
  // Business logic here
  return await this.walletRepository.save(createWalletDto);
}
```

### Running Tests

```bash
# Unit tests
npm run test

# Watch mode for development
npm run test:watch

# E2E tests
npm run test:e2e

# Coverage report
npm run test:cov
```

### Code Quality

```bash
# Format code
npm run format

# Lint and fix issues
npm run lint

# Type check
npx tsc --noEmit
```

## 🐛 Debugging

### VS Code Debugging

Add to `.vscode/launch.json`:

```json
{
  "type": "node",
  "request": "launch",
  "name": "Debug NestJS",
  "runtimeExecutable": "npm",
  "runtimeArgs": ["run", "start:debug"],
  "console": "integratedTerminal"
}
```

### Logging

```typescript
import { Logger } from '@nestjs/common';

export class MyService {
  private readonly logger = new Logger(MyService.name);

  someMethod() {
    this.logger.log('Info message');
    this.logger.error('Error message');
    this.logger.warn('Warning message');
    this.logger.debug('Debug message');
  }
}
```

## 📚 Key NestJS Concepts

### Modules

Modules organize code into cohesive blocks. Each module can import other modules and export providers.

### Controllers

Handle HTTP requests and return responses. Use decorators like @Get(), @Post(), @Put(), @Delete().

### Services (Providers)

Contain business logic. Injected into controllers using dependency injection.

### DTOs

Define the shape of data for validation. Use class-validator decorators.

### Guards

Protect routes (authentication, authorization). Execute before route handler.

### Interceptors

Transform request/response data or add extra logic (logging, caching).

### Pipes

Validate and transform input data before reaching route handler.

## 🔐 Authentication Flow (To Be Implemented)

```
Client → POST /api/v1/auth/login
    ↓
AuthController receives credentials
    ↓
AuthService validates user
    ↓
Generate JWT token
    ↓
Return token to client
    ↓
Client includes token in header: Authorization: Bearer <token>
    ↓
JwtAuthGuard validates token
    ↓
Route handler executes
```

## 📦 Adding New Dependencies

```bash
# Install runtime dependency
npm install package-name

# Install dev dependency
npm install -D package-name

# Common packages you might need:
npm install @nestjs/typeorm typeorm pg  # Database
npm install @nestjs/jwt @nestjs/passport passport passport-jwt  # Auth
npm install class-validator class-transformer  # Validation
npm install @nestjs/config  # Configuration
npm install bcrypt  # Password hashing
```

## 🚀 Deployment Preparation

```bash
# Build for production
npm run build

# The compiled code will be in /dist directory

# Start production server
npm run start:prod
```

## 📝 Best Practices

1. **Always validate input** using DTOs and class-validator
2. **Use dependency injection** for loose coupling
3. **Write tests** for critical business logic
4. **Handle errors properly** with exception filters
5. **Use environment variables** for configuration
6. **Follow naming conventions**:
   - Files: kebab-case (user-wallet.service.ts)
   - Classes: PascalCase (UserWalletService)
   - Variables/Functions: camelCase (getUserWallet)
7. **Keep controllers thin** - move logic to services
8. **Use TypeScript strictly** - enable strict mode
9. **Document your APIs** with Swagger (to be added)
10. **Keep modules focused** - single responsibility

## 🆘 Troubleshooting

### Port Already in Use

```bash
# Find and kill process using port 3000
lsof -ti:3000 | xargs kill -9
```

### Module Not Found Errors

```bash
# Clear cache and reinstall
rm -rf node_modules package-lock.json
npm install
```

### Database Connection Issues

Check:

1. PostgreSQL is running
2. Database exists
3. Credentials in .env are correct
4. Port 5432 is not blocked

## 📖 Learning Resources

- [NestJS Documentation](https://docs.nestjs.com/)
- [TypeScript Handbook](https://www.typescriptlang.org/docs/)
- [Node.js Best Practices](https://github.com/goldbergyoni/nodebestpractices)
