import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { ConfigModule } from '../config/config.module';
import { ConfigService } from '../config/config.service';
import { getDatabaseConfig } from './database.config';

// Import all entities
import { User } from './entities/user.entity';
import { UserSession } from './entities/user-session.entity';
import { Category } from './entities/category.entity';
import { Wallet } from './entities/wallet.entity';
import { WalletMember } from './entities/wallet-member.entity';
import { Tag } from './entities/tag.entity';
import { Transaction } from './entities/transaction.entity';
import { RecurringTransaction } from './entities/recurring-transaction.entity';
import { Budget } from './entities/budget.entity';
import { Receipt } from './entities/receipt.entity';
import { Notification } from './entities/notification.entity';
import { NotificationPreference } from './entities/notification-preference.entity';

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

@Module({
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
  exports: [TypeOrmModule],
})
export class DatabaseModule {}
