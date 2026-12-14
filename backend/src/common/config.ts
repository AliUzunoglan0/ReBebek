import { z } from 'zod';

export const envSchema = z.object({
  DATABASE_URL: z.string().min(1),
  JWT_SECRET: z.string().min(16),
  COMMISSION_RATE_BP: z.coerce.number().int().min(0).max(5000).default(800),
  PAYMENT_PROVIDER: z.enum(['mock']).default('mock'),
  CORS_ORIGINS: z.string().default(''),
  PUBLIC_BASE_URL: z.string().url().optional(),
  UPLOAD_DIR: z.string().optional(),
  PORT: z.coerce.number().int().default(3000),
  NODE_ENV: z.string().default('development'),
});

export type Env = z.infer<typeof envSchema>;

export function validateEnv(raw: Record<string, unknown>): Env {
  const parsed = envSchema.safeParse(raw);
  if (!parsed.success) {
    throw new Error(`Geçersiz ortam değişkenleri: ${parsed.error.message}`);
  }
  return parsed.data;
}
