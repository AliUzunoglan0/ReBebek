import { ForbiddenException, Injectable, NotFoundException } from '@nestjs/common';
import { EventEmitter } from 'node:events';
import { PrismaService } from '../prisma/prisma.service.js';

export interface ChatEvent {
  userIds: string[];
  event: 'message:new' | 'message:read';
  payload: unknown;
}

const notFound = () => new NotFoundException({ code: 'CONVERSATION_NOT_FOUND', message: 'Sohbet bulunamadı.' });

@Injectable()
export class ChatService {
  /** Gateway bu yayını dinleyip ilgili kullanıcıların soketlerine iletir. */
  readonly events = new EventEmitter();

  constructor(private readonly prisma: PrismaService) {}

  /** İlan için alıcı ile satıcı arasındaki sohbeti açar ya da var olanı döner. */
  async open(buyerId: string, listingId: string) {
    const listing = await this.prisma.listing.findUnique({ where: { id: listingId } });
    if (!listing || ['REMOVED', 'DRAFT'].includes(listing.status)) {
      throw new NotFoundException({ code: 'LISTING_NOT_FOUND', message: 'İlan bulunamadı.' });
    }
    if (listing.sellerId === buyerId) throw new ForbiddenException({ code: 'OWN_LISTING', message: 'Kendi ilanınıza mesaj atamazsınız.' });
    await this.assertNotBlocked(buyerId, listing.sellerId);
    const conv = await this.prisma.conversation.upsert({
      where: { listingId_buyerId: { listingId, buyerId } },
      create: { listingId, buyerId, sellerId: listing.sellerId },
      update: {},
    });
    return this.summary(conv.id, buyerId);
  }

  async list(userId: string) {
    const convs = await this.prisma.conversation.findMany({
      where: { OR: [{ buyerId: userId }, { sellerId: userId }] },
      orderBy: { lastMessageAt: 'desc' },
      take: 100,
      select: { id: true },
    });
    return Promise.all(convs.map((c) => this.summary(c.id, userId)));
  }

  async messages(userId: string, conversationId: string, cursor?: string, limit = 30) {
    await this.member(userId, conversationId);
    const rows = await this.prisma.message.findMany({
      where: { conversationId },
      orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
      take: limit + 1,
      ...(cursor ? { cursor: { id: cursor }, skip: 1 } : {}),
    });
    const hasMore = rows.length > limit;
    const items = (hasMore ? rows.slice(0, limit) : rows).map((m) => this.message(m));
    return { items, nextCursor: hasMore ? items[items.length - 1].id : null };
  }

  async send(userId: string, conversationId: string, body: { text?: string; imageUrl?: string }) {
    const conv = await this.member(userId, conversationId);
    const other = conv.buyerId === userId ? conv.sellerId : conv.buyerId;
    await this.assertNotBlocked(userId, other);
    const [msg] = await this.prisma.$transaction([
      this.prisma.message.create({ data: { conversationId, senderId: userId, text: body.text, imageUrl: body.imageUrl } }),
      this.prisma.conversation.update({ where: { id: conversationId }, data: { lastMessageAt: new Date() } }),
    ]);
    const out = this.message(msg);
    this.events.emit('chat', { userIds: [conv.buyerId, conv.sellerId], event: 'message:new', payload: out } satisfies ChatEvent);
    return out;
  }

  /** Sistem mesajı: örn. hediye kabul edildiğinde sohbete düşen bilgi notu. */
  async systemMessage(conversationId: string, senderId: string, text: string) {
    return this.send(senderId, conversationId, { text });
  }

  async markRead(userId: string, conversationId: string) {
    const conv = await this.member(userId, conversationId);
    await this.prisma.message.updateMany({
      where: { conversationId, senderId: { not: userId }, readAt: null },
      data: { readAt: new Date() },
    });
    this.events.emit('chat', {
      userIds: [conv.buyerId, conv.sellerId], event: 'message:read', payload: { conversationId, readerId: userId },
    } satisfies ChatEvent);
  }

  async member(userId: string, conversationId: string) {
    const conv = await this.prisma.conversation.findUnique({ where: { id: conversationId } });
    if (!conv || (conv.buyerId !== userId && conv.sellerId !== userId)) throw notFound();
    return conv;
  }

  private async summary(conversationId: string, userId: string) {
    const c = await this.prisma.conversation.findUniqueOrThrow({
      where: { id: conversationId },
      include: {
        listing: { include: { photos: { orderBy: { sortOrder: 'asc' }, take: 1 } } },
        buyer: { select: { id: true, name: true, avatarUrl: true } },
        seller: { select: { id: true, name: true, avatarUrl: true } },
        messages: { orderBy: { createdAt: 'desc' }, take: 1 },
      },
    });
    const unread = await this.prisma.message.count({ where: { conversationId, senderId: { not: userId }, readAt: null } });
    return {
      id: c.id,
      role: c.buyerId === userId ? 'BUYER' : 'SELLER',
      otherUser: c.buyerId === userId ? c.seller : c.buyer,
      listing: {
        id: c.listing.id, title: c.listing.title, type: c.listing.type, price: c.listing.price,
        status: c.listing.status, photoUrl: c.listing.photos[0]?.url ?? null,
      },
      lastMessage: c.messages[0] ? this.message(c.messages[0]) : null,
      unreadCount: unread,
      lastMessageAt: c.lastMessageAt,
    };
  }

  private message(m: { id: string; conversationId: string; senderId: string; text: string | null; imageUrl: string | null; readAt: Date | null; createdAt: Date }) {
    return { id: m.id, conversationId: m.conversationId, senderId: m.senderId, text: m.text, imageUrl: m.imageUrl, readAt: m.readAt, createdAt: m.createdAt };
  }

  private async assertNotBlocked(a: string, b: string) {
    const blocked = await this.prisma.block.count({
      where: { OR: [{ blockerId: a, blockedId: b }, { blockerId: b, blockedId: a }] },
    });
    if (blocked) throw new ForbiddenException({ code: 'BLOCKED', message: 'Bu kullanıcıyla mesajlaşamazsınız.' });
  }
}
