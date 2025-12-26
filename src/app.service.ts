import { Injectable } from '@nestjs/common';
import { InjectDataSource } from '@nestjs/typeorm';
import { DataSource } from 'typeorm';

export interface HealthCheckResult {
  status: 'healthy' | 'unhealthy';
  timestamp: string;
  version: string;
  database: {
    connected: boolean;
    type: string;
    database: string;
  };
}

@Injectable()
export class AppService {
  constructor(
    @InjectDataSource()
    private readonly dataSource: DataSource,
  ) {}

  getHello(): string {
    return 'Welcome to SkyWallet API';
  }

  async getHealth(): Promise<HealthCheckResult> {
    let dbConnected = false;
    let dbType = '';
    let dbName = '';

    try {
      if (this.dataSource.isInitialized) {
        await this.dataSource.query('SELECT 1');
        dbConnected = true;
        dbType = this.dataSource.options.type;
        dbName = (this.dataSource.options as { database?: string }).database || '';
      }
    } catch {
      dbConnected = false;
    }

    return {
      status: dbConnected ? 'healthy' : 'unhealthy',
      timestamp: new Date().toISOString(),
      version: '1.0.0',
      database: {
        connected: dbConnected,
        type: dbType,
        database: dbName,
      },
    };
  }
}
