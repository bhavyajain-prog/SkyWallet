import { Entity, Column, ManyToOne, OneToOne, JoinColumn, Index } from 'typeorm';
import { SoftDeletableEntity } from './base.entity';
import { User } from './user.entity';
import { Transaction } from './transaction.entity';

@Entity('receipts')
@Index('idx_receipts_user_id', ['userId'])
@Index('idx_receipts_transaction_id', ['transactionId'])
@Index('idx_receipts_ocr_processed', ['ocrProcessed'])
export class Receipt extends SoftDeletableEntity {
  @Column({ name: 'transaction_id', type: 'uuid', nullable: true })
  transactionId: string | null;

  @Column({ name: 'user_id', type: 'uuid' })
  userId: string;

  @Column({ name: 'file_name', type: 'varchar', length: 255 })
  fileName: string;

  @Column({ name: 'file_path', type: 'varchar', length: 500 })
  filePath: string;

  @Column({ name: 'file_size', type: 'int' })
  fileSize: number;

  @Column({ name: 'mime_type', type: 'varchar', length: 100 })
  mimeType: string;

  @Column({ name: 'thumbnail_path', type: 'varchar', length: 500, nullable: true })
  thumbnailPath: string | null;

  @Column({ name: 'ocr_text', type: 'text', nullable: true })
  ocrText: string | null;

  @Column({ name: 'ocr_data', type: 'jsonb', nullable: true })
  ocrData: Record<string, unknown> | null;

  @Column({ name: 'ocr_processed', type: 'boolean', default: false })
  ocrProcessed: boolean;

  @Column({ name: 'ocr_processed_at', type: 'timestamptz', nullable: true })
  ocrProcessedAt: Date | null;

  @Column({ name: 'merchant_name', type: 'varchar', length: 255, nullable: true })
  merchantName: string | null;

  @Column({ name: 'receipt_date', type: 'date', nullable: true })
  receiptDate: Date | null;

  @Column({ name: 'total_amount', type: 'decimal', precision: 15, scale: 2, nullable: true })
  totalAmount: number | null;

  @Column({ type: 'varchar', length: 3, nullable: true })
  currency: string | null;

  // Relations
  @OneToOne(() => Transaction, (transaction) => transaction.receipt, { onDelete: 'SET NULL' })
  @JoinColumn({ name: 'transaction_id' })
  transaction: Transaction | null;

  @ManyToOne(() => User, (user) => user.receipts, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'user_id' })
  user: User;
}
