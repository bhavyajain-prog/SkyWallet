import {
  Entity,
  Column,
  ManyToOne,
  ManyToMany,
  OneToOne,
  JoinColumn,
  JoinTable,
  Index,
} from 'typeorm';
import { SoftDeletableEntity } from './base.entity';
import { TransactionType, TransactionStatus } from './enums';
import { User } from './user.entity';
import { Wallet } from './wallet.entity';
import { Category } from './category.entity';
import { Tag } from './tag.entity';
import { Receipt } from './receipt.entity';

@Entity('transactions')
@Index('idx_transactions_user_id', ['userId'])
@Index('idx_transactions_wallet_id', ['walletId'])
@Index('idx_transactions_category_id', ['categoryId'])
@Index('idx_transactions_type', ['type'])
@Index('idx_transactions_status', ['status'])
@Index('idx_transactions_transaction_date', ['transactionDate'])
@Index('idx_transactions_is_recurring', ['isRecurring'])
@Index('idx_transactions_user_wallet_date', ['userId', 'walletId', 'transactionDate'])
@Index('idx_transactions_user_category_date', ['userId', 'categoryId', 'transactionDate'])
export class Transaction extends SoftDeletableEntity {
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

  @Column({
    type: 'enum',
    enum: TransactionStatus,
    default: TransactionStatus.COMPLETED,
  })
  status: TransactionStatus;

  @Column({ type: 'decimal', precision: 15, scale: 2 })
  amount: number;

  @Column({ type: 'varchar', length: 3 })
  currency: string;

  @Column({ name: 'exchange_rate', type: 'decimal', precision: 10, scale: 6, default: 1.0 })
  exchangeRate: number;

  @Column({ type: 'varchar', length: 255, nullable: true })
  description: string | null;

  @Column({ type: 'text', nullable: true })
  notes: string | null;

  @Column({ name: 'transaction_date', type: 'timestamptz', default: () => 'NOW()' })
  transactionDate: Date;

  @Column({ name: 'reference_number', type: 'varchar', length: 100, nullable: true })
  referenceNumber: string | null;

  @Column({ type: 'varchar', length: 255, nullable: true })
  location: string | null;

  @Column({ type: 'decimal', precision: 10, scale: 8, nullable: true })
  latitude: number | null;

  @Column({ type: 'decimal', precision: 11, scale: 8, nullable: true })
  longitude: number | null;

  @Column({ name: 'is_recurring', type: 'boolean', default: false })
  isRecurring: boolean;

  @Column({ name: 'recurring_transaction_id', type: 'uuid', nullable: true })
  recurringTransactionId: string | null;

  @Column({ name: 'transfer_wallet_id', type: 'uuid', nullable: true })
  transferWalletId: string | null;

  // Relations
  @ManyToOne(() => User, (user) => user.transactions, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'user_id' })
  user: User;

  @ManyToOne(() => Wallet, (wallet) => wallet.transactions, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'wallet_id' })
  wallet: Wallet;

  @ManyToOne(() => Category, (category) => category.transactions, { onDelete: 'SET NULL' })
  @JoinColumn({ name: 'category_id' })
  category: Category | null;

  @ManyToOne(() => Wallet, (wallet) => wallet.transferTransactions, { onDelete: 'SET NULL' })
  @JoinColumn({ name: 'transfer_wallet_id' })
  transferWallet: Wallet | null;

  @ManyToMany(() => Tag, (tag) => tag.transactions)
  @JoinTable({
    name: 'transaction_tags',
    joinColumn: { name: 'transaction_id', referencedColumnName: 'id' },
    inverseJoinColumn: { name: 'tag_id', referencedColumnName: 'id' },
  })
  tags: Tag[];

  @OneToOne(() => Receipt, (receipt) => receipt.transaction)
  receipt: Receipt | null;
}
