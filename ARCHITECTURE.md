# SkyWallet Architecture

## 🏛️ System Architecture Overview

SkyWallet follows a modular, layered architecture using NestJS framework principles:

```
┌─────────────────────────────────────────┐
│         Client Applications             │
│   (Web, Mobile, Desktop)                │
└─────────────────┬───────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────┐
│         API Gateway / Router            │
│   (Controllers + Guards + Pipes)        │
└─────────────────┬───────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────┐
│         Business Logic Layer            │
│   (Services + Business Rules)           │
└─────────────────┬───────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────┐
│         Data Access Layer               │
│   (Repositories + ORM)                  │
└─────────────────┬───────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────┐
│         Database                        │
│   (PostgreSQL / MongoDB)                │
└─────────────────────────────────────────┘
```

## 📦 Module Structure

The application will be organized into feature modules:

```
src/
├── main.ts                    # Application bootstrap
├── app.module.ts             # Root module
│
├── common/                    # Shared utilities
│   ├── decorators/           # Custom decorators
│   ├── filters/              # Exception filters
│   ├── guards/               # Auth & role guards
│   ├── interceptors/         # Request/response interceptors
│   ├── pipes/                # Validation pipes
│   └── middleware/           # Custom middleware
│
├── config/                    # Configuration
│   ├── database.config.ts
│   ├── jwt.config.ts
│   └── app.config.ts
│
├── modules/                   # Feature modules
│   │
│   ├── auth/                 # Authentication & Authorization
│   │   ├── auth.module.ts
│   │   ├── auth.controller.ts
│   │   ├── auth.service.ts
│   │   ├── strategies/
│   │   └── dto/
│   │
│   ├── users/                # User management
│   │   ├── users.module.ts
│   │   ├── users.controller.ts
│   │   ├── users.service.ts
│   │   ├── entities/
│   │   └── dto/
│   │
│   ├── wallets/              # Wallet management
│   │   ├── wallets.module.ts
│   │   ├── wallets.controller.ts
│   │   ├── wallets.service.ts
│   │   ├── entities/
│   │   └── dto/
│   │
│   ├── transactions/         # Transaction logging
│   │   ├── transactions.module.ts
│   │   ├── transactions.controller.ts
│   │   ├── transactions.service.ts
│   │   ├── entities/
│   │   └── dto/
│   │
│   ├── categories/           # Expense categories
│   │   ├── categories.module.ts
│   │   ├── categories.controller.ts
│   │   ├── categories.service.ts
│   │   ├── entities/
│   │   └── dto/
│   │
│   ├── budgets/              # Budget management
│   │   ├── budgets.module.ts
│   │   ├── budgets.controller.ts
│   │   ├── budgets.service.ts
│   │   ├── entities/
│   │   └── dto/
│   │
│   ├── analytics/            # Analytics & insights
│   │   ├── analytics.module.ts
│   │   ├── analytics.controller.ts
│   │   ├── analytics.service.ts
│   │   └── dto/
│   │
│   ├── notifications/        # Notification system
│   │   ├── notifications.module.ts
│   │   ├── notifications.controller.ts
│   │   ├── notifications.service.ts
│   │   └── dto/
│   │
│   ├── receipts/             # Receipt management & OCR
│   │   ├── receipts.module.ts
│   │   ├── receipts.controller.ts
│   │   ├── receipts.service.ts
│   │   └── dto/
│   │
│   └── reports/              # Report generation
│       ├── reports.module.ts
│       ├── reports.controller.ts
│       ├── reports.service.ts
│       └── dto/
│
└── database/                  # Database related
    ├── migrations/           # DB migrations
    └── seeds/                # Seed data
```

## 🔐 Security Layers

1. **Authentication**: JWT-based authentication
2. **Authorization**: Role-based access control (RBAC)
3. **Validation**: DTO validation with class-validator
4. **Rate Limiting**: Throttler for API protection
5. **CORS**: Cross-origin resource sharing configuration
6. **Helmet**: Security headers

## 🗄️ Database Design

### Core Entities

- **User**: User accounts and profiles
- **Wallet**: Multiple wallets per user
- **Transaction**: Income and expense records
- **Category**: Transaction categories
- **Budget**: Budget allocations
- **Tag**: Flexible tagging system
- **Receipt**: Receipt metadata and images
- **Notification**: User notifications

### Relationships

- User → Wallets (1:Many)
- Wallet → Transactions (1:Many)
- Transaction → Category (Many:1)
- Transaction → Tags (Many:Many)
- User → Budgets (1:Many)
- Transaction → Receipt (1:1)

## 🔄 Request Flow

```
Client Request
    ↓
Global Exception Filter
    ↓
Request Logger Interceptor
    ↓
Validation Pipe
    ↓
Authentication Guard
    ↓
Authorization Guard
    ↓
Controller
    ↓
Service (Business Logic)
    ↓
Repository/ORM
    ↓
Database
    ↓
Transform Interceptor
    ↓
Response to Client
```

## 🧪 Testing Strategy

- **Unit Tests**: Test individual services and utilities
- **Integration Tests**: Test module interactions
- **E2E Tests**: Test complete API endpoints
- **Coverage Target**: >80%

## 🚀 Deployment Architecture

```
┌──────────────────────────────────────┐
│         Load Balancer                │
└──────────────┬───────────────────────┘
               │
       ┌───────┴────────┐
       ▼                ▼
┌─────────────┐  ┌─────────────┐
│  App Node 1 │  │  App Node 2 │
└──────┬──────┘  └──────┬──────┘
       │                │
       └────────┬───────┘
                ▼
     ┌──────────────────┐
     │   PostgreSQL     │
     │   (Primary)      │
     └──────────────────┘
                │
     ┌──────────┴────────┐
     ▼                   ▼
┌──────────┐      ┌──────────┐
│  Redis   │      │   S3     │
│  Cache   │      │  Storage │
└──────────┘      └──────────┘
```

## 📊 Scalability Considerations

1. **Horizontal Scaling**: Multiple app instances behind load balancer
2. **Caching**: Redis for frequently accessed data
3. **Database**: Connection pooling and read replicas
4. **File Storage**: Cloud storage (S3) for receipts
5. **Queue System**: Bull/RabbitMQ for background jobs
6. **Monitoring**: Health checks and metrics

## 🔌 External Integrations

- **OCR Service**: Tesseract or cloud OCR API
- **Email Service**: SendGrid/AWS SES
- **Storage**: AWS S3 or similar
- **Analytics**: Custom implementation
- **AI/ML**: TensorFlow.js or external API for categorization
