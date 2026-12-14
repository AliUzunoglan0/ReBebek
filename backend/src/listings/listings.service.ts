import { BadRequestException, ForbiddenException, Injectable, NotFoundException } from '@nestjs/common';
import type { Listing, ListingPhoto, ListingStatus, Prisma } from '@prisma/client';
import { ConfigService } from '@nestjs/config';
import { PrismaService } from '../prisma/prisma.service.js';
import { boundingBox, distanceKm, roundedDistance } from './geo.js';
import type { CreateListingBody, SearchQuery, UpdateListingBody } from './listings.schemas.js';

type ListingWithPhotos = Listing & { photos: ListingPhoto[] };

interface Viewer {
  id?: string;
  lat?: number | null;
  lng?: number | null;
}

/** Sahibinin elle yapabileceği durum geçişleri. Sipariş akışı kendi geçişlerini OrdersService'te yapar. */
const MANUAL_TRANSITIONS: Record<ListingStatus, ListingStatus[]> = {
  DRAFT: ['ACTIVE', 'REMOVED'],
  ACTIVE: ['RESERVED', 'SOLD', 'GIVEN', 'REMOVED'],
  RESERVED: ['ACTIVE', 'SOLD', 'GIVEN', 'REMOVED'],
  SOLD: [],
  GIVEN: [],
  REMOVED: [],
};

const FEATURED_COUNT = 4;

/** Bizim yüklediğimiz fotoğrafların küçük resmi aynı adın `_t` ekli hâlidir. */
function photoRecords(urls: string[]) {
  return urls.map((url, i) => ({
    url,
    thumbUrl: /\/uploads\/.+\.webp$/.test(url) ? url.replace(/\.webp$/, '_t.webp') : null,
    sortOrder: i,
  }));
}

export const notFound = () => new NotFoundException({ code: 'LISTING_NOT_FOUND', message: 'İlan bulunamadı.' });

@Injectable()
export class ListingsService {
  constructor(private readonly prisma: PrismaService, private readonly config: ConfigService) {}

  /** Üretimde ilan fotoğrafları sadece kendi yükleme adresimizden gelebilir (dış izleme pikselleri vb. engellenir). */
  private assertPhotoOrigin(urls?: string[]) {
    const base = this.config.get<string>('PUBLIC_BASE_URL');
    if (!urls || this.config.get('NODE_ENV') !== 'production' || !base) return;
    if (urls.some((u) => !u.startsWith(`${base}/uploads/`))) {
      throw new BadRequestException({ code: 'PHOTO_ORIGIN', message: 'Fotoğraflar uygulama üzerinden yüklenmeli.' });
    }
  }

  /** İsteği yapanın konumu: sorgudaki nokta, yoksa profildeki konum. */
  async viewer(userId?: string, lat?: number, lng?: number): Promise<Viewer> {
    if (lat !== undefined && lng !== undefined) return { id: userId, lat, lng };
    if (!userId) return {};
    const u = await this.prisma.user.findUnique({ where: { id: userId }, select: { lat: true, lng: true } });
    return { id: userId, lat: u?.lat, lng: u?.lng };
  }

  async create(userId: string, body: CreateListingBody) {
    const user = await this.prisma.user.findUniqueOrThrow({ where: { id: userId } });
    if (!user.phoneVerified) {
      throw new ForbiddenException({ code: 'PHONE_NOT_VERIFIED', message: 'İlan vermek için telefonunuzu doğrulayın.' });
    }
    await this.assertCategory(body.categoryId);
    this.assertPhotoOrigin(body.photos);
    const { photos, ...data } = body;
    const listing = await this.prisma.listing.create({
      data: {
        ...data,
        price: body.type === 'SALE' ? body.price : null,
        sellerId: userId,
        photos: { create: photoRecords(photos) },
      },
    });
    return this.detail(listing.id, { id: userId });
  }

