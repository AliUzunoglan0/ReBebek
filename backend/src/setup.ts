import { INestApplication, StandardSchemaValidationPipe } from '@nestjs/common';
import express from 'express';
import { join } from 'node:path';
import { HttpErrorFilter } from './common/http-error.filter.js';

/** Uygulama ve testler aynı ayarlarla çalışsın diye ortak kurulum. */
export function configureApp(app: INestApplication) {
  app.setGlobalPrefix('v1', { exclude: ['health'] });
  app.useGlobalPipes(new StandardSchemaValidationPipe());
  app.useGlobalFilters(new HttpErrorFilter());
  const origins = (process.env.CORS_ORIGINS ?? '').split(',').map((s) => s.trim()).filter(Boolean);
  app.enableCors({ origin: origins.length ? origins : false });
  // Yüklenen fotoğraflar (dosya adları rastgele ve değişmez, uzun süre önbelleklenebilir).
  app.use('/uploads', express.static(process.env.UPLOAD_DIR ?? join(process.cwd(), 'uploads'), { maxAge: '30d', immutable: true, index: false }));
  // Railway gibi bir proxy arkasında gerçek istemci IP'si (hız sınırlama için).
  (app.getHttpAdapter().getInstance() as { set?: (k: string, v: unknown) => void }).set?.('trust proxy', 1);
}
