import { defineConfig } from 'vitest/config';

export default defineConfig({
  resolve: { tsconfigPaths: true },
  test: {
    globals: true,
    root: './',
    include: ['**/*.e2e-spec.ts'],
    globalSetup: ['./test/setup-e2e.ts'],
    fileParallelism: false,
    env: {
      DATABASE_URL: process.env.TEST_DATABASE_URL ?? 'postgresql://rebebek:rebebek@localhost:5432/rebebek_test',
      JWT_SECRET: 'e2e-test-secret-0123456789',
      NODE_ENV: 'test',
    },
  },
});
