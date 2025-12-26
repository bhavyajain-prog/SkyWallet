import { Entity, Column, ManyToOne, JoinColumn } from 'typeorm';
import { BaseEntity } from './base.entity';
import { User } from './user.entity';

@Entity('notification_preferences')
export class NotificationPreference extends BaseEntity {
  @Column({ name: 'user_id', type: 'uuid', unique: true })
  userId: string;

  @Column({ name: 'email_enabled', type: 'boolean', default: true })
  emailEnabled: boolean;

  @Column({ name: 'push_enabled', type: 'boolean', default: true })
  pushEnabled: boolean;

  @Column({ name: 'budget_alerts', type: 'boolean', default: true })
  budgetAlerts: boolean;

  @Column({ name: 'bill_reminders', type: 'boolean', default: true })
  billReminders: boolean;

  @Column({ name: 'weekly_summary', type: 'boolean', default: true })
  weeklySummary: boolean;

  @Column({ name: 'monthly_report', type: 'boolean', default: true })
  monthlyReport: boolean;

  // Relations
  @ManyToOne(() => User, (user) => user.notificationPreferences, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'user_id' })
  user: User;
}
