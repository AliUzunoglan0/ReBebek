import { z } from 'zod';

export const registerSchema = z.object({
  email: z.string().trim().toLowerCase().pipe(z.email()),
  password: z.string().min(8).max(128),
  name: z.string().trim().min(2).max(60),
});
export type RegisterBody = z.infer<typeof registerSchema>;

export const loginSchema = z.object({
  email: z.string().trim().toLowerCase().pipe(z.email()),
  password: z.string().min(1).max(128),
});
export type LoginBody = z.infer<typeof loginSchema>;

export const refreshSchema = z.object({ refreshToken: z.string().min(20).max(200) });

// Türkiye cep telefonu: +905xxxxxxxxx
export const phoneSchema = z.object({ phone: z.string().regex(/^\+905\d{9}$/) });
export const verifyPhoneSchema = z.object({
  phone: z.string().regex(/^\+905\d{9}$/),
  code: z.string().regex(/^\d{6}$/),
});
