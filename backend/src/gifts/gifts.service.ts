import { BadRequestException, ConflictException, ForbiddenException, Injectable, NotFoundException } from '@nestjs/common';
import { ChatService } from '../chat/chat.service.js';
import { PrismaService } from '../prisma/prisma.service.js';

/** Bir kullanıcının aynı anda bekleyebileceği en fazla hediye talebi (kötüye kullanımı sınırlar). */
export const MAX_PENDING_REQUESTS = 5;

const requestNotFound = () => new NotFoundException({ code: 'REQUEST_NOT_FOUND', message: 'Talep bulunamadı.' });

@Injectable()
export class GiftsService {
  constructor(private readonly prisma: PrismaService, private readonly chat: ChatService) {}

  async request(userId: string, listingId: string, note: string) {
    const listing = await this.prisma.listing.findUnique({ where: { id: listingId } });
    if (!listing || listing.type !== 'GIFT' || listing.status !== 'ACTIVE') {
      throw new NotFoundException({ code: 'LISTING_NOT_AVAILABLE', message: 'Bu hediye artık talep edilemiyor.' });
    }
    if (listing.sellerId === userId) throw new ForbiddenException({ code: 'OWN_LISTING', message: 'Kendi ilanınızı talep edemezsiniz.' });
    const pending = await this.prisma.giftRequest.count({ where: { requesterId: userId, status: 'PENDING' } });
    if (pending >= MAX_PENDING_REQUESTS) {
      throw new BadRequestException({ code: 'TOO_MANY_REQUESTS', message: `Aynı anda en fazla ${MAX_PENDING_REQUESTS} bekleyen talebiniz olabilir.` });
    }
    const existing = await this.prisma.giftRequest.findUnique({ where: { listingId_requesterId: { listingId, requesterId: userId } } });
    if (existing && existing.status !== 'CANCELLED') {
      throw new ConflictException({ code: 'ALREADY_REQUESTED', message: 'Bu hediyeyi zaten talep ettiniz.' });
    }
    const req = existing
      ? await this.prisma.giftRequest.update({ where: { id: existing.id }, data: { note, status: 'PENDING' } })
      : await this.prisma.giftRequest.create({ data: { listingId, requesterId: userId, note } });
    return { id: req.id, status: req.status, note: req.note, createdAt: req.createdAt };
  }

  /** İlan sahibi için: bekleyen ve sonuçlanmış talepler, talep edenin güven bilgileriyle. */
  async forListing(ownerId: string, listingId: string) {
    const listing = await this.prisma.listing.findUnique({ where: { id: listingId } });
    if (!listing || listing.status === 'REMOVED') throw new NotFoundException({ code: 'LISTING_NOT_FOUND', message: 'İlan bulunamadı.' });
    if (listing.sellerId !== ownerId) throw new ForbiddenException({ code: 'NOT_OWNER', message: 'Bu ilan size ait değil.' });
    const rows = await this.prisma.giftRequest.findMany({
      where: { listingId, status: { not: 'CANCELLED' } },
      orderBy: { createdAt: 'asc' },
      include: { requester: { select: { id: true, name: true, avatarUrl: true, phoneVerified: true, createdAt: true, district: true } } },
    });
    const ratings = await this.prisma.review.groupBy({
      by: ['targetId'], where: { targetId: { in: rows.map((r) => r.requesterId) } }, _avg: { rating: true },
    });
    const rating = new Map(ratings.map((r) => [r.targetId, r._avg.rating]));
    return rows.map((r) => ({
      id: r.id, status: r.status, note: r.note, createdAt: r.createdAt,
      requester: { ...r.requester, rating: rating.get(r.requesterId) ? Math.round(rating.get(r.requesterId)! * 10) / 10 : null },
    }));
  }

  /** Verici birini seçer: diğer talepler reddedilir, ilan rezerve olur, seçilenle sohbet açılır. */
  async accept(ownerId: string, requestId: string) {
    const req = await this.ownedRequest(ownerId, requestId);
    if (req.status !== 'PENDING') throw new BadRequestException({ code: 'NOT_PENDING', message: 'Bu talep artık beklemede değil.' });
    await this.prisma.$transaction(async (tx) => {
      const reserved = await tx.listing.updateMany({ where: { id: req.listingId, status: 'ACTIVE' }, data: { status: 'RESERVED' } });
      if (reserved.count === 0) throw new ConflictException({ code: 'LISTING_NOT_AVAILABLE', message: 'İlan artık müsait değil.' });
      await tx.giftRequest.update({ where: { id: requestId }, data: { status: 'ACCEPTED' } });
      await tx.giftRequest.updateMany({
        where: { listingId: req.listingId, id: { not: requestId }, status: 'PENDING' },
        data: { status: 'DECLINED' },
      });
    });
    const conv = await this.prisma.conversation.upsert({
      where: { listingId_buyerId: { listingId: req.listingId, buyerId: req.requesterId } },
      create: { listingId: req.listingId, buyerId: req.requesterId, sellerId: ownerId },
      update: {},
    });
    await this.chat.systemMessage(conv.id, ownerId, 'Hediyeyi sana ayırdım! Teslim için yer ve saat konuşalım.');
    return { requestId, status: 'ACCEPTED', conversationId: conv.id };
  }

  async decline(ownerId: string, requestId: string) {
    const req = await this.ownedRequest(ownerId, requestId);
    if (req.status !== 'PENDING') throw new BadRequestException({ code: 'NOT_PENDING', message: 'Bu talep artık beklemede değil.' });
    await this.prisma.giftRequest.update({ where: { id: requestId }, data: { status: 'DECLINED' } });
    return { requestId, status: 'DECLINED' };
  }

  /** Talep eden vazgeçer. Kabul edilmiş talepten vazgeçilirse ilan yeniden yayına döner. */
  async cancel(userId: string, requestId: string) {
    const req = await this.prisma.giftRequest.findUnique({ where: { id: requestId } });
    if (!req || req.requesterId !== userId) throw requestNotFound();
    if (!['PENDING', 'ACCEPTED'].includes(req.status)) throw new BadRequestException({ code: 'NOT_CANCELLABLE', message: 'Bu talep iptal edilemez.' });
    await this.prisma.$transaction(async (tx) => {
      await tx.giftRequest.update({ where: { id: requestId }, data: { status: 'CANCELLED' } });
      if (req.status === 'ACCEPTED') {
        await tx.listing.updateMany({ where: { id: req.listingId, status: 'RESERVED' }, data: { status: 'ACTIVE' } });
      }
    });
  }

  async mine(userId: string) {
    const rows = await this.prisma.giftRequest.findMany({
      where: { requesterId: userId, status: { not: 'CANCELLED' } },
      orderBy: { createdAt: 'desc' },
      include: { listing: { include: { photos: { orderBy: { sortOrder: 'asc' }, take: 1 } } } },
    });
    return rows.map((r) => ({
      id: r.id, status: r.status, note: r.note, createdAt: r.createdAt,
      listing: { id: r.listing.id, title: r.listing.title, status: r.listing.status, photoUrl: r.listing.photos[0]?.url ?? null },
    }));
  }

  private async ownedRequest(ownerId: string, requestId: string) {
    const req = await this.prisma.giftRequest.findUnique({ where: { id: requestId }, include: { listing: true } });
    if (!req || req.listing.sellerId !== ownerId) throw requestNotFound();
    return req;
  }
}
