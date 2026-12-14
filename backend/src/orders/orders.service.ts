import {
  BadRequestException, ConflictException, ForbiddenException, HttpException, HttpStatus, Injectable, NotFoundException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import type { Order, Prisma } from '@prisma/client';
import { PaymentProvider } from '../payments/payment.provider.js';
import { PrismaService } from '../prisma/prisma.service.js';
import { priceOrder } from './pricing.js';
import type { CreateOrderBody } from './orders.schemas.js';

/** Ödenmeyen sipariş bu süreden sonra düşer ve ilan yeniden yayına girer. */
const PAYMENT_WINDOW_MS = 30 * 60_000;

const notFound = () => new NotFoundException({ code: 'ORDER_NOT_FOUND', message: 'Sipariş bulunamadı.' });

@Injectable()
export class OrdersService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly payments: PaymentProvider,
    private readonly config: ConfigService,
  ) {}

  private get commissionRateBp(): number {
    return this.config.get<number>('COMMISSION_RATE_BP') ?? 800;
  }

  /** Alıcıya ödeme ekranında gösterilecek tutarlar. */
  async quote(listingId: string, shipping: boolean) {
    const listing = await this.prisma.listing.findUnique({ where: { id: listingId } });
    if (!listing || listing.type !== 'SALE' || listing.price == null || listing.status !== 'ACTIVE') {
      throw new NotFoundException({ code: 'LISTING_NOT_AVAILABLE', message: 'Bu ürün artık satın alınamıyor.' });
    }
    const p = priceOrder(listing.price, this.commissionRateBp, shipping);
    return { itemPrice: p.itemPrice, shippingFee: p.shippingFee, totalAmount: p.totalAmount };
  }

  async create(buyerId: string, body: CreateOrderBody) {
    await this.expireStale(body.listingId);
    const listing = await this.prisma.listing.findUnique({ where: { id: body.listingId } });
    if (!listing || listing.type !== 'SALE' || listing.price == null || listing.status !== 'ACTIVE') {
      throw new NotFoundException({ code: 'LISTING_NOT_AVAILABLE', message: 'Bu ürün artık satın alınamıyor.' });
    }
    if (listing.sellerId === buyerId) throw new ForbiddenException({ code: 'OWN_LISTING', message: 'Kendi ürününüzü satın alamazsınız.' });
    const shipping = body.deliveryMethod === 'SHIPPING';
    if ((shipping && listing.delivery === 'HAND') || (!shipping && listing.delivery === 'SHIPPING')) {
      throw new BadRequestException({ code: 'DELIVERY_NOT_OFFERED', message: 'Satıcı bu teslim yöntemini sunmuyor.' });
    }
    const pricing = priceOrder(listing.price, this.commissionRateBp, shipping);

    const order = await this.prisma.$transaction(async (tx) => {
      // İlanı aynı anda iki alıcı alamasın: sadece hâlâ ACTIVE ise rezerve edilir.
      const reserved = await tx.listing.updateMany({ where: { id: listing.id, status: 'ACTIVE' }, data: { status: 'RESERVED' } });
      if (reserved.count === 0) throw new ConflictException({ code: 'LISTING_NOT_AVAILABLE', message: 'Bu ürün az önce başka birine ayrıldı.' });
      return tx.order.create({
        data: {
          listingId: listing.id, buyerId, sellerId: listing.sellerId, ...pricing,
          deliveryMethod: body.deliveryMethod,
          shippingAddress: shipping ? (body.shippingAddress as Prisma.InputJsonValue) : undefined,
        },
      });
    });
    return this.view(order, buyerId);
  }

  async pay(buyerId: string, orderId: string, paymentToken: string) {
    const order = await this.prisma.order.findUnique({ where: { id: orderId } });
    if (!order || order.buyerId !== buyerId) throw notFound();
    if (order.status !== 'PENDING_PAYMENT') throw new BadRequestException({ code: 'NOT_PAYABLE', message: 'Bu sipariş ödenemez.' });
    if (Date.now() - order.createdAt.getTime() > PAYMENT_WINDOW_MS) {
      await this.cancelInternal(order);
      throw new BadRequestException({ code: 'ORDER_EXPIRED', message: 'Ödeme süresi doldu, ürün yeniden yayında.' });
    }

    // Aynı sipariş iki kez ödenmesin: satır kilitlenir, durum kilit altında yeniden kontrol edilir.
    const outcome = await this.prisma.$transaction(async (tx) => {
      await tx.$queryRaw`SELECT id FROM "Order" WHERE id = ${orderId} FOR UPDATE`;
      const locked = await tx.order.findUniqueOrThrow({ where: { id: orderId } });
      if (locked.status !== 'PENDING_PAYMENT') {
        throw new BadRequestException({ code: 'NOT_PAYABLE', message: 'Bu sipariş ödenemez.' });
      }
      const result = await this.payments.charge({
        amount: locked.totalAmount, currency: 'TRY', paymentToken, description: `ReBebek sipariş ${locked.id}`,
      });
      await tx.payment.create({
        data: {
          userId: buyerId, purpose: 'ORDER', orderId, provider: this.payments.name, amount: locked.totalAmount,
          status: result.ok ? 'SUCCEEDED' : 'FAILED',
          providerRef: result.ok ? result.providerRef : null,
          failureReason: result.ok ? null : result.reason,
        },
      });
      if (!result.ok) return result;
      const paid = await tx.order.update({ where: { id: orderId }, data: { status: 'PAID', paidAt: new Date() } });
      return { ok: true as const, paid };
    }, { timeout: 20_000 });
    if (!outcome.ok) {
      throw new HttpException({ code: 'PAYMENT_FAILED', reason: outcome.reason, message: 'Ödeme alınamadı.' }, HttpStatus.PAYMENT_REQUIRED);
    }
    const paid = outcome.paid;
    return this.view(paid, buyerId);
  }

  /** Satıcı ürünü kargoya verdi (ya da elden teslim etti). */
  async ship(sellerId: string, orderId: string, trackingCode?: string) {
    const order = await this.prisma.order.findUnique({ where: { id: orderId } });
    if (!order || order.sellerId !== sellerId) throw notFound();
    if (order.status !== 'PAID') throw new BadRequestException({ code: 'INVALID_TRANSITION', message: 'Sipariş kargoya verilemez.' });
    if (order.deliveryMethod === 'SHIPPING' && !trackingCode) {
      throw new BadRequestException({ code: 'TRACKING_REQUIRED', message: 'Kargo takip numarası girin.' });
    }
    const updated = await this.prisma.order.update({
      where: { id: orderId }, data: { status: 'SHIPPED', shippedAt: new Date(), trackingCode },
    });
    return this.view(updated, sellerId);
  }

  /** Alıcı ürünü teslim aldığını onaylar: sipariş tamamlanır, ilan satıldı olur, satıcıya ödeme serbest kalır. */
  async complete(buyerId: string, orderId: string) {
    const order = await this.prisma.order.findUnique({ where: { id: orderId } });
    if (!order || order.buyerId !== buyerId) throw notFound();
    // Elden teslimde kargo adımı yoktur: alıcı ödemeden sonra doğrudan teslim aldığını onaylar.
    const ready = order.status === 'SHIPPED' || (order.status === 'PAID' && order.deliveryMethod === 'HAND');
    if (!ready) throw new BadRequestException({ code: 'INVALID_TRANSITION', message: 'Sipariş henüz teslim edilmedi.' });
    const [updated] = await this.prisma.$transaction([
      this.prisma.order.update({ where: { id: orderId }, data: { status: 'COMPLETED', completedAt: new Date() } }),
      this.prisma.listing.update({ where: { id: order.listingId }, data: { status: 'SOLD' } }),
    ]);
    return this.view(updated, buyerId);
  }

  /** Ödeme öncesi iki taraf da iptal edebilir; ödendikten sonra kargoya verilmeden iptal edilirse iade yapılır. */
  async cancel(userId: string, orderId: string) {
    const order = await this.prisma.order.findUnique({ where: { id: orderId } });
    if (!order || (order.buyerId !== userId && order.sellerId !== userId)) throw notFound();
    if (!['PENDING_PAYMENT', 'PAID'].includes(order.status)) {
      throw new BadRequestException({ code: 'NOT_CANCELLABLE', message: 'Bu sipariş artık iptal edilemez.' });
    }
    const cancelled = await this.cancelInternal(order);
    return this.view(cancelled, userId);
  }

  async list(userId: string, role: 'buyer' | 'seller') {
    const rows = await this.prisma.order.findMany({
      where: role === 'buyer' ? { buyerId: userId } : { sellerId: userId },
      orderBy: { createdAt: 'desc' },
      take: 100,
    });
    return Promise.all(rows.map((o) => this.view(o, userId)));
  }

  async get(userId: string, orderId: string) {
    const order = await this.prisma.order.findUnique({ where: { id: orderId } });
    if (!order || (order.buyerId !== userId && order.sellerId !== userId)) throw notFound();
    return this.view(order, userId);
  }

  private async cancelInternal(order: Order) {
    if (order.status === 'PAID') {
      const payment = await this.prisma.payment.findFirst({ where: { orderId: order.id, status: 'SUCCEEDED' } });
      if (payment?.providerRef) {
        const refund = await this.payments.refund(payment.providerRef, payment.amount);
        if (!refund.ok) throw new BadRequestException({ code: 'REFUND_FAILED', message: 'İade yapılamadı, destekle iletişime geçin.' });
        await this.prisma.payment.update({ where: { id: payment.id }, data: { status: 'REFUNDED' } });
      }
    }
    const [updated] = await this.prisma.$transaction([
      this.prisma.order.update({ where: { id: order.id }, data: { status: 'CANCELLED', cancelledAt: new Date() } }),
      this.prisma.listing.updateMany({ where: { id: order.listingId, status: 'RESERVED' }, data: { status: 'ACTIVE' } }),
    ]);
    return updated;
  }

  /** Süresi geçmiş ödenmemiş siparişleri düşürür (zamanlayıcı yerine ihtiyaç anında). */
  private async expireStale(listingId: string) {
    const stale = await this.prisma.order.findMany({
      where: { listingId, status: 'PENDING_PAYMENT', createdAt: { lt: new Date(Date.now() - PAYMENT_WINDOW_MS) } },
    });
    for (const o of stale) await this.cancelInternal(o);
  }

  private async view(o: Order, viewerId: string) {
    const listing = await this.prisma.listing.findUnique({
      where: { id: o.listingId },
      include: { photos: { orderBy: { sortOrder: 'asc' }, take: 1 } },
    });
    const isSeller = o.sellerId === viewerId;
    return {
      id: o.id,
      role: isSeller ? 'SELLER' : 'BUYER',
      status: o.status,
      listing: listing ? { id: listing.id, title: listing.title, photoUrl: listing.photos[0]?.url ?? null } : null,
      itemPrice: o.itemPrice,
      shippingFee: o.shippingFee,
      totalAmount: o.totalAmount,
      // Komisyon ve satıcıya aktarılacak tutar yalnızca satıcıya gösterilir.
      commissionAmount: isSeller ? o.commissionAmount : undefined,
      sellerPayout: isSeller ? o.sellerPayout : undefined,
      deliveryMethod: o.deliveryMethod,
      shippingAddress: o.shippingAddress,
      trackingCode: o.trackingCode,
      paymentDeadline: o.status === 'PENDING_PAYMENT' ? new Date(o.createdAt.getTime() + PAYMENT_WINDOW_MS) : null,
      createdAt: o.createdAt,
      paidAt: o.paidAt,
      shippedAt: o.shippedAt,
      completedAt: o.completedAt,
      cancelledAt: o.cancelledAt,
    };
  }
}
