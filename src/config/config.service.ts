import { Injectable } from '@nestjs/common';
import * as dotenv from 'dotenv';

// Load .env file
dotenv.config();

@Injectable()
export class ConfigService {
  get(key: string, defaultValue?: string): string | undefined {
    return process.env[key] ?? defaultValue;
  }

  getNumber(key: string, defaultValue?: number): number {
    const value = process.env[key];
    if (!value) return defaultValue ?? 0;
    return parseInt(value, 10);
  }

  getBoolean(key: string, defaultValue?: boolean): boolean {
    const value = process.env[key];
    if (!value) return defaultValue ?? false;
    return value.toLowerCase() === 'true';
  }

  isProduction(): boolean {
    return process.env.NODE_ENV === 'production';
  }

  isDevelopment(): boolean {
    return process.env.NODE_ENV === 'development';
  }
}
