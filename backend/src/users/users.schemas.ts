import { z } from 'zod';

export const updateMeSchema = z.strictObject({
  name: z.string().trim().min(2).max(60),
  avatarUrl: z.url().max(500),
  city: z.string().trim().min(2).max(40),
  district: z.string().trim().min(2).max(40),
  lat: z.number().min(-90).max(90),
  lng: z.number().min(-180).max(180),
  locale: z.enum(['tr', 'en']),
}).partial();
export type UpdateMeBody = z.infer<typeof updateMeSchema>;
