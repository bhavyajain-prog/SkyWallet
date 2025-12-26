import { Test, TestingModule } from '@nestjs/testing';
import { TypeOrmModule, getRepositoryToken } from '@nestjs/typeorm';
import { Repository, DataSource } from 'typeorm';
import { ConfigModule } from '../src/config/config.module';
import { ConfigService } from '../src/config/config.service';
import { getDatabaseConfig } from '../src/database/database.config';

// Import all entities
import { User } from '../src/database/entities/user.entity';
import { UserSession } from '../src/database/entities/user-session.entity';
import { Category } from '../src/database/entities/category.entity';
import { Wallet } from '../src/database/entities/wallet.entity';
import { WalletMember } from '../src/database/entities/wallet-member.entity';
import { Tag } from '../src/database/entities/tag.entity';
import { Transaction } from '../src/database/entities/transaction.entity';
import { RecurringTransaction } from '../src/database/entities/recurring-transaction.entity';
import { Budget } from '../src/database/entities/budget.entity';
import { Receipt } from '../src/database/entities/receipt.entity';
import { Notification } from '../src/database/entities/notification.entity';
import { NotificationPreference } from '../src/database/entities/notification-preference.entity';

// Import enums
import {
  UserRole,
  UserStatus,
  WalletType,
  TransactionType,
  TransactionStatus,
  RecurrenceFrequency,
  BudgetPeriod,
  NotificationType,
  NotificationStatus,
} from '../src/database/entities/enums';

const entities = [
  User,
  UserSession,
  Category,
  Wallet,
  WalletMember,
  Tag,
  Transaction,
  RecurringTransaction,
  Budget,
  Receipt,
  Notification,
  NotificationPreference,
];

