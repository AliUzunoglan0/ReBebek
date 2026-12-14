import { Injectable } from '@nestjs/common';
import { randomUUID } from 'node:crypto';

export interface ChargeRequest {
  amount: number; // kuruş
  currency: 'TRY';
  /** İstemcinin ödeme sağlayıcısından aldığı tek kullanımlık kart belirteci. Kart numarası sunucuya hiç gelmez. */
  paymentToken: string;
  description: string;
}

export type ChargeResult = { ok: true; providerRef: string } | { ok: false; reason: string };

/** Ödeme sağlayıcısı arayüzü. Gerçek entegrasyonda iyzico (veya PayTR) bu sınıfı uygular. */
export abstract class PaymentProvider {
  abstract readonly name: string;
  abstract charge(req: ChargeRequest): Promise<ChargeResult>;
  abstract refund(providerRef: string, amount: number): Promise<{ ok: boolean }>;
}

/**
 * Sahte sağlayıcı: para çekmez.
 * - `tok_success` → başarılı
 * - `tok_insufficient` → yetersiz bakiye
 * - diğer her şey → kart reddedildi
 */
@Injectable()
export class MockPaymentProvider extends PaymentProvider {
  readonly name = 'mock';

  async charge(req: ChargeRequest): Promise<ChargeResult> {
    if (req.paymentToken === 'tok_success') return { ok: true, providerRef: `mock_${randomUUID()}` };
    if (req.paymentToken === 'tok_insufficient') return { ok: false, reason: 'INSUFFICIENT_FUNDS' };
    return { ok: false, reason: 'CARD_DECLINED' };
  }

  async refund() {
    return { ok: true };
  }
}
