import { BadRequestException, Body, Controller, Get, HttpException, HttpStatus, Injectable, Module, NotFoundException, Param, Post } from '@nestjs/common';
import { z } from 'zod';
import { CurrentUser, Public, type AuthUser } from '../common/auth.decorators.js';
import { idSchema } from '../common/schemas.js';
import { ListingsModule } from '../listings/listings.module.js';
import { ListingsService } from '../listings/listings.service.js';
import { PaymentProvider } from '../payments/payment.provider.js';
import { PaymentsModule } from '../payments/payments.module.js';
import { PrismaService } from '../prisma/prisma.service.js';

const boostSchema = z.object({ packageCode: z.string().min(1).max(40), paymentToken: z.string().min(3).max(200) });

/** Ücretli öne çıkarma: ilan, süre boyunca arama ve ana sayfadaki "Öne çıkanlar" bloğunda gösterilir. */
@Injectable()
export class BoostsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly payments: PaymentProvider,
    private readonly listings: ListingsService,
  ) {}

  async packages() {
    const rows = await this.prisma.boostPackage.findMany({ where: { active: true }, orderBy: { sortOrder: 'asc' } });
    return rows.map((p) => ({ code: p.code, name: p.name, days: p.days, price: p.price }));
  }

  async boost(userId: string, listingId: string, packageCode: string, paymentToken: string) {
    const listing = await this.listings.ownListing(userId, listingId);
    if (listing.status !== 'ACTIVE') throw new BadRequestException({ code: 'LISTING_NOT_ACTIVE', message: 'Sadece yayındaki ilanlar öne çıkarılabilir.' });
    const pkg = await this.prisma.boostPackage.findUnique({ where: { code: packageCode } });
    if (!pkg || !pkg.active) throw new NotFoundException({ code: 'PACKAGE_NOT_FOUND', message: 'Paket bulunamadı.' });

    const result = await this.payments.charge({ amount: pkg.price, currency: 'TRY', paymentToken, description: `ReBebek öne çıkarma ${pkg.code}` });
    if (!result.ok) {
      await this.prisma.payment.create({
        data: { userId, purpose: 'BOOST', provider: this.payments.name, amount: pkg.price, status: 'FAILED', failureReason: result.reason },
      });
      throw new HttpException({ code: 'PAYMENT_FAILED', reason: result.reason, message: 'Ödeme alınamadı.' }, HttpStatus.PAYMENT_REQUIRED);
    }

    // Süresi devam eden bir öne çıkarma varsa yeni süre onun bitişine eklenir.
    const now = new Date();
    const startsAt = listing.boostedUntil && listing.boostedUntil > now ? listing.boostedUntil : now;
    const endsAt = new Date(startsAt.getTime() + pkg.days * 86_400_000);
    await this.prisma.$transaction(async (tx) => {
      const purchase = await tx.boostPurchase.create({
        data: { listingId, userId, packageId: pkg.id, price: pkg.price, startsAt, endsAt },
      });
      await tx.payment.create({
        data: {
          userId, purpose: 'BOOST', boostPurchaseId: purchase.id, provider: this.payments.name,
          providerRef: result.providerRef, amount: pkg.price, status: 'SUCCEEDED',
        },
      });
      await tx.listing.update({ where: { id: listingId }, data: { boostedUntil: endsAt } });
    });
    return { listingId, boostedUntil: endsAt };
  }
}

@Controller()
export class BoostsController {
  constructor(private readonly boosts: BoostsService) {}

  @Public()
  @Get('boost-packages')
  packages() {
    return this.boosts.packages();
  }

  @Post('listings/:id/boost')
  boost(@CurrentUser() user: AuthUser, @Param('id', { schema: idSchema }) id: string, @Body({ schema: boostSchema }) body: z.infer<typeof boostSchema>) {
    return this.boosts.boost(user.id, id, body.packageCode, body.paymentToken);
  }
}

@Module({ imports: [PaymentsModule, ListingsModule], controllers: [BoostsController], providers: [BoostsService] })
export class BoostsModule {}
