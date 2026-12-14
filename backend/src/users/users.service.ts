import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service.js';
import type { UpdateMeBody } from './users.schemas.js';

@Injectable()
export class UsersService {
  constructor(private readonly prisma: PrismaService) {}

  async me(userId: string) {
    const u = await this.prisma.user.findUniqueOrThrow({ where: { id: userId } });
    return {
      id: u.id, email: u.email, name: u.name, phone: u.phone, phoneVerified: u.phoneVerified,
      avatarUrl: u.avatarUrl, city: u.city, district: u.district, lat: u.lat, lng: u.lng,
      role: u.role, locale: u.locale, createdAt: u.createdAt,
    };
  }

  async updateMe(userId: string, body: UpdateMeBody) {
    await this.prisma.user.update({ where: { id: userId }, data: body });
    return this.me(userId);
  }

  /** Hesap silme (KVKK, mağaza şartı): kişisel veriler silinir, işlem kayıtları anonim kalır. */
  async deleteMe(userId: string) {
    await this.prisma.$transaction([
      this.prisma.listing.updateMany({ where: { sellerId: userId, status: { in: ['ACTIVE', 'DRAFT', 'RESERVED'] } }, data: { status: 'REMOVED' } }),
      this.prisma.refreshToken.deleteMany({ where: { userId } }),
      this.prisma.user.update({
        where: { id: userId },
        data: {
          email: `deleted-${userId}@rebebek.invalid`, name: 'Silinmiş kullanıcı', passwordHash: null,
          phone: null, phoneVerified: false, avatarUrl: null, lat: null, lng: null, status: 'BANNED',
        },
      }),
    ]);
  }

  async publicProfile(id: string) {
    const u = await this.prisma.user.findUnique({ where: { id } });
    if (!u || u.status !== 'ACTIVE') throw new NotFoundException({ code: 'USER_NOT_FOUND', message: 'Kullanıcı bulunamadı.' });
    const [rating, giftsGiven, sales] = await Promise.all([
      this.prisma.review.aggregate({ where: { targetId: id }, _avg: { rating: true }, _count: true }),
      this.prisma.listing.count({ where: { sellerId: id, status: 'GIVEN' } }),
      this.prisma.order.count({ where: { sellerId: id, status: 'COMPLETED' } }),
    ]);
    return {
      id: u.id, name: u.name, avatarUrl: u.avatarUrl, city: u.city, district: u.district,
      phoneVerified: u.phoneVerified, memberSince: u.createdAt,
      rating: rating._avg.rating ? Math.round(rating._avg.rating * 10) / 10 : null,
      reviewCount: rating._count, giftsGiven, sales,
    };
  }

  async reviews(id: string) {
    const rows = await this.prisma.review.findMany({
      where: { targetId: id }, orderBy: { createdAt: 'desc' }, take: 50,
      include: { author: { select: { id: true, name: true, avatarUrl: true } } },
    });
    return rows.map((r) => ({ id: r.id, rating: r.rating, comment: r.comment, createdAt: r.createdAt, author: r.author }));
  }

  async block(userId: string, targetId: string) {
    if (userId === targetId) throw new BadRequestException({ code: 'INVALID', message: 'Kendinizi engelleyemezsiniz.' });
    await this.publicProfile(targetId);
    await this.prisma.block.upsert({
      where: { blockerId_blockedId: { blockerId: userId, blockedId: targetId } },
      create: { blockerId: userId, blockedId: targetId }, update: {},
    });
  }

  async unblock(userId: string, targetId: string) {
    await this.prisma.block.deleteMany({ where: { blockerId: userId, blockedId: targetId } });
  }
}
