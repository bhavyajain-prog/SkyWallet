import { Entity, Column, ManyToOne, JoinColumn, Index } from 'typeorm';
import { SoftDeletableEntity } from './base.entity';
import { TransactionType, RecurrenceFrequency } from './enums';
import { User } from './user.entity';
import { Wallet } from './wallet.entity';
import { Category } from './category.entity';

@Entity('recurring_transactions')
@Index('idx_recurring_transactions_user_id', ['userId'])
@Index('idx_recurring_transactions_wallet_id', ['walletId'])
@Index('idx_recurring_transactions_next_occurrence', ['nextOccurrenceDate'])
@Index('idx_recurring_transactions_is_active', ['isActive'])
export class RecurringTransaction extends SoftDeletableEntity {
  @Column({ name: 'user_id', type: 'uuid' })
  userId: string;

  @Column({ name: 'wallet_id', type: 'uuid' })
  walletId: string;

  @Column({ name: 'category_id', type: 'uuid', nullable: true })
  categoryId: string | null;

  @Column({
    type: 'enum',
    enum: TransactionType,
  })
  type: TransactionType;

  @Column({ type: 'decimal', precision: 15, scale: 2 })
  amount: number;

  @Column({ type: 'varchar', length: 3 })
  currency: string;

  @Column({ type: 'varchar', length: 255, nullable: true })
  description: string | null;

  @Column({ type: 'text', nullable: true })
  notes: string | null;

  @Column({
    type: 'enum',
    enum: RecurrenceFrequency,
  })
  frequency: RecurrenceFrequency;

  @Column({ name: 'interval_value', type: 'int', default: 1 })
  intervalValue: number;

  @Column({ name: 'start_date', type: 'date' })
  startDate: Date;

  @Column({ name: 'end_date', type: 'date', nullable: true })
  endDate: Date | null;

  @Column({ name: 'next_occurrence_date', type: 'date' })
  nextOccurrenceDate: Date;

  @Column({ name: 'last_occurrence_date', type: 'date', nullable: true })
  lastOccurrenceDate: Date | null;

  @Column({ name: 'occurrences_count', type: 'int', default: 0 })
  occurrencesCount: number;

  @Column({ name: 'max_occurrences', type: 'int', nullable: true })
  maxOccurrences: number | null;

  @Column({ name: 'is_active', type: 'boolean', default: true })
  isActive: boolean;

  // Relations
  @ManyToOne(() => User, (user) => user.recurringTransactions, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'user_id' })
  user: User;

  @ManyToOne(() => Wallet, (wallet) => wallet.recurringTransactions, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'wallet_id' })
  wallet: Wallet;

  @ManyToOne(() => Category, { onDelete: 'SET NULL' })
  @JoinColumn({ name: 'category_id' })
  category: Category | null;
}
