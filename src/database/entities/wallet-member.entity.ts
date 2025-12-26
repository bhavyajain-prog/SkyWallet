import { Entity, Column, ManyToOne, JoinColumn, Index, Unique } from 'typeorm';
import { BaseEntity } from './base.entity';
import { Wallet } from './wallet.entity';
import { User } from './user.entity';

@Entity('wallet_members')
@Index('idx_wallet_members_wallet_id', ['walletId'])
@Index('idx_wallet_members_user_id', ['userId'])
@Unique(['walletId', 'userId'])
export class WalletMember extends BaseEntity {
  @Column({ name: 'wallet_id', type: 'uuid' })
  walletId: string;

  @Column({ name: 'user_id', type: 'uuid' })
  userId: string;

  @Column({ type: 'varchar', length: 20, default: 'viewer' })
  role: string;

  @Column({ name: 'can_add_transactions', type: 'boolean', default: false })
  canAddTransactions: boolean;

  @Column({ name: 'can_edit_transactions', type: 'boolean', default: false })
  canEditTransactions: boolean;

  @Column({ name: 'can_delete_transactions', type: 'boolean', default: false })
  canDeleteTransactions: boolean;

  @Column({ name: 'invited_at', type: 'timestamptz', default: () => 'NOW()' })
  invitedAt: Date;

  @Column({ name: 'accepted_at', type: 'timestamptz', nullable: true })
  acceptedAt: Date | null;

  // Relations
  @ManyToOne(() => Wallet, (wallet) => wallet.members, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'wallet_id' })
  wallet: Wallet;

  @ManyToOne(() => User, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'user_id' })
  user: User;
}
