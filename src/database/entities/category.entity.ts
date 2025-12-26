import { Entity, Column, ManyToOne, OneToMany, JoinColumn, Index, Unique } from 'typeorm';
import { SoftDeletableEntity } from './base.entity';
import { TransactionType } from './enums';
import { User } from './user.entity';
import { Transaction } from './transaction.entity';
import { Budget } from './budget.entity';

@Entity('categories')
@Index('idx_categories_user_id', ['userId'])
@Index('idx_categories_parent_id', ['parentId'])
@Index('idx_categories_is_system', ['isSystem'])
@Index('idx_categories_transaction_type', ['transactionType'])
@Unique(['userId', 'name', 'parentId'])
export class Category extends SoftDeletableEntity {
  @Column({ name: 'user_id', type: 'uuid', nullable: true })
  userId: string | null;

  @Column({ type: 'varchar', length: 100 })
  name: string;

  @Column({ type: 'varchar', length: 255, nullable: true })
  description: string | null;

  @Column({ type: 'varchar', length: 50, nullable: true })
  icon: string | null;

  @Column({ type: 'varchar', length: 7, nullable: true })
  color: string | null;

  @Column({ name: 'parent_id', type: 'uuid', nullable: true })
  parentId: string | null;

  @Column({ name: 'is_system', type: 'boolean', default: false })
  isSystem: boolean;

  @Column({
    name: 'transaction_type',
    type: 'enum',
    enum: TransactionType,
    nullable: true,
  })
  transactionType: TransactionType | null;

  @Column({ name: 'sort_order', type: 'int', default: 0 })
  sortOrder: number;

  // Relations
  @ManyToOne(() => User, (user) => user.categories, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'user_id' })
  user: User | null;

  @ManyToOne(() => Category, (category) => category.children, { onDelete: 'SET NULL' })
  @JoinColumn({ name: 'parent_id' })
  parent: Category | null;

  @OneToMany(() => Category, (category) => category.parent)
  children: Category[];

  @OneToMany(() => Transaction, (transaction) => transaction.category)
  transactions: Transaction[];

  @OneToMany(() => Budget, (budget) => budget.category)
  budgets: Budget[];
}
