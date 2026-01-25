# API Design Standards

## 🎯 Overview

This document defines the REST API design standards for SkyWallet, ensuring consistency, predictability, and best practices across all endpoints.

## 📐 REST Principles

### Resource-Based URLs

```
Resource Collection:  /api/v1/wallets
Specific Resource:    /api/v1/wallets/{id}
Nested Resource:      /api/v1/wallets/{id}/transactions
Actions (rare):       /api/v1/wallets/{id}/transfer
```

### HTTP Methods

| Method | Purpose                 | Idempotent | Safe |
| ------ | ----------------------- | ---------- | ---- |
| GET    | Retrieve resource(s)    | ✅         | ✅   |
| POST   | Create new resource     | ❌         | ❌   |
| PUT    | Replace entire resource | ✅         | ❌   |
| PATCH  | Update partial resource | ❌         | ❌   |
| DELETE | Remove resource         | ✅         | ❌   |

### Status Codes

#### Success Codes

- `200 OK` - Successful GET, PUT, PATCH, DELETE
- `201 Created` - Successful POST, includes Location header
- `202 Accepted` - Request accepted, processing async
- `204 No Content` - Successful DELETE with no response body

#### Client Error Codes

- `400 Bad Request` - Invalid input, validation errors
- `401 Unauthorized` - Missing or invalid authentication
- `403 Forbidden` - Authenticated but lacks permission
- `404 Not Found` - Resource doesn't exist
- `409 Conflict` - Duplicate resource, business rule violation
- `422 Unprocessable Entity` - Validation failed
- `429 Too Many Requests` - Rate limit exceeded

#### Server Error Codes

- `500 Internal Server Error` - Unexpected server error
- `503 Service Unavailable` - Temporary unavailability

## 📋 Request Format

### Headers

```http
Content-Type: application/json
Accept: application/json
Authorization: Bearer {jwt_token}
X-Request-ID: {unique_id}  # For tracking
X-API-Version: 1  # API versioning
```

### Request Body (POST/PUT/PATCH)

```json
{
  "name": "My Savings Wallet",
  "type": "SAVINGS",
  "currency": "USD",
  "initialBalance": 1000.0
}
```

**Conventions:**

- Use camelCase for JSON properties
- Use ISO 8601 for dates: `2026-01-23T10:30:00Z`
- Use decimal strings for money: `"1000.50"`
- Use UUIDs for IDs: `"550e8400-e29b-41d4-a716-446655440000"`

### Query Parameters

#### Pagination

```
GET /api/v1/transactions?page=0&size=20&sort=transactionDate,desc
```

#### Filtering

```
GET /api/v1/transactions?type=EXPENSE&status=COMPLETED
GET /api/v1/transactions?minAmount=100&maxAmount=500
GET /api/v1/transactions?startDate=2026-01-01&endDate=2026-01-31
```

#### Search

```
GET /api/v1/transactions?search=grocery
```

#### Partial Response (Future)

```
GET /api/v1/wallets?fields=id,name,balance
```

## 📤 Response Format

### Success Response Structure

```json
{
  "success": true,
  "message": "Operation completed successfully",
  "data": {
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "name": "My Wallet",
    "balance": 1500.5,
    "currency": "USD",
    "createdAt": "2026-01-23T10:30:00Z"
  },
  "timestamp": "2026-01-23T10:30:00Z"
}
```

### List Response with Pagination

```json
{
  "success": true,
  "data": {
    "content": [
      { "id": "...", "name": "Wallet 1" },
      { "id": "...", "name": "Wallet 2" }
    ],
    "page": 0,
    "size": 20,
    "totalElements": 45,
    "totalPages": 3,
    "first": true,
    "last": false
  },
  "timestamp": "2026-01-23T10:30:00Z"
}
```

### Error Response Structure

```json
{
  "success": false,
  "error": {
    "code": "RESOURCE_NOT_FOUND",
    "message": "Wallet not found",
    "details": "Wallet with ID 550e8400-e29b-41d4-a716-446655440000 does not exist",
    "field": "id",
    "timestamp": "2026-01-23T10:30:00Z",
    "path": "/api/v1/wallets/550e8400-e29b-41d4-a716-446655440000"
  }
}
```

### Validation Error Response

```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Validation failed",
    "validationErrors": [
      {
        "field": "amount",
        "message": "Amount must be greater than 0",
        "rejectedValue": "-10.50"
      },
      {
        "field": "currency",
        "message": "Currency must be a valid ISO 4217 code",
        "rejectedValue": "INVALID"
      }
    ],
    "timestamp": "2026-01-23T10:30:00Z",
    "path": "/api/v1/transactions"
  }
}
```

## 🔐 Authentication

### Login

```http
POST /api/v1/auth/login
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "securePassword123"
}
```

Response:

```json
{
  "success": true,
  "data": {
    "accessToken": "eyJhbGciOiJIUzI1NiIs...",
    "refreshToken": "eyJhbGciOiJIUzI1NiIs...",
    "tokenType": "Bearer",
    "expiresIn": 3600,
    "user": {
      "id": "...",
      "email": "user@example.com",
      "firstName": "John",
      "role": "USER"
    }
  }
}
```

