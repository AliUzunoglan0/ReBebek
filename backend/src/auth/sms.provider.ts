import { Injectable, Logger } from '@nestjs/common';

export abstract class SmsProvider {
  abstract send(phone: string, text: string): Promise<void>;
}

/** Geliştirme sağlayıcısı: SMS göndermez, kodu loga yazar. Gerçek sağlayıcı (Netgsm vb.) aynı arayüzü uygular. */
@Injectable()
export class ConsoleSmsProvider extends SmsProvider {
  private readonly logger = new Logger('SMS');
  async send(phone: string, text: string) {
    this.logger.log(`${phone.slice(0, 6)}***: ${text}`);
  }
}
