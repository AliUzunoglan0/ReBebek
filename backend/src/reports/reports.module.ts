import { Body, Controller, Injectable, Module, Post } from '@nestjs/common';
import { z } from 'zod';
import { CurrentUser, type AuthUser } from '../common/auth.decorators.js';
import { PrismaService } from '../prisma/prisma.service.js';

/** Bu kadar farklı kişiden şikayet alan ilan, moderatör bakana kadar yayından kalkar. */
export const AUTO_HIDE_THRESHOLD = 3;

const reportSchema = z.object({
  targetType: z.enum(['LISTING', 'USER', 'MESSAGE']),
  targetId: z.string().min(1).max(40),
  reason: z.enum(['PROHIBITED_ITEM', 'SCAM', 'INAPPROPRIATE', 'SPAM', 'CHILD_SAFETY', 'OTHER']),
  description: z.string().trim().max(1000).optional(),
});

@Injectable()
export class ReportsService {
  constructor(private readonly prisma: PrismaService) {}

  async create(reporterId: string, body: z.infer<typeof reportSchema>) {
    const dup = await this.prisma.report.findFirst({
      where: { reporterId, targetType: body.targetType, targetId: body.targetId, status: 'OPEN' },
    });
    if (dup) return { id: dup.id, status: dup.status };
    const report = await this.prisma.report.create({ data: { reporterId, ...body } });
    if (body.targetType === 'LISTING') {
      const reporters = await this.prisma.report.groupBy({
        by: ['reporterId'], where: { targetType: 'LISTING', targetId: body.targetId, status: 'OPEN' },
      });
      if (reporters.length >= AUTO_HIDE_THRESHOLD) {
        await this.prisma.listing.updateMany({ where: { id: body.targetId, status: 'ACTIVE' }, data: { status: 'REMOVED' } });
      }
    }
    return { id: report.id, status: report.status };
  }
}

@Controller('reports')
export class ReportsController {
  constructor(private readonly reports: ReportsService) {}

  @Post()
  create(@CurrentUser() user: AuthUser, @Body({ schema: reportSchema }) body: z.infer<typeof reportSchema>) {
    return this.reports.create(user.id, body);
  }
}

@Module({ controllers: [ReportsController], providers: [ReportsService] })
export class ReportsModule {}
