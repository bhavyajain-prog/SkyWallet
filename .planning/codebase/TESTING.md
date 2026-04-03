# Testing

## Current State

### ⚠️ No Tests Exist

The `src/test/` directory is **empty** — no unit tests, integration tests, or end-to-end tests have been written. The project has zero test coverage.

```
src/test/java/com/
└── (empty)
```

## Test Dependencies Available

The project includes testing dependencies in `pom.xml` but they are unused:

| Dependency | Purpose | Status |
|-----------|---------|--------|
| `spring-boot-starter-data-jpa-test` | `@DataJpaTest`, `TestEntityManager` | ✅ Available, not used |
| `spring-boot-starter-webmvc-test` | `@WebMvcTest`, `MockMvc` | ✅ Available, not used |
| JUnit 5 (via starters) | Test framework | ✅ Available, not used |
| Mockito (via starters) | Mocking framework | ✅ Available, not used |

Note: `assertj` version property is defined (`3.27.7`) but AssertJ is not explicitly declared as a dependency — it comes transitively through Spring Boot test starters.

## Documented Testing Strategy

The `DEVELOPMENT_GUIDE.md` and `ARCHITECTURE.md` describe the intended testing approach:

### Testing Pyramid (Planned)

```
         E2E Tests (5%)
    @SpringBootTest + TestRestTemplate

      Integration Tests (15%)
    @DataJpaTest, @WebMvcTest

        Unit Tests (80%)
    @Mock, @InjectMocks (Mockito)
```

### Planned Test Types

| Type | Annotation | Scope | Target |
|------|-----------|-------|--------|
| Unit | `@ExtendWith(MockitoExtension.class)` | Service logic | Service classes |
| Repository | `@DataJpaTest` | JPA queries | Repository interfaces |
| Controller | `@WebMvcTest` | HTTP layer | Controller classes |
| Integration | `@SpringBootTest` | Full app context | End-to-end flows |

### Development Database for Tests

The dev profile uses H2 in-memory (`create-drop`), making it suitable for integration tests without external database setup.

## Test Commands

```bash
./mvnw test                              # Run all tests
./mvnw test -Dtest=ClassName             # Run specific test class
./mvnw test -Dtest=ClassName#methodName  # Run specific test method
./mvnw test jacoco:report               # Generate coverage report (JaCoCo not yet configured)
```

## Priority Test Targets

Based on implemented code, the highest-priority test targets would be:

1. **`AuthService`** — Login, token refresh, password reset flows (critical security path)
2. **`UserService`** — Registration with auto-provisioning (Account + Wallet creation)
3. **`JwtTokenProvider`** — Token generation, validation, claims extraction
4. **`JwtAuthenticationFilter`** — Request authentication pipeline
5. **`AuthController`** — HTTP layer validation and response format
6. **`GlobalExceptionHandler`** — Error response consistency

## CI/CD

No CI/CD pipeline is configured. No GitHub Actions, Jenkins, or other automation exists.

## Code Quality Tools

| Tool | Status |
|------|--------|
| Checkstyle | ❌ Not configured |
| SonarQube | ❌ Not configured |
| JaCoCo (coverage) | ❌ Not configured |
| SpotBugs | ❌ Not configured |
