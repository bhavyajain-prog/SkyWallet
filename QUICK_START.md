# Quick Start Guide

## ⚡ Get Started in 5 Minutes

### 1. Install Dependencies

```bash
npm install
```

### 2. Start Development Server

```bash
npm run start:dev
```

### 3. Test the API

Open your browser or use curl:

```bash
curl http://localhost:3000/api/v1
```

You should see: "Hello World!"

## 📖 What to Read Next

1. **[PROJECT_EXPLANATION.md](PROJECT_EXPLANATION.md)** ← START HERE!
   - Complete explanation of every file and concept
   - Perfect for beginners
   - Explains TypeScript, NestJS, and architecture

2. **[FEATURES.md](FEATURES.md)**
   - All features we need to implement
   - Your feature roadmap

3. **[ARCHITECTURE.md](ARCHITECTURE.md)**
   - System design and structure
   - Module organization
   - Database design

4. **[DEVELOPMENT.md](DEVELOPMENT.md)**
   - Practical development guide
   - Common tasks and commands
   - Best practices

## 🎯 Project Status

### ✅ Completed

- Project structure setup
- Basic NestJS configuration
- Environment variable management
- Error handling and logging
- Input validation setup
- Code quality tools (ESLint, Prettier)
- Documentation

### 🔜 Next Steps (In Order)

1. **Database Setup**

   ```bash
   npm install @nestjs/typeorm typeorm pg
   npm install -D @types/pg
   ```

2. **Authentication Module**

   ```bash
   npm install @nestjs/jwt @nestjs/passport passport passport-jwt bcrypt
   npm install -D @types/passport-jwt @types/bcrypt
   ```

3. **Validation**

   ```bash
   npm install class-validator class-transformer
   ```

4. **Configuration**
   ```bash
   npm install @nestjs/config
   ```

## 🛠️ Available NPM Scripts

| Command               | Description                                      |
| --------------------- | ------------------------------------------------ |
| `npm run start:dev`   | Start with hot-reload (use this for development) |
| `npm run start:debug` | Start in debug mode                              |
| `npm run build`       | Build for production                             |
| `npm run start:prod`  | Run production build                             |
| `npm test`            | Run unit tests                                   |
| `npm run test:watch`  | Run tests in watch mode                          |
| `npm run test:e2e`    | Run end-to-end tests                             |
| `npm run lint`        | Check and fix code style                         |
| `npm run format`      | Format code with Prettier                        |

## 📁 Key Files to Know

```
SkyWallet/
├── 📘 PROJECT_EXPLANATION.md  ← Read this first!
├── 📗 DEVELOPMENT.md           ← Practical guide
├── 📙 ARCHITECTURE.md          ← System design
├── 📕 FEATURES.md              ← What to build
│
├── 🔧 .env                     ← Your config (not in git)
├── 🔧 .env.example             ← Config template
│
└── src/
    ├── main.ts                 ← App starts here
    ├── app.module.ts           ← Root module
    ├── config/                 ← Configuration
    ├── common/                 ← Shared code
    └── modules/                ← Features (to be added)
```

## 🎓 Learning Resources

### NestJS Basics (Watch First)

1. [NestJS Crash Course](https://www.youtube.com/watch?v=GHTA143_b-s) (45 min)
2. [NestJS Official Docs](https://docs.nestjs.com/first-steps) (Read: First Steps)

### TypeScript (If Needed)

1. [TypeScript in 100 Seconds](https://www.youtube.com/watch?v=zQnBQ4tB3ZA)
2. [TypeScript Basics](https://www.typescriptlang.org/docs/handbook/typescript-in-5-minutes.html)

## 🐛 Troubleshooting

### Server won't start?

```bash
# Check if port 3000 is in use
lsof -i:3000

# Kill the process
kill -9 <PID>
```

### Module errors?

```bash
# Clear and reinstall
rm -rf node_modules package-lock.json
npm install
```

### TypeScript errors?

```bash
# Check for errors
npx tsc --noEmit
```

## 💡 Quick Tips

1. **Always** use `npm run start:dev` for development (auto-reloads on changes)
2. **Read** PROJECT_EXPLANATION.md for detailed understanding
3. **Follow** the folder structure - keep code organized
4. **Write tests** as you build features
5. **Commit often** with meaningful messages
6. **Ask questions** - understanding is key!

## 🚀 Your First Task

Try this simple exercise to understand the flow:

1. Open [src/app.controller.ts](src/app.controller.ts)
2. Add a new endpoint:

```typescript
@Get('status')
getStatus() {
  return {
    status: 'running',
    timestamp: new Date().toISOString(),
  };
}
```

3. Restart the server (or it auto-reloads)
4. Visit: http://localhost:3000/api/v1/status

Congratulations! You just created your first endpoint! 🎉

## 🎯 Next Milestone

Once comfortable with basics, generate your first module:

```bash
# Generate the wallets module
nest generate resource modules/wallets

# Choose: REST API
# Choose: Yes (generate CRUD entry points)
```

This creates:

- Module
- Controller
- Service
- DTOs
- Tests

Study the generated code to understand NestJS patterns!

## 📞 Need Help?

1. Check [DEVELOPMENT.md](DEVELOPMENT.md) for common tasks
2. Read [PROJECT_EXPLANATION.md](PROJECT_EXPLANATION.md) for concepts
3. Search [NestJS Docs](https://docs.nestjs.com/)
4. Check error messages carefully - they're usually helpful!

---

**Remember**: Everyone starts somewhere. Take it step by step, and you'll master this! 💪
