import { z } from 'zod';

export const addressSchema = z.object({
  fullName: z.string().trim().min(3).max(80),
  phone: z.string().regex(/^\+905\d{9}$/),
  city: z.string().trim().min(2).max(40),
  district: z.string().trim().min(2).max(40),
  line: z.string().trim().min(5).max(250),
});

export const createOrderSchema = z.discriminatedUnion('deliveryMethod', [
  z.object({ listingId: z.string().min(1).max(40), deliveryMethod: z.literal('HAND') }),
  z.object({ listingId: z.string().min(1).max(40), deliveryMethod: z.literal('SHIPPING'), shippingAddress: addressSchema }),
]);
export type CreateOrderBody = z.infer<typeof createOrderSchema> & { shippingAddress?: z.infer<typeof addressSchema> };

export const paySchema = z.object({ paymentToken: z.string().min(3).max(200) });
export const shipSchema = z.object({ trackingCode: z.string().trim().min(4).max(40).optional() });
export const quoteSchema = z.object({ deliveryMethod: z.enum(['HAND', 'SHIPPING']).default('HAND') });
export const listSchema = z.object({ role: z.enum(['buyer', 'seller']).default('buyer') });