  async update(userId: string, id: string, body: UpdateListingBody) {
    const listing = await this.ownListing(userId, id);
    if (!['ACTIVE', 'DRAFT'].includes(listing.status)) {
      throw new BadRequestException({ code: 'LISTING_LOCKED', message: 'Rezerve veya kapanmış ilan düzenlenemez.' });
    }
    if (body.categoryId) await this.assertCategory(body.categoryId);
    this.assertPhotoOrigin(body.photos);
    if (body.price !== undefined && listing.type === 'GIFT') {
      throw new BadRequestException({ code: 'GIFT_HAS_NO_PRICE', message: 'Hediye ilanına fiyat girilemez.' });
    }
    const min = body.ageMinMonths ?? listing.ageMinMonths;
    const max = body.ageMaxMonths ?? listing.ageMaxMonths;
    if (min > max) throw new BadRequestException({ code: 'INVALID_AGE', message: 'Yaş aralığı geçersiz.' });

    const { photos, ...data } = body;
    await this.prisma.$transaction(async (tx) => {
      await tx.listing.update({ where: { id }, data });
      if (photos) {
        await tx.listingPhoto.deleteMany({ where: { listingId: id } });
        await tx.listingPhoto.createMany({ data: photoRecords(photos).map((p) => ({ ...p, listingId: id })) });
      }
    });
    return this.detail(id, { id: userId });
  }

  async setStatus(userId: string, id: string, status: ListingStatus) {
    const listing = await this.ownListing(userId, id);
    if (!MANUAL_TRANSITIONS[listing.status].includes(status)) {
      throw new BadRequestException({ code: 'INVALID_TRANSITION', message: 'Bu durum değişikliği yapılamaz.' });
    }
    if (status === 'GIVEN' && listing.type !== 'GIFT') throw new BadRequestException({ code: 'INVALID_TRANSITION', message: 'Sadece hediye ilanları teslim edildi olabilir.' });
    if (status === 'SOLD' && listing.type !== 'SALE') throw new BadRequestException({ code: 'INVALID_TRANSITION', message: 'Hediye ilanı satıldı olamaz.' });
    const open = await this.prisma.order.count({ where: { listingId: id, status: { in: ['PENDING_PAYMENT', 'PAID', 'SHIPPED'] } } });
    if (open > 0) throw new BadRequestException({ code: 'ORDER_IN_PROGRESS', message: 'Bu ilanın devam eden bir siparişi var.' });
    // Durum değiştiği anda başka bir istek değiştirmişse hiçbir şey yazılmaz.
    const res = await this.prisma.listing.updateMany({ where: { id, status: listing.status }, data: { status } });
    if (res.count === 0) throw new BadRequestException({ code: 'CONFLICT', message: 'İlan az önce değişti, tekrar deneyin.' });
    return this.detail(id, { id: userId });
  }

