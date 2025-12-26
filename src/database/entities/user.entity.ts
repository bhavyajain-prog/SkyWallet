import { Entity, Column, OneToMany, Index } from 'typeorm';
import { SoftDeletableEntity } from './base.entity';
import { UserRole, UserStatus } from './enums';
import { UserSession } from './user-session.entity';
import { Wallet } from './wallet.entity';
import { Category } from './category.entity';
import { Tag } from './tag.entity';
import { Transaction } from './transaction.entity';
import { RecurringTransaction } from './recurring-transaction.entity';
import { Budget } from './budget.entity';
import { Receipt } from './receipt.entity';
import { Notification } from './notification.entity';
import { NotificationPreference } from './notification-preference.entity';

@Entity('users')
@Index('idx_users_email', ['email'])
@Index('idx_users_status', ['status'])
@Index('idx_users_role', ['role'])
export class User extends SoftDeletableEntity {
  @Column({ type: 'varchar', length: 255, unique: true })
  email: string;

  @Column({ name: 'password_hash', type: 'varchar', length: 255 })
  passwordHash: string;

  @Column({ name: 'first_name', type: 'varchar', length: 100 })
  firstName: string;

  @Column({ name: 'last_name', type: 'varchar', length: 100, nullable: true })
  lastName: string | null;

  @Column({ name: 'avatar_url', type: 'varchar', length: 500, nullable: true })
  avatarUrl: string | null;

  @Column({ type: 'varchar', length: 20, nullable: true })
  phone: string | null;

  @Column({
    type: 'enum',
    enum: UserRole,
    default: UserRole.USER,
  })
  role: UserRole;

  @Column({
    type: 'enum',
    enum: UserStatus,
    default: UserStatus.PENDING_VERIFICATION,
  })
  status: UserStatus;

  @Column({ name: 'email_verified', type: 'boolean', default: false })
  emailVerified: boolean;

  @Column({ name: 'email_verified_at', type: 'timestamptz', nullable: true })
  emailVerifiedAt: Date | null;

  @Column({ name: 'last_login_at', type: 'timestamptz', nullable: true })
  lastLoginAt: Date | null;

  @Column({ name: 'preferred_currency', type: 'varchar', length: 3, default: 'USD' })
  preferredCurrency: string;

  @Column({ type: 'varchar', length: 50, default: 'UTC' })
  timezone: string;

  @Column({ type: 'varchar', length: 10, default: 'en-US' })
  locale: string;

  @Column({ type: 'jsonb', default: {} })
  settings: Record<string, unknown>;

  // Relations
  @OneToMany(() => UserSession, (session) => session.user)
  sessions: UserSession[];

  @OneToMany(() => Wallet, (wallet) => wallet.user)
  wallets: Wallet[];

  @OneToMany(() => Category, (category) => category.user)
  categories: Category[];

  @OneToMany(() => Tag, (tag) => tag.user)
  tags: Tag[];

  @OneToMany(() => Transaction, (transaction) => transaction.user)
  transactions: Transaction[];

  @OneToMany(() => RecurringTransaction, (recurring) => recurring.user)
  recurringTransactions: RecurringTransaction[];

  @OneToMany(() => Budget, (budget) => budget.user)
  budgets: Budget[];

  @OneToMany(() => Receipt, (receipt) => receipt.user)
  receipts: Receipt[];

  @OneToMany(() => Notification, (notification) => notification.user)
  notifications: Notification[];

  @OneToMany(() => NotificationPreference, (pref) => pref.user)
  notificationPreferences: NotificationPreference[];
}
