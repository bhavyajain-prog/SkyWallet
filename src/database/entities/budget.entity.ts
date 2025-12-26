import { Entity, Column, ManyToOne, JoinColumn, Index } from 'typeorm';
import { SoftDeletableEntity } from './base.entity';
import { BudgetPeriod } from './enums';
import { User } from './user.entity';
import { Category } from './category.entity';
import { Wallet } from './wallet.entity';

@Entity('budgets')
@Index('idx_budgets_user_id', ['userId'])
@Index('idx_budgets_category_id', ['categoryId'])
@Index('idx_budgets_wallet_id', ['walletId'])
@Index('idx_budgets_period', ['period'])
@Index('idx_budgets_is_active', ['isActive'])
export class Budget extends SoftDeletableEntity {
  @Column({ name: 'user_id', type: 'uuid' })
  userId: string;

  @Column({ name: 'category_id', type: 'uuid', nullable: true })
  categoryId: string | null;

  @Column({ name: 'wallet_id', type: 'uuid', nullable: true })
  walletId: string | null;

  @Column({ type: 'varchar', length: 100 })
  name: string;

  @Column({ type: 'decimal', precision: 15, scale: 2 })
  amount: number;

  @Column({ name: 'spent_amount', type: 'decimal', precision: 15, scale: 2, default: 0.0 })
  spentAmount: number;

  @Column({ type: 'varchar', length: 3 })
  currency: string;

  @Column({
    type: 'enum',
    enum: BudgetPeriod,
    default: BudgetPeriod.MONTHLY,
  })
  period: BudgetPeriod;

  @Column({ name: 'start_date', type: 'date' })
  startDate: Date;

  @Column({ name: 'end_date', type: 'date', nullable: true })
  endDate: Date | null;

  @Column({ name: 'rollover_enabled', type: 'boolean', default: false })
  rolloverEnabled: boolean;

  @Column({ name: 'alert_threshold', type: 'int', default: 80 })
  alertThreshold: number;

  @Column({ name: 'alert_enabled', type: 'boolean', default: true })
  alertEnabled: boolean;

  @Column({ name: 'is_active', type: 'boolean', default: true })
  isActive: boolean;

  // Relations
  @ManyToOne(() => User, (user) => user.budgets, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'user_id' })
  user: User;

  @ManyToOne(() => Category, (category) => category.budgets, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'category_id' })
  category: Category | null;

  @ManyToOne(() => Wallet, (wallet) => wallet.budgets, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'wallet_id' })
  wallet: Wallet | null;
}
