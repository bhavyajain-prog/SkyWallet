# WARP.md

This file provides guidance to WARP (warp.dev) when working with code in this repository.

## Common commands

### Install
```bash
npm install
```

### Run (dev)
```bash
npm run start:dev
```
Notes:
- The HTTP server listens on `PORT` (default `3000`).
- `src/main.ts` sets a global route prefix from `API_PREFIX` (default `api/v1`).
  - Example: `GET http://localhost:3000/api/v1`.

### Build + run (prod)
```bash
npm run build
npm run start:prod
```

### Lint + format
```bash
npm run lint     # eslint (currently runs with --fix)
npm run format   # prettier --write
```

### Typecheck
```bash
npx tsc --noEmit
```

## Testing

### Unit tests (Jest)
```bash
npm test
```
Run a single unit test file:
```bash
npm test -- app.controller.spec.ts
# or (explicit path)
npm test -- src/app.controller.spec.ts
```
Run a single test by name:
```bash
npm test -- -t "should return \"Hello World!\""
```

### E2E tests
E2E uses `jest --config ./test/jest-e2e.json`.
```bash
npm run test:e2e
```
Run a single E2E spec:
```bash
npm run test:e2e -- test/app.e2e-spec.ts
```

## Codebase architecture (big picture)

### Runtime entrypoint and app-wide HTTP configuration
- `src/main.ts`
  - Creates the Nest app (`NestFactory.create(AppModule)`).
  - Configures global route prefix (`API_PREFIX`, default `api/v1`).
  - Enables CORS (`CORS_ORIGIN`, default `http://localhost:3000`).
  - Registers a global `ValidationPipe` (whitelist + forbidNonWhitelisted + transform).

Important: the repo contains reusable HTTP middleware components under `src/common/` (exception filter + interceptors), but they are not currently wired up in `src/main.ts`.

### Nest module layout
- `src/app.module.ts` is currently the root module; today it only registers `AppController` and `AppService`.
- Feature work is intended to live under `src/modules/` as standard Nest feature modules (module/controller/service + DTOs/entities).

### Shared “platform” code
- `src/config/`
  - `ConfigModule` exports `ConfigService` (thin wrapper around `process.env` with helpers like `getNumber`/`getBoolean`).
  - Prefer injecting `ConfigService` from this module when you need typed env access across the app.
- `src/common/`
  - `filters/all-exceptions.filter.ts`: catch-all exception filter returning a consistent JSON shape.
  - `interceptors/logging.interceptor.ts`: request/response timing logs.
  - `interceptors/transform.interceptor.ts`: wraps successful responses as `{ data, message, timestamp }`.

### Testing layout nuances
- Unit tests live next to code as `src/**/*.spec.ts` and use the Jest config embedded in `package.json` (`rootDir: "src"`).
- E2E tests live in `test/` and use `test/jest-e2e.json`.
- The E2E/unit tests create Nest applications via `@nestjs/testing` and do not automatically apply the bootstrap logic in `src/main.ts` (e.g., global prefix/CORS/pipes/interceptors/filters).

## Existing project docs worth referencing
This repo has detailed, project-specific docs that are usually faster to consult than re-deriving intent:
- `QUICK_START.md` (how to run quickly)
- `DEVELOPMENT.md` (workflow/commands)
- `ARCHITECTURE.md` (intended module boundaries and request flow)
- `FEATURES.md` (feature roadmap)
- `PROJECT_EXPLANATION.md` (deep walkthrough of current files)