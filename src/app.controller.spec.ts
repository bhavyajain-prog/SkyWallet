import { Test, TestingModule } from '@nestjs/testing';
import { AppController } from './app.controller';
import { AppService } from './app.service';
import { DataSource } from 'typeorm';

describe('AppController', () => {
  let appController: AppController;

  // Mock DataSource
  const mockDataSource = {
    isInitialized: true,
    query: jest.fn().mockResolvedValue([{ value: 1 }]),
    options: {
      type: 'postgres',
      database: 'skywallet_db',
    },
  };

  beforeEach(async () => {
    const app: TestingModule = await Test.createTestingModule({
      controllers: [AppController],
      providers: [
        AppService,
        {
          provide: DataSource,
          useValue: mockDataSource,
        },
      ],
    }).compile();

    appController = app.get<AppController>(AppController);
  });

  describe('root', () => {
    it('should return welcome message', () => {
      expect(appController.getHello()).toBe('Welcome to SkyWallet API');
    });
  });

  describe('health', () => {
    it('should return health status', async () => {
      const health = await appController.getHealth();
      expect(health.status).toBe('healthy');
      expect(health.database.connected).toBe(true);
      expect(health.database.database).toBe('skywallet_db');
    });
  });
});