  async search(q: SearchQuery, viewer: Viewer) {
    const where: Prisma.ListingWhereInput = { status: 'ACTIVE', seller: { status: 'ACTIVE' } };
    if (q.q) {
      where.OR = [
        { title: { contains: q.q, mode: 'insensitive' } },
        { description: { contains: q.q, mode: 'insensitive' } },
        { brand: { contains: q.q, mode: 'insensitive' } },
      ];
    }
    if (q.category) where.categoryId = { in: await this.categoryIds(q.category) };
    if (q.type) where.type = q.type;
    if (q.ageMonths !== undefined) {
      where.ageMinMonths = { lte: q.ageMonths };
      where.ageMaxMonths = { gte: q.ageMonths };
    }
    if (q.size) where.size = { equals: q.size, mode: 'insensitive' };
    if (q.condition?.length) where.condition = { in: q.condition };
    if (q.gender) where.gender = { in: [q.gender, 'UNISEX'] };
    if (q.priceMin !== undefined || q.priceMax !== undefined) where.price = { gte: q.priceMin, lte: q.priceMax };
    if (q.city) where.city = { equals: q.city, mode: 'insensitive' };
    if (q.sellerId) where.sellerId = q.sellerId;
    const lat = q.lat ?? viewer.lat ?? undefined;
    const lng = q.lng ?? viewer.lng ?? undefined;
    if (q.radiusKm && lat !== undefined && lng !== undefined) {
      const b = boundingBox(lat, lng, q.radiusKm);
      where.lat = { gte: b.minLat, lte: b.maxLat };
      where.lng = { gte: b.minLng, lte: b.maxLng };
    }
    if (viewer.id) {
      where.seller = { status: 'ACTIVE', blocksReceived: { none: { blockerId: viewer.id } } };
    }

    const orderBy: Prisma.ListingOrderByWithRelationInput[] =
      q.sort === 'price_asc' ? [{ price: 'asc' }, { id: 'asc' }]
      : q.sort === 'price_desc' ? [{ price: 'desc' }, { id: 'asc' }]
      : [{ createdAt: 'desc' }, { id: 'desc' }];

    const rows = await this.prisma.listing.findMany({
      where, orderBy, take: q.limit + 1,
      ...(q.cursor ? { cursor: { id: q.cursor }, skip: 1 } : {}),
      include: { photos: { orderBy: { sortOrder: 'asc' }, take: 1 } },
    });

    // Öne çıkarılmış ilanlar ilk sayfanın başında ayrı bir blokta gösterilir (ücretli öne çıkarma).
    let featured: ListingWithPhotos[] = [];
    if (!q.cursor && q.sort === 'newest') {
      featured = await this.prisma.listing.findMany({
        where: { AND: [where, { boostedUntil: { gt: new Date() } }] },
        orderBy: { boostedUntil: 'desc' },
        take: FEATURED_COUNT,
        include: { photos: { orderBy: { sortOrder: 'asc' }, take: 1 } },
      });
    }

    const hasMore = rows.length > q.limit;
    const items = hasMore ? rows.slice(0, q.limit) : rows;
    const favIds = await this.favoriteIds(viewer.id, [...items, ...featured].map((l) => l.id));
    const point = lat !== undefined && lng !== undefined ? { lat, lng } : undefined;
    return {
      featured: featured.map((l) => this.card(l, favIds, point)),
      items: items.map((l) => this.card(l, favIds, point)),
      nextCursor: hasMore ? items[items.length - 1].id : null,
    };
  }

  async detail(id: string, viewer: Viewer, countView = false) {
    const l = await this.prisma.listing.findUnique({
      where: { id },
      include: {
        photos: { orderBy: { sortOrder: 'asc' } },
        category: true,
        seller: { select: { id: true, name: true, avatarUrl: true, phoneVerified: true, createdAt: true, status: true } },
        _count: { select: { giftRequests: { where: { status: 'PENDING' } }, favorites: true } },
      },
    });
    const isOwner = l?.sellerId === viewer.id;
    if (!l || (!isOwner && (l.status === 'REMOVED' || l.status === 'DRAFT' || l.seller.status !== 'ACTIVE'))) throw notFound();

    if (countView && !isOwner) {
      await this.prisma.listing.update({ where: { id }, data: { viewCount: { increment: 1 } } });
    }
    const [rating, favIds, myRequest] = await Promise.all([
      this.prisma.review.aggregate({ where: { targetId: l.sellerId }, _avg: { rating: true }, _count: true }),
      this.favoriteIds(viewer.id, [id]),
      viewer.id && l.type === 'GIFT'
        ? this.prisma.giftRequest.findUnique({ where: { listingId_requesterId: { listingId: id, requesterId: viewer.id } } })
        : null,
    ]);
    const point = viewer.lat != null && viewer.lng != null ? { lat: viewer.lat, lng: viewer.lng } : undefined;
    return {
      ...this.card(l, favIds, point),
      description: l.description,
      negotiable: l.negotiable,
      gender: l.gender,
      brand: l.brand,
      delivery: l.delivery,
      viewCount: l.viewCount + (countView && !isOwner ? 1 : 0),
      favoriteCount: l._count.favorites,
      giftRequestCount: l.type === 'GIFT' ? l._count.giftRequests : undefined,
      myGiftRequestStatus: myRequest?.status ?? null,
      isOwner,
      boostedUntil: isOwner ? l.boostedUntil : undefined,
      photos: l.photos.map((p) => ({ id: p.id, url: p.url, thumbUrl: p.thumbUrl })),
      category: { id: l.category.id, slug: l.category.slug, name: l.category.name },
      seller: {
        id: l.seller.id, name: l.seller.name, avatarUrl: l.seller.avatarUrl, phoneVerified: l.seller.phoneVerified,
        memberSince: l.seller.createdAt, rating: rating._avg.rating ? Math.round(rating._avg.rating * 10) / 10 : null,
        reviewCount: rating._count,
      },
    };
  }

