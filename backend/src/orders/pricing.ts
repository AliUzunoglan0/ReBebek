/** Kargo ücreti (kuruş). Gerçek kargo entegrasyonuna kadar sabit. */
export const SHIPPING_FEE = 4990;

export interface OrderPricing {
  itemPrice: number;
  shippingFee: number;
  totalAmount: number;
  commissionRateBp: number;
  commissionAmount: number;
  sellerPayout: number;
}

/**
 * Satıştan pay modeli: komisyon ürün fiyatından kesilir, kargo ücretine uygulanmaz.
 * Alıcı ürün + kargo öder; satıcıya ürün fiyatı eksi komisyon aktarılır.
 */
export function priceOrder(itemPrice: number, commissionRateBp: number, shipping: boolean): OrderPricing {
  const shippingFee = shipping ? SHIPPING_FEE : 0;
  const commissionAmount = Math.round((itemPrice * commissionRateBp) / 10_000);
  return {
    itemPrice,
    shippingFee,
    totalAmount: itemPrice + shippingFee,
    commissionRateBp,
    commissionAmount,
    sellerPayout: itemPrice - commissionAmount,
  };
}