### Protected Endpoints

```http
GET /api/v1/wallets
Authorization: Bearer eyJhbGciOiJIUzI1NiIs...
```

### Token Refresh

```http
POST /api/v1/auth/refresh
Content-Type: application/json

{
  "refreshToken": "eyJhbGciOiJIUzI1NiIs..."
}
```

## 📊 API Endpoints

### Authentication

```
POST   /api/v1/auth/register      # Register new user
POST   /api/v1/auth/login         # Login
POST   /api/v1/auth/logout        # Logout
POST   /api/v1/auth/refresh       # Refresh token
POST   /api/v1/auth/forgot-password
POST   /api/v1/auth/reset-password
```

### Users

```
GET    /api/v1/users/me           # Current user profile
PUT    /api/v1/users/me           # Update profile
PATCH  /api/v1/users/me/password  # Change password
DELETE /api/v1/users/me           # Delete account
```

### Wallets

```
GET    /api/v1/wallets            # List wallets
POST   /api/v1/wallets            # Create wallet
GET    /api/v1/wallets/{id}       # Get wallet
PUT    /api/v1/wallets/{id}       # Update wallet
DELETE /api/v1/wallets/{id}       # Delete wallet
GET    /api/v1/wallets/{id}/transactions  # Wallet transactions
POST   /api/v1/wallets/{id}/members       # Add member (shared wallets)
```

### Transactions

```
GET    /api/v1/transactions       # List transactions
POST   /api/v1/transactions       # Create transaction
GET    /api/v1/transactions/{id}  # Get transaction
PUT    /api/v1/transactions/{id}  # Update transaction
DELETE /api/v1/transactions/{id}  # Delete transaction
```

### Categories

```
GET    /api/v1/categories         # List categories (system + user)
POST   /api/v1/categories         # Create custom category
GET    /api/v1/categories/{id}    # Get category
PUT    /api/v1/categories/{id}    # Update category
DELETE /api/v1/categories/{id}    # Delete category
```

### Budgets

```
GET    /api/v1/budgets            # List budgets
POST   /api/v1/budgets            # Create budget
GET    /api/v1/budgets/{id}       # Get budget
PUT    /api/v1/budgets/{id}       # Update budget
DELETE /api/v1/budgets/{id}       # Delete budget
GET    /api/v1/budgets/{id}/status # Budget status/progress
```

### Analytics

```
GET    /api/v1/analytics/spending    # Spending analysis
GET    /api/v1/analytics/income      # Income analysis
GET    /api/v1/analytics/trends      # Spending trends
GET    /api/v1/analytics/categories  # Category breakdown
```

## 🔄 Versioning

### URL Versioning (Current)

```
/api/v1/wallets
/api/v2/wallets  # Future version
```

### Header Versioning (Future)

```http
Accept: application/vnd.skywallet.v1+json
```

## 🚦 Rate Limiting

### Response Headers

```http
X-RateLimit-Limit: 100
X-RateLimit-Remaining: 95
X-RateLimit-Reset: 1642950000
```

### Rate Limit Exceeded

```json
{
  "success": false,
  "error": {
    "code": "RATE_LIMIT_EXCEEDED",
    "message": "Rate limit exceeded. Try again in 60 seconds.",
    "retryAfter": 60
  }
}
```

## 🔍 Filtering & Sorting

### Complex Filters (Future)

```
GET /api/v1/transactions?filter=amount>100 AND type:EXPENSE
```

### Sorting

```
GET /api/v1/transactions?sort=transactionDate,desc&sort=amount,asc
```

## 📝 Documentation Standards

### OpenAPI/Swagger Annotations

```java
@Operation(summary = "Create a new wallet",
           description = "Creates a new wallet for the authenticated user")
@ApiResponses(value = {
    @ApiResponse(responseCode = "201", description = "Wallet created successfully"),
    @ApiResponse(responseCode = "400", description = "Invalid input"),
    @ApiResponse(responseCode = "401", description = "Unauthorized")
})
@PostMapping
public ResponseEntity<WalletResponse> createWallet(
        @Parameter(description = "Wallet creation request", required = true)
        @Valid @RequestBody CreateWalletRequest request) {
    // Implementation
}
```

## ✅ Best Practices

1. **Use nouns for resources**, not verbs
   - ✅ `/api/v1/transactions`
   - ❌ `/api/v1/getTransactions`

2. **Use plural names** for consistency
   - ✅ `/api/v1/wallets`
   - ❌ `/api/v1/wallet`

3. **Use kebab-case for URLs**
   - ✅ `/api/v1/recurring-transactions`
   - ❌ `/api/v1/recurringTransactions`

4. **Use camelCase for JSON**

   ```json
   { "firstName": "John", "lastName": "Doe" }
   ```

5. **Always validate input**

   ```java
   @NotNull @Min(0) BigDecimal amount
   ```

6. **Return appropriate status codes**

7. **Include timestamps in responses**

8. **Use pagination for lists**

9. **Support filtering and sorting**

10. **Document all endpoints**

---

**Note:** These standards evolve. When in doubt, prioritize consistency and clarity.
