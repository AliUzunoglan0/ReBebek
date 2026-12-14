import { BadRequestException, Body, ConflictException, Controller, ForbiddenException, Injectable, Module, Post } from '@nestjs/common';
import { z } from 'zod';
import { CurrentUser, type AuthUser } from '../common/auth.decorators.js';
import { PrismaService } from '../prisma/prisma.service.js';

const reviewSchema = z.object({
  listingId: z.string().min(1).max(40),
  rating: z.number().int().min(1).max(5),
  comment: z.string().trim().max(500).optional(),
});

/** Değerlendirme sadece tamamlanmış bir satışın ya da teslim edilmiş bir hediyenin iki tarafınca yapılabilir. */
@Injectable()
export class ReviewsService {
  constructor(private readonly prisma: PrismaService) {}

  async create(authorId: string, body: z.infer<typeof reviewSchema>) {
    const targetId = await this.counterpart(authorId, body.listingId);
    if (!targetId) throw new ForbiddenException({ code: 'NOT_ELIGIBLE', message: 'Bu işlemi değerlendiremezsiniz.' });
    const exists = await this.prisma.review.findUnique({ where: { authorId_listingId: { authorId, listingId: body.listingId } } });
    if (exists) throw new ConflictException({ code: 'ALREADY_REVIEWED', message: 'Bu işlemi zaten değerlendirdiniz.' });
    const r = await this.prisma.review.create({ data: { authorId, targetId, ...body } });
    return { id: r.id, rating: r.rating, comment: r.comment, createdAt: r.createdAt };
  }

  private async counterpart(userId: string, listingId: string): Promise<string | null> {
    const listing = await this.prisma.listing.findUnique({ where: { id: listingId } });
    if (!listing) throw new BadRequestException({ code: 'LISTING_NOT_FOUND', message: 'İlan bulunamadı.' });
    if (listing.type === 'SALE') {
      const order = await this.prisma.order.findFirst({ where: { listingId, status: 'COMPLETED' } });
      if (!order) return null;
      return order.buyerId === userId ? order.sellerId : order.sellerId === userId ? order.buyerId : null;
    }
    if (listing.status !== 'GIVEN') return null;
    const accepted = await this.prisma.giftRequest.findFirst({ where: { listingId, status: 'ACCEPTED' } });
    if (!accepted) return null;
    return accepted.requesterId === userId ? listing.sellerId : listing.sellerId === userId ? accepted.requesterId : null;
  }
}

@Controller('reviews')
export class ReviewsController {
  constructor(private readonly reviews: ReviewsService) {}

  @Post()
  create(@CurrentUser() user: AuthUser, @Body({ schema: reviewSchema }) body: z.infer<typeof reviewSchema>) {
    return this.reviews.create(user.id, body);
  }
}

@Module({ controllers: [ReviewsController], providers: [ReviewsService] })
export class ReviewsModule {}