describe('Database Schema Tests', () => {
  let module: TestingModule;
  let dataSource: DataSource;
  let userRepository: Repository<User>;
  let walletRepository: Repository<Wallet>;
  let categoryRepository: Repository<Category>;
  let transactionRepository: Repository<Transaction>;
  let tagRepository: Repository<Tag>;
  let budgetRepository: Repository<Budget>;
  let notificationRepository: Repository<Notification>;

  // Test data holders
  let testUser: User;
  let testWallet: Wallet;
  let testCategory: Category;
  let testTag: Tag;

  beforeAll(async () => {
    module = await Test.createTestingModule({
      imports: [
        ConfigModule,
        TypeOrmModule.forRootAsync({
          imports: [ConfigModule],
          inject: [ConfigService],
          useFactory: (configService: ConfigService) => ({
            ...getDatabaseConfig(configService),
            entities,
          }),
        }),
        TypeOrmModule.forFeature(entities),
      ],
    }).compile();

    dataSource = module.get<DataSource>(DataSource);
    userRepository = module.get<Repository<User>>(getRepositoryToken(User));
    walletRepository = module.get<Repository<Wallet>>(getRepositoryToken(Wallet));
    categoryRepository = module.get<Repository<Category>>(getRepositoryToken(Category));
    transactionRepository = module.get<Repository<Transaction>>(getRepositoryToken(Transaction));
    tagRepository = module.get<Repository<Tag>>(getRepositoryToken(Tag));
    budgetRepository = module.get<Repository<Budget>>(getRepositoryToken(Budget));
    notificationRepository = module.get<Repository<Notification>>(getRepositoryToken(Notification));
  });

  afterAll(async () => {
    // Clean up test data
    if (testUser) {
      await userRepository.delete(testUser.id);
    }
    await module.close();
  });

  describe('Database Connection', () => {
    it('should connect to the database', async () => {
      expect(dataSource.isInitialized).toBe(true);
    });

    it('should execute a simple query', async () => {
      const result = await dataSource.query('SELECT 1 as value');
      expect(result[0].value).toBe(1);
    });

    it('should have the correct database name', async () => {
      const result = await dataSource.query('SELECT current_database()');
      expect(result[0].current_database).toBe('skywallet_db');
    });
  });

  describe('User Entity', () => {
    it('should create a new user', async () => {
      const user = userRepository.create({
        email: `test-${Date.now()}@skywallet.test`,
        passwordHash: 'hashedpassword123',
        firstName: 'Test',
        lastName: 'User',
        role: UserRole.USER,
        status: UserStatus.ACTIVE,
        preferredCurrency: 'USD',
        timezone: 'UTC',
        locale: 'en-US',
      });

      testUser = await userRepository.save(user);

      expect(testUser.id).toBeDefined();
      expect(testUser.email).toContain('@skywallet.test');
      expect(testUser.createdAt).toBeDefined();
      expect(testUser.updatedAt).toBeDefined();
    });

    it('should enforce unique email constraint', async () => {
      const duplicateUser = userRepository.create({
        email: testUser.email,
        passwordHash: 'hashedpassword456',
        firstName: 'Duplicate',
        role: UserRole.USER,
        status: UserStatus.ACTIVE,
      });

      await expect(userRepository.save(duplicateUser)).rejects.toThrow();
    });

    it('should update user and modify updated_at', async () => {
      const originalUpdatedAt = testUser.updatedAt;

      // Wait a moment to ensure different timestamp
      await new Promise((resolve) => setTimeout(resolve, 100));

      testUser.firstName = 'Updated';
      await userRepository.save(testUser);

      const updatedUser = await userRepository.findOneBy({ id: testUser.id });
      expect(updatedUser?.firstName).toBe('Updated');
      expect(updatedUser?.updatedAt.getTime()).toBeGreaterThan(originalUpdatedAt.getTime());
    });
  });

  describe('Wallet Entity', () => {
    it('should create a wallet for user', async () => {
      const wallet = walletRepository.create({
        userId: testUser.id,
        name: 'Test Wallet',
        type: WalletType.PERSONAL,
        currency: 'USD',
        balance: 1000.0,
        initialBalance: 1000.0,
        isDefault: true,
      });

      testWallet = await walletRepository.save(wallet);

      expect(testWallet.id).toBeDefined();
      expect(testWallet.name).toBe('Test Wallet');
      expect(Number(testWallet.balance)).toBe(1000.0);
    });

    it('should load wallet with user relation', async () => {
      const walletWithUser = await walletRepository.findOne({
        where: { id: testWallet.id },
        relations: ['user'],
      });

      expect(walletWithUser?.user).toBeDefined();
      expect(walletWithUser?.user.id).toBe(testUser.id);
    });
  });

  describe('Category Entity', () => {
    it('should load system categories', async () => {
      const systemCategories = await categoryRepository.find({
        where: { isSystem: true },
      });

      expect(systemCategories.length).toBeGreaterThan(0);
      expect(systemCategories.some((c) => c.name === 'Food & Dining')).toBe(true);
    });

    it('should create a custom category for user', async () => {
      const category = categoryRepository.create({
        userId: testUser.id,
        name: 'Custom Category',
        icon: 'star',
        color: '#FF5733',
        transactionType: TransactionType.EXPENSE,
        isSystem: false,
      });

      testCategory = await categoryRepository.save(category);

      expect(testCategory.id).toBeDefined();
      expect(testCategory.isSystem).toBe(false);
    });
  });

  describe('Tag Entity', () => {
    it('should create a tag for user', async () => {
      const tag = tagRepository.create({
        userId: testUser.id,
        name: 'test-tag',
        color: '#3498db',
      });

      testTag = await tagRepository.save(tag);

      expect(testTag.id).toBeDefined();
      expect(testTag.name).toBe('test-tag');
    });

    it('should enforce unique tag name per user', async () => {
      const duplicateTag = tagRepository.create({
        userId: testUser.id,
        name: 'test-tag',
        color: '#e74c3c',
      });

      await expect(tagRepository.save(duplicateTag)).rejects.toThrow();
    });
  });

  describe('Transaction Entity', () => {
    it('should create an income transaction', async () => {
      const transaction = transactionRepository.create({
        userId: testUser.id,
        walletId: testWallet.id,
        categoryId: testCategory.id,
        type: TransactionType.INCOME,
        status: TransactionStatus.COMPLETED,
        amount: 500.0,
        currency: 'USD',
        description: 'Test income',
        transactionDate: new Date(),
      });

      const savedTransaction = await transactionRepository.save(transaction);

      expect(savedTransaction.id).toBeDefined();
      expect(Number(savedTransaction.amount)).toBe(500.0);
      expect(savedTransaction.type).toBe(TransactionType.INCOME);
    });

    it('should create an expense transaction with tags', async () => {
      const transaction = transactionRepository.create({
        userId: testUser.id,
        walletId: testWallet.id,
        categoryId: testCategory.id,
        type: TransactionType.EXPENSE,
        status: TransactionStatus.COMPLETED,
        amount: 100.0,
        currency: 'USD',
        description: 'Test expense with tag',
        transactionDate: new Date(),
        tags: [testTag],
      });

      const savedTransaction = await transactionRepository.save(transaction);

      // Load transaction with tags
      const transactionWithTags = await transactionRepository.findOne({
        where: { id: savedTransaction.id },
        relations: ['tags'],
      });

      expect(transactionWithTags?.tags).toBeDefined();
      expect(transactionWithTags?.tags.length).toBe(1);
      expect(transactionWithTags?.tags[0].name).toBe('test-tag');
    });

    it('should update wallet balance via trigger on transaction insert', async () => {
      // Get current wallet balance
      const walletBefore = await walletRepository.findOneBy({ id: testWallet.id });
      const balanceBefore = Number(walletBefore?.balance);

      // Create an expense transaction
      const transaction = transactionRepository.create({
        userId: testUser.id,
        walletId: testWallet.id,
        type: TransactionType.EXPENSE,
        status: TransactionStatus.COMPLETED,
        amount: 50.0,
        currency: 'USD',
        description: 'Balance trigger test',
        transactionDate: new Date(),
      });

      await transactionRepository.save(transaction);

      // Check wallet balance decreased
      const walletAfter = await walletRepository.findOneBy({ id: testWallet.id });
      const balanceAfter = Number(walletAfter?.balance);

      expect(balanceAfter).toBe(balanceBefore - 50.0);
    });
  });

  describe('Budget Entity', () => {
    it('should create a budget for category', async () => {
      const budget = budgetRepository.create({
        userId: testUser.id,
        categoryId: testCategory.id,
        name: 'Test Budget',
        amount: 500.0,
        currency: 'USD',
        period: BudgetPeriod.MONTHLY,
        startDate: new Date(),
        alertThreshold: 80,
        alertEnabled: true,
        isActive: true,
      });

      const savedBudget = await budgetRepository.save(budget);

      expect(savedBudget.id).toBeDefined();
      expect(Number(savedBudget.amount)).toBe(500.0);
      expect(savedBudget.period).toBe(BudgetPeriod.MONTHLY);
    });
  });

  describe('Notification Entity', () => {
    it('should create a notification', async () => {
      const notification = notificationRepository.create({
        userId: testUser.id,
        type: NotificationType.ALERT,
        status: NotificationStatus.UNREAD,
        title: 'Test Notification',
        message: 'This is a test notification',
        data: { testKey: 'testValue' },
      });

      const savedNotification = await notificationRepository.save(notification);

      expect(savedNotification.id).toBeDefined();
      expect(savedNotification.status).toBe(NotificationStatus.UNREAD);
    });

    it('should mark notification as read', async () => {
      const notification = await notificationRepository.findOne({
        where: { userId: testUser.id, status: NotificationStatus.UNREAD },
      });

      if (notification) {
        notification.status = NotificationStatus.READ;
        notification.readAt = new Date();
        await notificationRepository.save(notification);

        const updatedNotification = await notificationRepository.findOneBy({ id: notification.id });
        expect(updatedNotification?.status).toBe(NotificationStatus.READ);
        expect(updatedNotification?.readAt).toBeDefined();
      }
    });
  });

  describe('Indexes Verification', () => {
    it('should have proper indexes on users table', async () => {
      const indexes = await dataSource.query(`
        SELECT indexname, indexdef 
        FROM pg_indexes 
        WHERE tablename = 'users'
      `);

      const indexNames = indexes.map((idx: { indexname: string }) => idx.indexname);
      expect(indexNames).toContain('idx_users_email');
      expect(indexNames).toContain('idx_users_status');
    });

    it('should have proper indexes on transactions table', async () => {
      const indexes = await dataSource.query(`
        SELECT indexname, indexdef 
        FROM pg_indexes 
        WHERE tablename = 'transactions'
      `);

      const indexNames = indexes.map((idx: { indexname: string }) => idx.indexname);
      expect(indexNames).toContain('idx_transactions_user_id');
      expect(indexNames).toContain('idx_transactions_wallet_id');
      expect(indexNames).toContain('idx_transactions_transaction_date');
    });
  });

  describe('Soft Delete Functionality', () => {
    it('should soft delete a transaction', async () => {
      const transaction = transactionRepository.create({
        userId: testUser.id,
        walletId: testWallet.id,
        type: TransactionType.EXPENSE,
        status: TransactionStatus.COMPLETED,
        amount: 25.0,
        currency: 'USD',
        description: 'Soft delete test',
        transactionDate: new Date(),
      });

      const saved = await transactionRepository.save(transaction);
      await transactionRepository.softDelete(saved.id);

      // Should not find with normal query
      const notFound = await transactionRepository.findOneBy({ id: saved.id });
      expect(notFound).toBeNull();

      // Should find with withDeleted
      const found = await transactionRepository.findOne({
        where: { id: saved.id },
        withDeleted: true,
      });
      expect(found).toBeDefined();
      expect(found?.deletedAt).toBeDefined();
    });
  });

  describe('Cascade Delete', () => {
    it('should cascade delete user sessions when user is deleted', async () => {
      // Create a temporary user
      const tempUser = await userRepository.save(
        userRepository.create({
          email: `temp-${Date.now()}@skywallet.test`,
          passwordHash: 'temp',
          firstName: 'Temp',
          role: UserRole.USER,
          status: UserStatus.ACTIVE,
        }),
      );

      // Create a session for this user
      const sessionRepo = module.get<Repository<UserSession>>(getRepositoryToken(UserSession));
      await sessionRepo.save(
        sessionRepo.create({
          userId: tempUser.id,
          refreshTokenHash: 'somehash',
          expiresAt: new Date(Date.now() + 86400000),
        }),
      );

      // Delete the user
      await userRepository.delete(tempUser.id);

      // Session should be gone
      const sessions = await sessionRepo.find({ where: { userId: tempUser.id } });
      expect(sessions.length).toBe(0);
    });
  });
});
