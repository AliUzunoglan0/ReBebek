import { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { PrismaClient } from '@prisma/client';
import request from 'supertest';
import { AppModule } from '../src/app.module.js';
import { configureApp } from '../src/setup.js';

const prisma = new PrismaClient();
let app: INestApplication;
let http: ReturnType<INestApplication['getHttpServer']>;

async function signUp(email: string) {
  const res = await request(http).post('/v1/auth/register').send({ email, password: 'sifre12345', name: 'Test Kişi' }).expect(201);
  const token = res.body.accessToken as string;
  const code = await request(http).post('/v1/auth/phone/send-code').set('authorization', `Bearer ${token}`)
    .send({ phone: `+90555${Math.floor(1_000_000 + Math.random() * 8_999_999)}` }).expect(200);
  const phone = (await prisma.phoneCode.findFirstOrThrow({ orderBy: { createdAt: 'desc' } })).phone;
  await request(http).post('/v1/auth/phone/verify').set('authorization', `Bearer ${token}`)
    .send({ phone, code: code.body.devCode }).expect(200);
  return token;
}

async function createListing(token: string, extra: Record<string, unknown>) {
  const category = await prisma.category.findFirstOrThrow({ where: { slug: 'oyuncak-ahsap' } });
  const res = await request(http).post('/v1/listings').set('authorization', `Bearer ${token}`).send({
    categoryId: category.id, title: 'Test oyuncağı', description: 'Gayet temiz bir oyuncak.',
    condition: 'GOOD', ageMinMonths: 12, ageMaxMonths: 36, city: 'İstanbul', district: 'Kadıköy',
    photos: ['https://example.com/a.jpg'], delivery: 'BOTH', ...extra,
  }).expect(201);
  return res.body.id as string;
}

beforeAll(async () => {
  const mod = await Test.createTestingModule({ imports: [AppModule] }).compile();
  app = mod.createNestApplication();
  configureApp(app);
  await app.init();
  http = app.getHttpServer();
});

afterAll(async () => {
  await app.close();
  await prisma.$disconnect();
});

describe('satış ve ödeme', () => {
  it('komisyonu satıcıdan keser, ilanı satıldı yapar', async () => {
    const seller = await signUp('satici@test.rb');
    const buyer = await signUp('alici@test.rb');
    const listingId = await createListing(seller, { type: 'SALE', price: 30_000 });

    const order = await request(http).post('/v1/orders').set('authorization', `Bearer ${buyer}`)
      .send({ listingId, deliveryMethod: 'HAND' }).expect(201);
    expect(order.body).toMatchObject({ status: 'PENDING_PAYMENT', totalAmount: 30_000 });
    expect(order.body.commissionAmount).toBeUndefined();

    await request(http).post(`/v1/orders/${order.body.id}/pay`).set('authorization', `Bearer ${buyer}`)
      .send({ paymentToken: 'tok_declined' }).expect(402);
    await request(http).post(`/v1/orders/${order.body.id}/pay`).set('authorization', `Bearer ${buyer}`)
      .send({ paymentToken: 'tok_success' }).expect(200);

    const sellerView = await request(http).get(`/v1/orders/${order.body.id}`).set('authorization', `Bearer ${seller}`).expect(200);
    expect(sellerView.body).toMatchObject({ status: 'PAID', commissionAmount: 2_400, sellerPayout: 27_600 });

    await request(http).post(`/v1/orders/${order.body.id}/ship`).set('authorization', `Bearer ${seller}`).send({}).expect(200);
    await request(http).post(`/v1/orders/${order.body.id}/complete`).set('authorization', `Bearer ${buyer}`).expect(200);
    const listing = await prisma.listing.findUniqueOrThrow({ where: { id: listingId } });
    expect(listing.status).toBe('SOLD');
  });

  it('aynı ilanı iki alıcı aynı anda alamaz', async () => {
    const seller = await signUp('satici2@test.rb');
    const a = await signUp('a@test.rb');
    const b = await signUp('b@test.rb');
    const listingId = await createListing(seller, { type: 'SALE', price: 5_000 });
    const results = await Promise.all([a, b].map((t) =>
      request(http).post('/v1/orders').set('authorization', `Bearer ${t}`).send({ listingId, deliveryMethod: 'HAND' })));
    expect(results.map((r) => r.status).sort((x, y) => x - y)).toEqual([201, 409]);
  });

  it('elden teslimde alıcı ödemeden sonra kargo adımı olmadan teslim aldığını onaylar', async () => {
    const seller = await signUp('satici4@test.rb');
    const buyer = await signUp('alici4@test.rb');
    const listingId = await createListing(seller, { type: 'SALE', price: 9_000 });
    const order = await request(http).post('/v1/orders').set('authorization', `Bearer ${buyer}`)
      .send({ listingId, deliveryMethod: 'HAND' }).expect(201);
    await request(http).post(`/v1/orders/${order.body.id}/complete`).set('authorization', `Bearer ${buyer}`).expect(400);
    await request(http).post(`/v1/orders/${order.body.id}/pay`).set('authorization', `Bearer ${buyer}`)
      .send({ paymentToken: 'tok_success' }).expect(200);
    await request(http).post(`/v1/orders/${order.body.id}/complete`).set('authorization', `Bearer ${buyer}`).expect(200);
    expect((await prisma.listing.findUniqueOrThrow({ where: { id: listingId } })).status).toBe('SOLD');
  });

  it('ödenmiş siparişin iptali iade yapar ve ilanı yayına döndürür', async () => {
    const seller = await signUp('satici3@test.rb');
    const buyer = await signUp('alici3@test.rb');
    const listingId = await createListing(seller, { type: 'SALE', price: 7_000 });
    const order = await request(http).post('/v1/orders').set('authorization', `Bearer ${buyer}`)
      .send({ listingId, deliveryMethod: 'HAND' }).expect(201);
    await request(http).post(`/v1/orders/${order.body.id}/pay`).set('authorization', `Bearer ${buyer}`)
      .send({ paymentToken: 'tok_success' }).expect(200);
    await request(http).post(`/v1/orders/${order.body.id}/cancel`).set('authorization', `Bearer ${seller}`).expect(200);
    const payment = await prisma.payment.findFirstOrThrow({ where: { orderId: order.body.id, status: { not: 'FAILED' } } });
    expect(payment.status).toBe('REFUNDED');
    expect((await prisma.listing.findUniqueOrThrow({ where: { id: listingId } })).status).toBe('ACTIVE');
  });
});

describe('hediye', () => {
  it('kabul edilen talep ilanı rezerve eder, diğerlerini reddeder', async () => {
    const giver = await signUp('verici@test.rb');
    const r1 = await signUp('talep1@test.rb');
    const r2 = await signUp('talep2@test.rb');
    const listingId = await createListing(giver, { type: 'GIFT' });

    const req1 = await request(http).post(`/v1/listings/${listingId}/gift-requests`).set('authorization', `Bearer ${r1}`)
      .send({ note: 'Bebeğim için' }).expect(201);
    await request(http).post(`/v1/listings/${listingId}/gift-requests`).set('authorization', `Bearer ${r2}`)
      .send({ note: 'Bizim için de' }).expect(201);
    await request(http).post(`/v1/listings/${listingId}/gift-requests`).set('authorization', `Bearer ${r2}`)
      .send({ note: 'Tekrar' }).expect(409);

    const accepted = await request(http).post(`/v1/gift-requests/${req1.body.id}/accept`).set('authorization', `Bearer ${giver}`).expect(200);
    expect(accepted.body.conversationId).toBeTruthy();

    const list = await request(http).get(`/v1/listings/${listingId}/gift-requests`).set('authorization', `Bearer ${giver}`).expect(200);
    expect(list.body.map((r: { status: string }) => r.status).sort((x: string, y: string) => x.localeCompare(y))).toEqual(['ACCEPTED', 'DECLINED']);
    expect((await prisma.listing.findUniqueOrThrow({ where: { id: listingId } })).status).toBe('RESERVED');
  });

  it('hediye ilanına fiyat verilemez, satış ilanı fiyatsız açılamaz', async () => {
    const t = await signUp('kural@test.rb');
    const category = await prisma.category.findFirstOrThrow({ where: { slug: 'kitap-bez' } });
    const base = { categoryId: category.id, title: 'Kitap', description: 'Güzel bir kitap seti.', condition: 'GOOD', ageMinMonths: 0, ageMaxMonths: 12, city: 'İzmir', district: 'Bornova', photos: ['https://example.com/b.jpg'] };
    const gift = await request(http).post('/v1/listings').set('authorization', `Bearer ${t}`).send({ ...base, type: 'GIFT', price: 1000 }).expect(400);
    expect(gift.body.code).toBe('VALIDATION_FAILED');
    await request(http).post('/v1/listings').set('authorization', `Bearer ${t}`).send({ ...base, type: 'SALE' }).expect(400);
  });
});
