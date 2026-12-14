import { Body, Controller, Get, HttpCode, Injectable, Module, NotFoundException, Param, Post, Query } from '@nestjs/common';
import { z } from 'zod';
import { Roles } from '../common/auth.decorators.js';
import { idSchema } from '../common/schemas.js';
import { PrismaService } from '../prisma/prisma.service.js';

const reportQuery = z.object({ status: z.enum(['OPEN', 'RESOLVED', 'DISMISSED']).default('OPEN') });
const resolveSchema = z.object({ action: z.enum(['RESOLVED', 'DISMISSED']) });

@Injectable()
export class AdminService {
  constructor(private readonly prisma: PrismaService) {}

  async stats() {
    const [users, activeListings, gifts, completed, revenue, boostRevenue, openReports] = await Promise.all([
      this.prisma.user.count({ where: { status: 'ACTIVE' } }),
      this.prisma.listing.count({ where: { status: 'ACTIVE' } }),
      this.prisma.listing.count({ where: { status: 'GIVEN' } }),
      this.prisma.order.count({ where: { status: 'COMPLETED' } }),
      this.prisma.order.aggregate({ where: { status: 'COMPLETED' }, _sum: { itemPrice: true, commissionAmount: true } }),
      this.prisma.payment.aggregate({ where: { purpose: 'BOOST', status: 'SUCCEEDED' }, _sum: { amount: true } }),
      this.prisma.report.count({ where: { status: 'OPEN' } }),
    ]);
    return {
      users, activeListings, giftsGiven: gifts, completedOrders: completed,
      grossMerchandiseValue: revenue._sum.itemPrice ?? 0,
      commissionRevenue: revenue._sum.commissionAmount ?? 0,
      boostRevenue: boostRevenue._sum.amount ?? 0,
      openReports,
    };
  }

  reports(status: 'OPEN' | 'RESOLVED' | 'DISMISSED') {
    return this.prisma.report.findMany({
      where: { status }, orderBy: { createdAt: 'asc' }, take: 200,
      include: { reporter: { select: { id: true, name: true } } },
    });
  }

  async resolve(id: string, action: 'RESOLVED' | 'DISMISSED') {
    const r = await this.prisma.report.updateMany({ where: { id, status: 'OPEN' }, data: { status: action, resolvedAt: new Date() } });
    if (r.count === 0) throw new NotFoundException({ code: 'REPORT_NOT_FOUND', message: 'Açık şikayet bulunamadı.' });
  }

  async setListing(id: string, status: 'REMOVED' | 'ACTIVE') {
    const r = await this.prisma.listing.updateMany({
      where: { id, status: status === 'REMOVED' ? { notIn: ['REMOVED', 'SOLD', 'GIVEN'] } : 'REMOVED' },
      data: { status },
    });
    if (r.count === 0) throw new NotFoundException({ code: 'LISTING_NOT_FOUND', message: 'İlan bulunamadı veya durumu uygun değil.' });
  }

  async setUser(id: string, status: 'BANNED' | 'ACTIVE') {
    const r = await this.prisma.user.updateMany({ where: { id, role: 'USER' }, data: { status } });
    if (r.count === 0) throw new NotFoundException({ code: 'USER_NOT_FOUND', message: 'Kullanıcı bulunamadı.' });
    if (status === 'BANNED') await this.prisma.refreshToken.updateMany({ where: { userId: id, revokedAt: null }, data: { revokedAt: new Date() } });
  }
}

@Roles('ADMIN')
@Controller('admin')
export class AdminController {
  constructor(private readonly admin: AdminService) {}

  @Get('stats') stats() { return this.admin.stats(); }

  @Get('reports')
  reports(@Query({ schema: reportQuery }) q: z.infer<typeof reportQuery>) { return this.admin.reports(q.status); }

  @HttpCode(204) @Post('reports/:id/resolve')
  async resolve(@Param('id', { schema: idSchema }) id: string, @Body({ schema: resolveSchema }) b: z.infer<typeof resolveSchema>) {
    await this.admin.resolve(id, b.action);
  }

  @HttpCode(204) @Post('listings/:id/remove')
  async removeListing(@Param('id', { schema: idSchema }) id: string) { await this.admin.setListing(id, 'REMOVED'); }

  @HttpCode(204) @Post('listings/:id/restore')
  async restoreListing(@Param('id', { schema: idSchema }) id: string) { await this.admin.setListing(id, 'ACTIVE'); }

  @HttpCode(204) @Post('users/:id/ban')
  async ban(@Param('id', { schema: idSchema }) id: string) { await this.admin.setUser(id, 'BANNED'); }

  @HttpCode(204) @Post('users/:id/unban')
  async unban(@Param('id', { schema: idSchema }) id: string) { await this.admin.setUser(id, 'ACTIVE'); }
}

@Module({ controllers: [AdminController], providers: [AdminService] })
export class AdminModule {}