  async mine(userId: string, status?: ListingStatus) {
    const rows = await this.prisma.listing.findMany({
      where: { sellerId: userId, ...(status ? { status } : { status: { not: 'REMOVED' } }) },
      orderBy: { createdAt: 'desc' },
      include: {
        photos: { orderBy: { sortOrder: 'asc' }, take: 1 },
        _count: { select: { giftRequests: { where: { status: 'PENDING' } }, conversations: true } },
      },
    });
    return rows.map((l) => ({
      ...this.card(l, new Set()),
      pendingGiftRequests: l._count.giftRequests,
      conversationCount: l._count.conversations,
      boostedUntil: l.boostedUntil,
    }));
  }

  async setFavorite(userId: string, listingId: string, on: boolean) {
    if (on) {
      await this.detail(listingId, { id: userId });
      await this.prisma.favorite.upsert({
        where: { userId_listingId: { userId, listingId } },
        create: { userId, listingId }, update: {},
      });
    } else {
      await this.prisma.favorite.deleteMany({ where: { userId, listingId } });
    }
  }

  async favorites(userId: string) {
    const favs = await this.prisma.favorite.findMany({
      where: { userId, listing: { status: { notIn: ['REMOVED', 'DRAFT'] } } },
      orderBy: { createdAt: 'desc' },
      include: { listing: { include: { photos: { orderBy: { sortOrder: 'asc' }, take: 1 } } } },
    });
    const all = new Set(favs.map((f) => f.listingId));
    return favs.map((f) => this.card(f.listing, all));
  }

  async ownListing(userId: string, id: string) {
    const listing = await this.prisma.listing.findUnique({ where: { id } });
    if (!listing || listing.status === 'REMOVED') throw notFound();
    if (listing.sellerId !== userId) throw new ForbiddenException({ code: 'NOT_OWNER', message: 'Bu ilan size ait değil.' });
    return listing;
  }

  private card(l: ListingWithPhotos, favIds: Set<string>, point?: { lat: number; lng: number }) {
    const now = new Date();
    return {
      id: l.id,
      title: l.title,
      type: l.type,
      price: l.price,
      condition: l.condition,
      ageMinMonths: l.ageMinMonths,
      ageMaxMonths: l.ageMaxMonths,
      size: l.size,
      city: l.city,
      district: l.district,
      distanceKm: point && l.lat != null && l.lng != null ? roundedDistance(distanceKm(point.lat, point.lng, l.lat, l.lng)) : null,
      photoUrl: l.photos[0]?.thumbUrl ?? l.photos[0]?.url ?? null,
      status: l.status,
      isBoosted: !!l.boostedUntil && l.boostedUntil > now,
      isFavorite: favIds.has(l.id),
      createdAt: l.createdAt,
    };
  }

  private async favoriteIds(userId: string | undefined, ids: string[]) {
    if (!userId || ids.length === 0) return new Set<string>();
    const rows = await this.prisma.favorite.findMany({ where: { userId, listingId: { in: ids } }, select: { listingId: true } });
    return new Set(rows.map((r) => r.listingId));
  }

  private async assertCategory(id: string) {
    const c = await this.prisma.category.findUnique({ where: { id } });
    if (!c) throw new BadRequestException({ code: 'CATEGORY_NOT_FOUND', message: 'Kategori bulunamadı.' });
  }

  private async categoryIds(idOrSlug: string) {
    const c = await this.prisma.category.findFirst({ where: { OR: [{ id: idOrSlug }, { slug: idOrSlug }] }, include: { children: true } });
    return c ? [c.id, ...c.children.map((ch) => ch.id)] : ['__none__'];
  }
}
