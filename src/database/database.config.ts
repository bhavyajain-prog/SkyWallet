import { TypeOrmModuleOptions } from '@nestjs/typeorm';
import { ConfigService } from '../config/config.service';

export const getDatabaseConfig = (configService: ConfigService): TypeOrmModuleOptions => ({
  type: 'postgres',
  host: configService.get('DB_HOST') || 'localhost',
  port: configService.getNumber('DB_PORT', 5432),
  username: configService.get('DB_USERNAME') || 'skywallet_user',
  password: configService.get('DB_PASSWORD') || 'skywallet_secure_pass_2024',
  database: configService.get('DB_NAME') || 'skywallet_db',
  entities: [__dirname + '/entities/*.entity{.ts,.js}'],
  synchronize: false, // We use migrations, not auto-sync
  logging: configService.isDevelopment(),
  ssl: configService.getBoolean('DB_SSL', false)
    ? {
        rejectUnauthorized: configService.getBoolean('DB_SSL_REJECT_UNAUTHORIZED', true),
      }
    : false,
  poolSize: configService.getNumber('DB_POOL_SIZE', 10),
  extra: {
    max: configService.getNumber('DB_POOL_SIZE', 10),
    idleTimeoutMillis: 30000,
    connectionTimeoutMillis: 10000,
  },
});

export default getDatabaseConfig;
