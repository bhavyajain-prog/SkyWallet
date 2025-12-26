import { Entity, Column, ManyToOne, OneToMany, JoinColumn, Index } from 'typeorm';
import { SoftDeletableEntity } from './base.entity';
import { WalletType } from './enums';
import { User } from './user.entity';
import { Transaction } from './transaction.entity';
import { RecurringTransaction } from './recurring-transaction.entity';
import { Budget } from './budget.entity';
import { WalletMember } from './wallet-member.entity';

@Entity('wallets')
@Index('idx_wallets_user_id', ['userId'])
@Index('idx_wallets_type', ['type'])
@Index('idx_wallets_is_archived', ['isArchived'])
export class Wallet extends SoftDeletableEntity {
  @Column({ name: 'user_id', type: 'uuid' })
  userId: string;

  @Column({ type: 'varchar', length: 100 })
  name: string;

  @Column({ type: 'varchar', length: 255, nullable: true })
  description: string | null;

  @Column({
    type: 'enum',
    enum: WalletType,
    default: WalletType.PERSONAL,
  })
  type: WalletType;

  @Column({ type: 'varchar', length: 3, default: 'USD' })
  currency: string;

  @Column({ type: 'decimal', precision: 15, scale: 2, default: 0.0 })
  balance: number;

  @Column({ name: 'initial_balance', type: 'decimal', precision: 15, scale: 2, default: 0.0 })
  initialBalance: number;

  @Column({ type: 'varchar', length: 50, nullable: true })
  icon: string | null;

  @Column({ type: 'varchar', length: 7, nullable: true })
  color: string | null;

  @Column({ name: 'is_default', type: 'boolean', default: false })
  isDefault: boolean;

  @Column({ name: 'is_archived', type: 'boolean', default: false })
  isArchived: boolean;

  @Column({ name: 'exclude_from_stats', type: 'boolean', default: false })
  excludeFromStats: boolean;

  @Column({ name: 'sort_order', type: 'int', default: 0 })
  sortOrder: number;

  // Relations
  @ManyToOne(() => User, (user) => user.wallets, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'user_id' })
  user: User;

  @OneToMany(() => Transaction, (transaction) => transaction.wallet)
  transactions: Transaction[];

  @OneToMany(() => Transaction, (transaction) => transaction.transferWallet)
  transferTransactions: Transaction[];

  @OneToMany(() => RecurringTransaction, (recurring) => recurring.wallet)
  recurringTransactions: RecurringTransaction[];

  @OneToMany(() => Budget, (budget) => budget.wallet)
  budgets: Budget[];

  @OneToMany(() => WalletMember, (member) => member.wallet)
  members: WalletMember[];
}
