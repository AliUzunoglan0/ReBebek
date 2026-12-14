// Kategoriler ve öne çıkarma paketleri. Tekrar çalıştırılabilir (upsert).
// SEED_DEMO=1 ile geliştirme için örnek kullanıcılar ve ilanlar da eklenir.
import { PrismaClient } from '@prisma/client';
import argon2 from 'argon2';

const prisma = new PrismaClient();

const categories = [
  ['giyim', 'Giyim', 'Clothing', 'onesie', [
    ['giyim-body', 'Body ve zıbın', 'Bodysuits'], ['giyim-tulum', 'Tulum', 'Rompers'], ['giyim-ust', 'Üst giyim', 'Tops'],
    ['giyim-alt', 'Alt giyim', 'Bottoms'], ['giyim-dis', 'Mont ve dış giyim', 'Outerwear'], ['giyim-ayakkabi', 'Ayakkabı', 'Shoes'],
  ]],
  ['oyuncak', 'Oyuncak', 'Toys', 'teddy', [
    ['oyuncak-ahsap', 'Ahşap oyuncak', 'Wooden toys'], ['oyuncak-pelus', 'Peluş', 'Plush'],
    ['oyuncak-egitici', 'Eğitici', 'Educational'], ['oyuncak-dis', 'Dış mekan', 'Outdoor'],
  ]],
  ['kitap', 'Kitap', 'Books', 'book', [
    ['kitap-bez', 'Bez ve banyo kitapları', 'Cloth books'], ['kitap-resimli', 'Resimli kitap', 'Picture books'],
    ['kitap-boyama', 'Boyama ve etkinlik', 'Activity books'],
  ]],
  ['puset', 'Araba ve puset', 'Strollers', 'stroller', [
    ['puset-bebek-arabasi', 'Bebek arabası', 'Prams'], ['puset-baston', 'Baston puset', 'Buggies'],
    ['puset-oto-koltugu', 'Oto koltuğu', 'Car seats'], ['puset-kanguru', 'Kanguru ve sling', 'Carriers'],
  ]],
  ['mobilya', 'Mobilya', 'Furniture', 'crib', [
    ['mobilya-besik', 'Beşik ve karyola', 'Cribs'], ['mobilya-mama-sandalyesi', 'Mama sandalyesi', 'High chairs'],
    ['mobilya-oyun-parki', 'Oyun parkı', 'Playpens'],
  ]],
  ['beslenme', 'Beslenme ve bakım', 'Feeding & care', 'bottle', [
    ['beslenme-sterilizator', 'Sterilizatör ve ısıtıcı', 'Sterilisers'], ['beslenme-banyo', 'Banyo', 'Bath'],
  ]],
];

const boostPackages = [
  { code: 'boost_1d', name: '1 gün öne çıkar', days: 1, price: 2990, sortOrder: 1 },
  { code: 'boost_3d', name: '3 gün öne çıkar', days: 3, price: 6990, sortOrder: 2 },
  { code: 'boost_7d', name: '7 gün öne çıkar', days: 7, price: 12990, sortOrder: 3 },
];

async function main() {
  let order = 0;
  for (const [slug, name, nameEn, icon, children] of categories) {
    const parent = await prisma.category.upsert({
      where: { slug }, update: { name, nameEn, icon, sortOrder: order }, create: { slug, name, nameEn, icon, sortOrder: order },
    });
    order++;
    let childOrder = 0;
    for (const [cSlug, cName, cNameEn] of children) {
      await prisma.category.upsert({
        where: { slug: cSlug },
        update: { name: cName, nameEn: cNameEn, parentId: parent.id, sortOrder: childOrder },
        create: { slug: cSlug, name: cName, nameEn: cNameEn, parentId: parent.id, sortOrder: childOrder },
      });
      childOrder++;
    }
  }
  for (const p of boostPackages) {
    await prisma.boostPackage.upsert({ where: { code: p.code }, update: p, create: p });
  }
  if (process.env.SEED_DEMO === '1') await demo();
  console.log('Seed tamam.');
}

async function demo() {
  const passwordHash = await argon2.hash('rebebek123');
  const mk = (email, name, district, lat, lng, extra = {}) => prisma.user.upsert({
    where: { email }, update: {},
    create: { email, name, passwordHash, city: 'İstanbul', district, lat, lng, phoneVerified: true, ...extra },
  });
  const elif = await mk('elif@demo.rebebek', 'Elif Kaya', 'Kadıköy', 40.9870, 29.0280, { phone: '+905550000001' });
  await mk('zeynep@demo.rebebek', 'Zeynep Aydın', 'Kadıköy', 40.9905, 29.0360, { phone: '+905550000002' });
  await mk('admin@demo.rebebek', 'Yönetici', 'Beşiktaş', 41.0430, 29.0070, { role: 'ADMIN' });
  if (await prisma.listing.count({ where: { sellerId: elif.id } })) return;
  const cat = async (slug) => (await prisma.category.findUniqueOrThrow({ where: { slug } })).id;
  const base = { sellerId: elif.id, city: 'İstanbul', district: 'Kadıköy', lat: 40.9870, lng: 29.0280 };
  const photo = (seed) => ({ create: [{ url: `https://picsum.photos/seed/${seed}/800/800`, sortOrder: 0 }] });
  await prisma.listing.create({ data: { ...base, categoryId: await cat('giyim-body'), type: 'GIFT', title: "5'li pamuklu body seti", description: 'Kızım büyüdüğü için veriyorum. Hepsi yıkanmış, lekesiz.', condition: 'VERY_GOOD', ageMinMonths: 0, ageMaxMonths: 3, size: '56-62', photos: photo('body') } });
  await prisma.listing.create({ data: { ...base, categoryId: await cat('oyuncak-ahsap'), type: 'SALE', price: 25000, title: 'Ahşap denge oyuncağı', description: 'Eksiksiz, boyası sağlam. Elden veya kargo.', condition: 'VERY_GOOD', ageMinMonths: 24, ageMaxMonths: 48, delivery: 'BOTH', photos: photo('wood') } });
  await prisma.listing.create({ data: { ...base, categoryId: await cat('puset-baston'), type: 'SALE', price: 180000, negotiable: true, title: 'Katlanır baston puset', description: 'Tek elle katlanıyor, yağmurluğu var.', condition: 'GOOD', ageMinMonths: 6, ageMaxMonths: 36, photos: photo('stroller') } });
  await prisma.listing.create({ data: { ...base, categoryId: await cat('kitap-bez'), type: 'GIFT', title: 'Kumaş masal kitapları', description: '3 adet hışırtılı bez kitap.', condition: 'GOOD', ageMinMonths: 6, ageMaxMonths: 18, photos: photo('books') } });
}

main().finally(() => prisma.$disconnect());
