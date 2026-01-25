# Quick Start Guide

## ⚡ Get Running in 5 Minutes!

This guide will get you from zero to a running SkyWallet API server in just a few minutes.

## 📋 Prerequisites Checklist

Before starting, ensure you have:

- [ ] **Java 21** installed ([Download](https://adoptium.net/))
- [ ] **PostgreSQL 14+** installed and running
- [ ] **Git** installed
- [ ] **Terminal/Command Prompt** open

### Verify Prerequisites

```bash
# Check Java version
java -version
# Expected: openjdk version "21.x.x"

# Check PostgreSQL
psql --version
# Expected: psql (PostgreSQL) 14.x or higher

# Check Git
git --version
```

## 🚀 Setup Steps

### Step 1: Clone the Repository

```bash
git clone <repository-url>
cd SkyWallet
git checkout development
```

### Step 2: Create Database

```bash
# Connect to PostgreSQL
psql -U postgres

# Create database
CREATE DATABASE skywallet_db;

# Create user (optional, or use postgres user)
CREATE USER skywallet WITH ENCRYPTED PASSWORD 'skywallet123';
GRANT ALL PRIVILEGES ON DATABASE skywallet_db TO skywallet;

# Exit PostgreSQL
\q
```

### Step 3: Configure Application

Create `src/main/resources/application-dev.properties`:

```properties
# Database
spring.datasource.url=jdbc:postgresql://localhost:5432/skywallet_db
spring.datasource.username=skywallet
spring.datasource.password=skywallet123

# JPA
spring.jpa.hibernate.ddl-auto=validate
spring.jpa.show-sql=true

# Flyway
spring.flyway.enabled=true

# Server
server.port=8080
```

### Step 4: Build the Project

```bash
# Build using Maven wrapper (no Maven installation needed!)
./mvnw clean install

# This will download dependencies and build the project
# First run may take 2-3 minutes
```

### Step 5: Run the Application

```bash
# Start the server
./mvnw spring-boot:run

# Or with dev profile
./mvnw spring-boot:run -Dspring-boot.run.profiles=dev
```

**Wait for this message:**

```
Started SkyWalletApplication in X.XXX seconds
```

### Step 6: Verify It's Running

Open a new terminal and test:

```bash
# Health check
curl http://localhost:8080/actuator/health

# Expected response:
# {"status":"UP"}
```

## 🎉 Success!

Your SkyWallet API is now running at `http://localhost:8080`

## 🧪 What's Next?

### 1. Explore the API (Once Endpoints Are Implemented)

```bash
# Register a user
curl -X POST http://localhost:8080/api/v1/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "password": "SecurePass123!",
    "firstName": "John",
    "lastName": "Doe"
  }'

# Login
curl -X POST http://localhost:8080/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "password": "SecurePass123!"
  }'

# Save the token from the response, then:

# Create a wallet
curl -X POST http://localhost:8080/api/v1/wallets \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -d '{
    "name": "My Main Wallet",
    "type": "PERSONAL",
    "currency": "USD",
    "initialBalance": 1000.00
  }'
```

### 2. Access API Documentation

Once Swagger is configured:

```
http://localhost:8080/swagger-ui.html
```

### 3. View Application Logs

Logs are printed to console. Key things to watch:

- Database connections
- HTTP requests
- Errors and exceptions

### 4. Stop the Application

Press `Ctrl+C` in the terminal where the app is running.

## 🛠️ Common Issues

### Issue: Port 8080 Already in Use

**Solution:**

```bash
# Find the process using port 8080
lsof -i :8080

# Kill the process
kill -9 <PID>

# Or change the port in application.properties
server.port=9090
```

### Issue: Database Connection Failed

**Solution:**

1. Check PostgreSQL is running:

   ```bash
   sudo systemctl status postgresql  # Linux
   brew services list  # macOS
   ```

2. Verify database exists:

   ```bash
   psql -U postgres -l | grep skywallet_db
   ```

3. Check credentials in `application-dev.properties`

### Issue: Build Failed

**Solution:**

```bash
# Clean and rebuild
./mvnw clean install -U

# Or skip tests temporarily
./mvnw clean install -DskipTests
```

### Issue: Java Version Mismatch

**Solution:**

```bash
# Check Java version
java -version

# If wrong version, set JAVA_HOME:
export JAVA_HOME=/path/to/jdk-21

# Or use SDKMAN to manage Java versions:
sdk install java 21.0.1-tem
sdk use java 21.0.1-tem
```

## 📚 Next Steps

Now that you're running, dive deeper:

1. **[DEVELOPMENT_GUIDE.md](DEVELOPMENT_GUIDE.md)** - Learn development workflow
2. **[ARCHITECTURE.md](ARCHITECTURE.md)** - Understand the system design
3. **[API_STANDARDS.md](API_STANDARDS.md)** - Learn API conventions
4. **[FEATURES.md](FEATURES.md)** - See what's planned

## 💡 Development Tips

### Hot Reload (Spring DevTools)

Add to `pom.xml` for automatic restart on code changes:

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-devtools</artifactId>
    <scope>runtime</scope>
    <optional>true</optional>
</dependency>
```

### IDE Setup

**IntelliJ IDEA:**

1. Open project (File → Open → select `pom.xml`)
2. Wait for Maven import
3. Right-click `SkyWalletApplication.java` → Run

**VS Code:**

1. Install "Extension Pack for Java"
2. Install "Spring Boot Extension Pack"
3. Open folder
4. Run from Spring Boot Dashboard

### Database GUI Tools

- **pgAdmin** - Full-featured PostgreSQL GUI
- **DBeaver** - Universal database tool
- **DataGrip** - JetBrains database IDE

### API Testing Tools

- **Postman** - API client with collections
- **Insomnia** - Lightweight API client
- **curl** - Command line testing
- **HTTPie** - User-friendly curl alternative

## 🎯 Quick Commands Reference

```bash
# Build
./mvnw clean install

# Run
./mvnw spring-boot:run

# Run tests
./mvnw test

# Run specific test
./mvnw test -Dtest=UserServiceTest

# Check for dependency updates
./mvnw versions:display-dependency-updates

# Generate test coverage
./mvnw test jacoco:report

# Package for production
./mvnw clean package -DskipTests
```

## 🔍 Troubleshooting Commands

```bash
# Check Java classpath
./mvnw dependency:build-classpath

# Verify dependencies
./mvnw dependency:tree

# Clean everything
./mvnw clean
rm -rf target/

# Database connection test
psql -U skywallet -d skywallet_db -h localhost

# View PostgreSQL logs
sudo tail -f /var/log/postgresql/postgresql-14-main.log  # Linux
tail -f /usr/local/var/log/postgres.log  # macOS
```

## 📞 Getting Help

- Check [DEVELOPMENT_GUIDE.md](DEVELOPMENT_GUIDE.md) for detailed instructions
- Review [ARCHITECTURE.md](ARCHITECTURE.md) for system understanding
- Search error messages online (Stack Overflow is your friend!)
- Check Spring Boot documentation: https://docs.spring.io/spring-boot/

---

**Welcome to SkyWallet development! Happy coding! 🚀**
