# SkyWallet - Personal Finance Management System

A production-ready expense tracking and financial management API built with NestJS.

## 🎉 Project Setup Complete!

Everything is configured and ready to go! Choose your starting point:

- 🚀 **[QUICK_START.md](QUICK_START.md)** - Get running in 5 minutes
- 📖 **[PROJECT_EXPLANATION.md](PROJECT_EXPLANATION.md)** - Understand everything in detail
- 🛠️ **[DEVELOPMENT.md](DEVELOPMENT.md)** - Development workflow guide
- 🏗️ **[ARCHITECTURE.md](ARCHITECTURE.md)** - System design
- ✨ **[FEATURES.md](FEATURES.md)** - What we're building
- ✅ **[SETUP_COMPLETE.md](SETUP_COMPLETE.md)** - Setup summary

## 📋 Project Overview

SkyWallet is a comprehensive personal finance management system that helps users track expenses, manage multiple wallets, set budgets, and gain insights into their spending patterns.

## 🏗️ Project Structure

```
SkyWallet/
├── src/                      # Source code
│   ├── main.ts              # Application entry point
│   ├── app.module.ts        # Root module
│   ├── app.controller.ts    # Base controller
│   └── app.service.ts       # Base service
├── test/                     # E2E tests
├── postman/                  # API documentation & testing
│   ├── collections/         # Postman collection files
│   ├── environments/        # Environment variables for Postman
│   └── globals/             # Global Postman settings
├── dist/                     # Compiled output (generated)
├── node_modules/            # Dependencies (generated)
├── package.json             # Project dependencies & scripts
├── tsconfig.json            # TypeScript configuration
├── nest-cli.json            # NestJS CLI configuration
└── eslint.config.mjs        # ESLint configuration
```

## 🚀 Getting Started

### Prerequisites

- Node.js (v18 or higher)
- npm or yarn
- PostgreSQL/MongoDB (for production)

### Installation

```bash
# Install dependencies
npm install

# Set up environment variables
cp .env.example .env
# Edit .env with your configuration
```

### Development

```bash
# Start development server with hot-reload
npm run start:dev

# Start in debug mode
npm run start:debug
```

### Production

```bash
# Build the project
npm run build

# Start production server
npm run start:prod
```

### Testing

```bash
# Run unit tests
npm run test

# Run e2e tests
npm run test:e2e

# Run tests with coverage
npm run test:cov
```

### Code Quality

```bash
# Format code
npm run format

# Lint code
npm run lint
```

## 🎯 Core Features

See [FEATURES.md](FEATURES.md) for a complete list of planned features including:

- Transaction logging & categorization
- Multi-wallet management
- Budget tracking & alerts
- Analytics & insights
- Receipt OCR
- Multi-device sync
- AI-powered expense categorization

## 📝 API Documentation

API documentation is available via Postman collections in the `/postman` directory.

## 🔧 Technology Stack

- **Framework**: NestJS (Node.js)
- **Language**: TypeScript
- **Testing**: Jest
- **Code Quality**: ESLint + Prettier
- **API Testing**: Postman

## 📦 NPM Scripts

| Script               | Description                           |
| -------------------- | ------------------------------------- |
| `npm run start`      | Start the application                 |
| `npm run start:dev`  | Start with hot-reload for development |
| `npm run start:prod` | Start production build                |
| `npm run build`      | Build the project                     |
| `npm run test`       | Run unit tests                        |
| `npm run test:e2e`   | Run end-to-end tests                  |
| `npm run lint`       | Lint and fix code                     |
| `npm run format`     | Format code with Prettier             |

## 🌍 Environment Variables

Create a `.env` file in the root directory:

```env
# Application
NODE_ENV=development
PORT=3000

# Database
DATABASE_URL=postgresql://user:password@localhost:5432/skywallet

# JWT
JWT_SECRET=your-secret-key
JWT_EXPIRES_IN=7d

# File Upload
MAX_FILE_SIZE=5242880
```

## 📄 License

UNLICENSED - Private project

## 👨‍💻 Development Status

This project is currently in initial setup phase. Core features are being implemented.
