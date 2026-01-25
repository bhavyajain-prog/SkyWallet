# SkyWallet - Personal Finance Management System

[![Java](https://img.shields.io/badge/Java-21-orange.svg)](https://openjdk.java.net/)
[![Spring Boot](https://img.shields.io/badge/Spring%20Boot-4.1.0-brightgreen.svg)](https://spring.io/projects/spring-boot)
[![License](https://img.shields.io/badge/License-Private-red.svg)]()

> A production-ready expense tracking and financial management REST API built with Spring Boot 4.1 and Java 21.

## 📋 Project Overview

SkyWallet is a comprehensive personal finance management system that helps users track expenses, manage multiple wallets, set budgets, and gain insights into their spending patterns. This is the backend API service that powers web, mobile, and desktop applications.

### Key Capabilities

- 💰 **Multi-Wallet Management** - Handle multiple accounts (personal, shared, savings, business)
- 📊 **Transaction Tracking** - Record income, expenses, and transfers with categorization
- 🏷️ **Smart Tagging & Categorization** - Organize transactions with tags and categories
- 📈 **Budget Management** - Set budgets per category/wallet with threshold alerts
- 🔄 **Recurring Transactions** - Automate recurring bills and income
- 📸 **Receipt Management** - Store receipts with OCR support for data extraction
- 🔔 **Notifications** - Get alerts for budget limits, bill reminders, and spending patterns
- 📱 **Multi-Device Sync** - Session management for seamless cross-device experience
- 👥 **Shared Wallets** - Collaborate on household or team budgets
- 📉 **Analytics & Insights** - Generate spending reports and trends

## 🚀 Quick Start

### Prerequisites

- **Java 21** or higher ([Download](https://adoptium.net/))
- **Maven 3.9+** (included via wrapper)
- **PostgreSQL 14+** (for production) or H2 (for development)
- **Git**

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd SkyWallet

# Checkout development branch
git checkout development

# Build the project
./mvnw clean install

# Run the application
./mvnw spring-boot:run
```

The API will be available at `http://localhost:8080`

### Verify Installation

```bash
# Health check
curl http://localhost:8080/actuator/health

# Expected response: {"status":"UP"}
```

## 📚 Documentation

| Document                                     | Description                                 |
| -------------------------------------------- | ------------------------------------------- |
| [QUICK_START.md](QUICK_START.md)             | Get running in 5 minutes ⚡                 |
| [ARCHITECTURE.md](ARCHITECTURE.md)           | System design and layered architecture 🏗️   |
| [DATABASE_DESIGN.md](DATABASE_DESIGN.md)     | Database schema and entity relationships 🗄️ |
| [DEVELOPMENT_GUIDE.md](DEVELOPMENT_GUIDE.md) | Development workflow and best practices 🛠️  |
| [API_STANDARDS.md](API_STANDARDS.md)         | API design standards and conventions 📝     |
| [FEATURES.md](FEATURES.md)                   | Feature requirements and roadmap ✨         |
| [MIGRATION_NOTES.md](MIGRATION_NOTES.md)     | NestJS to Spring Boot migration notes 🔄    |

## 🏗️ Technology Stack

### Core Framework

- **Spring Boot 4.1.0** - Latest Spring Boot with Java 21 support
- **Java 21** - Modern Java with virtual threads and pattern matching
- **Maven** - Dependency management and build tool

### Planned Integrations

- **Spring Data JPA** - Database access and ORM
- **PostgreSQL** - Primary database
- **Spring Security** - Authentication and authorization
- **JWT** - Token-based authentication
- **Spring Validation** - Input validation
- **Lombok** - Reduce boilerplate code
- **MapStruct** - Object mapping
- **SpringDoc OpenAPI** - API documentation (Swagger)
- **Spring Boot Actuator** - Health checks and monitoring

## 📁 Project Structure

```
SkyWallet/
├── src/
│   ├── main/
│   │   ├── java/com/skywallet/         # Java source code
│   │   │   ├── SkyWalletApplication.java
│   │   │   ├── config/                 # Configuration classes
│   │   │   ├── controller/             # REST controllers
│   │   │   ├── service/                # Business logic
│   │   │   ├── repository/             # Data access
│   │   │   ├── model/                  # Entity models
│   │   │   ├── dto/                    # Data Transfer Objects
│   │   │   ├── exception/              # Custom exceptions
│   │   │   ├── security/               # Security config
│   │   │   └── util/                   # Utility classes
│   │   └── resources/
│   │       ├── application.properties  # Configuration
│   │       ├── application-dev.properties
│   │       ├── application-prod.properties
│   │       └── db/migration/           # Flyway migrations
│   └── test/
│       └── java/com/skywallet/         # Test classes
├── target/                             # Build output
├── .mvn/                               # Maven wrapper
├── pom.xml                             # Maven dependencies
├── mvnw, mvnw.cmd                      # Maven wrapper scripts
└── README.md                           # This file
```

## 🎯 Current Status

### ✅ Completed

- [x] Project initialized with Spring Boot 4.1.0 and Java 21
- [x] Maven configuration
- [x] Basic application structure
- [x] Documentation framework

### 🚧 In Progress

- [ ] Database configuration and connection
- [ ] Entity model implementation
- [ ] Repository layer
- [ ] Service layer
- [ ] REST API controllers
- [ ] Authentication & authorization
- [ ] Input validation
- [ ] Error handling
- [ ] Unit and integration tests

### 📋 Planned Features

See [FEATURES.md](FEATURES.md) for detailed feature requirements and implementation roadmap.

## 🔧 Configuration

Configuration is managed through Spring Boot's application.properties:

```properties
# Application
spring.application.name=SkyWallet
server.port=8080

# Database (to be configured)
spring.datasource.url=jdbc:postgresql://localhost:5432/skywallet_db
spring.datasource.username=your_username
spring.datasource.password=your_password

# JPA/Hibernate
spring.jpa.hibernate.ddl-auto=validate
spring.jpa.show-sql=true

# Flyway (Database migrations)
spring.flyway.enabled=true
```

See [DEVELOPMENT_GUIDE.md](DEVELOPMENT_GUIDE.md) for environment-specific configurations.

## 🧪 Testing

```bash
# Run all tests
./mvnw test

# Run specific test class
./mvnw test -Dtest=UserServiceTest

# Run with coverage
./mvnw test jacoco:report

# Integration tests
./mvnw verify
```

## 📦 Building

```bash
# Development build
./mvnw clean package

# Production build (skip tests)
./mvnw clean package -DskipTests

# Build Docker image (when Dockerfile is added)
./mvnw spring-boot:build-image
```

## 🚀 Deployment

```bash
# Run the JAR
java -jar target/skywallet-0.0.1-SNAPSHOT.jar

# With specific profile
java -jar -Dspring.profiles.active=prod target/skywallet-0.0.1-SNAPSHOT.jar

# With custom port
java -jar -Dserver.port=9090 target/skywallet-0.0.1-SNAPSHOT.jar
```

## 🔒 Security

- JWT-based authentication (to be implemented)
- Role-based access control (ADMIN, USER)
- Password encryption with BCrypt
- CORS configuration
- SQL injection prevention via JPA
- Input validation on all endpoints
- Rate limiting for API protection

## 📊 API Documentation

Once implemented, API documentation will be available at:

- Swagger UI: `http://localhost:8080/swagger-ui.html`
- OpenAPI Spec: `http://localhost:8080/v3/api-docs`

## 🤝 Contributing

1. Follow the coding standards in [DEVELOPMENT_GUIDE.md](DEVELOPMENT_GUIDE.md)
2. Write unit tests for new features
3. Update documentation as needed
4. Use conventional commit messages

## 📄 License

This project is private and unlicensed.

## 📞 Support

For questions or issues:

1. Check the [DEVELOPMENT_GUIDE.md](DEVELOPMENT_GUIDE.md)
2. Review the [ARCHITECTURE.md](ARCHITECTURE.md)
3. Consult the [Spring Boot Documentation](https://docs.spring.io/spring-boot/docs/current/reference/html/)

---

**Project Status:** In Development - Core infrastructure setup phase
**Last Updated:** January 2026
