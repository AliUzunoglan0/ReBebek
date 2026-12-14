import { priceOrder, SHIPPING_FEE } from './pricing.js';

describe('priceOrder', () => {
  it('kesilen komisyonu ürün fiyatından hesaplar', () => {
    const p = priceOrder(25_000, 800, false);
    expect(p).toEqual({
      itemPrice: 25_000, shippingFee: 0, totalAmount: 25_000,
      commissionRateBp: 800, commissionAmount: 2_000, sellerPayout: 23_000,
    });
  });

  it('kargoyu alıcıya ekler ama komisyona katmaz', () => {
    const p = priceOrder(10_000, 800, true);
    expect(p.totalAmount).toBe(10_000 + SHIPPING_FEE);
    expect(p.commissionAmount).toBe(800);
    expect(p.sellerPayout).toBe(9_200);
  });

  it('kuruş küsuratını yuvarlar', () => {
    expect(priceOrder(1_999, 800, false).commissionAmount).toBe(160);
  });
});
