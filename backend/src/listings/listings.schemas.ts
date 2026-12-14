import { z } from 'zod';

const conditions = ['NEW_WITH_TAGS', 'VERY_GOOD', 'GOOD', 'USED'] as const;

const baseFields = {
  categoryId: z.string().min(1).max(40),
  title: z.string().trim().min(3).max(80),
  description: z.string().trim().min(10).max(2000),
  negotiable: z.boolean().default(false),
  condition: z.enum(conditions),
  ageMinMonths: z.number().int().min(0).max(144),
  ageMaxMonths: z.number().int().min(0).max(144),
  size: z.string().trim().max(20).optional(),
  gender: z.enum(['GIRL', 'BOY', 'UNISEX']).default('UNISEX'),
  brand: z.string().trim().max(40).optional(),
  delivery: z.enum(['HAND', 'SHIPPING', 'BOTH']).default('HAND'),
  city: z.string().trim().min(2).max(40),
  district: z.string().trim().min(2).max(40),
  lat: z.number().min(-90).max(90).optional(),
  lng: z.number().min(-180).max(180).optional(),
  photos: z.array(z.url().max(500)).min(1).max(8),
};

const ageOk = (v: { ageMinMonths?: number; ageMaxMonths?: number }) =>
  v.ageMinMonths === undefined || v.ageMaxMonths === undefined || v.ageMinMonths <= v.ageMaxMonths;

/** Satılık ilanda fiyat zorunlu (kuruş, en az 1 TL); hediye ilanında fiyat olmaz. */
export const createListingSchema = z
  .discriminatedUnion('type', [
    z.strictObject({ ...baseFields, type: z.literal('SALE'), price: z.number().int().min(100).max(10_000_000) }),
    z.strictObject({ ...baseFields, type: z.literal('GIFT') }),
  ])
  .refine(ageOk, { message: 'Yaş aralığı geçersiz', path: ['ageMaxMonths'] });
export type CreateListingBody = z.infer<typeof createListingSchema>;

export const updateListingSchema = z
  .strictObject({ ...baseFields, price: z.number().int().min(100).max(10_000_000) })
  .partial()
  .refine(ageOk, { message: 'Yaş aralığı geçersiz', path: ['ageMaxMonths'] });
export type UpdateListingBody = z.infer<typeof updateListingSchema>;

export const statusSchema = z.object({ status: z.enum(['ACTIVE', 'RESERVED', 'SOLD', 'GIVEN', 'REMOVED']) });

const csv = <T extends readonly [string, ...string[]]>(values: T) =>
  z.string().transform((s) => s.split(',').filter(Boolean)).pipe(z.array(z.enum(values)).max(values.length));

export const searchSchema = z.object({
  q: z.string().trim().max(80).optional(),
  category: z.string().max(60).optional(), // id veya slug; alt kategoriler dahil
  type: z.enum(['SALE', 'GIFT']).optional(),
  ageMonths: z.coerce.number().int().min(0).max(144).optional(),
  size: z.string().max(20).optional(),
  condition: csv(conditions).optional(),
  gender: z.enum(['GIRL', 'BOY', 'UNISEX']).optional(),
  priceMin: z.coerce.number().int().min(0).optional(),
  priceMax: z.coerce.number().int().min(0).optional(),
  city: z.string().max(40).optional(),
  lat: z.coerce.number().min(-90).max(90).optional(),
  lng: z.coerce.number().min(-180).max(180).optional(),
  radiusKm: z.coerce.number().min(1).max(500).optional(),
  sellerId: z.string().max(40).optional(),
  sort: z.enum(['newest', 'price_asc', 'price_desc']).default('newest'),
  cursor: z.string().max(40).optional(),
  limit: z.coerce.number().int().min(1).max(50).default(20),
});
export type SearchQuery = z.infer<typeof searchSchema>;
