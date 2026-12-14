import { execSync } from 'node:child_process';
import { PrismaClient } from '@prisma/client';

const url = process.env.TEST_DATABASE_URL ?? 'postgresql://rebebek:rebebek@localhost:5432/rebebek_test';

// E2E testleri ayrı bir veritabanında çalışır. Yanlışlıkla gerçek veritabanını boşaltmamak için
// adı `_test` ile bitmeyen bir veritabanında çalışmayı reddeder.
export default async function setup() {
  const dbName = new URL(url).pathname.slice(1);
  if (!dbName.endsWith('_test')) throw new Error(`E2E testleri sadece *_test veritabanında çalışır (verilen: ${dbName})`);
  const env = { ...process.env, DATABASE_URL: url };
  execSync('npx prisma migrate deploy', { stdio: 'inherit', env });
  const prisma = new PrismaClient({ datasources: { db: { url } } });
  const tables = await prisma.$queryRaw<{ tablename: string }[]>`
    SELECT tablename FROM pg_tables WHERE schemaname = 'public' AND tablename <> '_prisma_migrations'`;
  if (tables.length) {
    await prisma.$executeRawUnsafe(`TRUNCATE ${tables.map((t) => `"${t.tablename}"`).join(', ')} CASCADE`);
  }
  await prisma.$disconnect();
  execSync('npx prisma db seed', { stdio: 'inherit', env });
}
