# ReBebek

İkinci el bebek ve çocuk eşyalarını (kıyafet, oyuncak, kitap, puset…) **satmak** ya da **ücretsiz hediye etmek** için pazar yeri.

| Klasör | İçerik |
|---|---|
| `backend/` | NestJS + Prisma + PostgreSQL API (Railway'e kurulur) |
| `apps/mobile/` | Flutter uygulaması: iOS, Android ve web |
| `brand/` | Logo (SVG + PNG) |

## Gelir modeli (şimdilik)

- **Satış komisyonu:** ürün fiyatının %8'i satıcıdan kesilir (`COMMISSION_RATE_BP=800`). Kargo ücretinden komisyon alınmaz.
- **Kargo:** alıcı sabit 49,90 ₺ öder (`backend/src/orders/pricing.ts` içindeki `SHIPPING_FEE`).
- **Öne çıkarma:** 1 gün 29,90 ₺, 3 gün 69,90 ₺, 7 gün 129,90 ₺ (`backend/prisma/seed.mjs`).
- Hediye ilanlarından ücret alınmaz.

Tüm tutarlar veritabanında **kuruş** (tam sayı) olarak tutulur.

## Ödeme: test modu

Gerçek ödeme kuruluşu henüz bağlı değil. Arayüz gerçek bir ödeme akışı gibi çalışır, ama kart bilgileri sunucuya hiç gönderilmez. Uygulama karttan bir test belirteci üretir ve sunucudaki `MockPaymentProvider` bu belirteci değerlendirir.

| Kart | Sonuç |
|---|---|
| 4242 4242 4242 4242 | Başarılı |
| 4000 0000 0000 9995 | Yetersiz bakiye |
| Diğer geçerli kartlar | Reddedildi |

Gerçek entegrasyon için `backend/src/payments/payment.provider.ts` içindeki `PaymentProvider` arayüzünü uygulayan bir sağlayıcı yazılır (iyzico veya PayTR) ve Flutter'daki `CardFormController.toTestToken` yerine sağlayıcının tokenlaştırma SDK'sı kullanılır.

## Yerelde çalıştırma

Gerekenler: Node 22+, PostgreSQL 16 ve Flutter 3.50+.

```bash
# API
cd backend
cp .env.example .env              # DATABASE_URL ve JWT_SECRET'i doldurun
npm install
npm run db:migrate                # prisma migrate deploy
SEED_DEMO=1 npm run db:seed       # kategoriler, öne çıkarma paketleri, demo ilanlar
npm run start:dev                 # http://localhost:3000

# Uygulama
cd ../apps/mobile
flutter pub get
flutter run -d chrome --web-port 8080 --dart-define=API_URL=http://localhost:3000   # CORS_ORIGINS ile aynı port
```

Demo hesapları: `elif@demo.rebebek`, `zeynep@demo.rebebek`, `admin@demo.rebebek`. Hepsinin şifresi `rebebek123`.

Geliştirme ortamında SMS gönderilmez. Telefon doğrulama kodu sunucu günlüğüne yazılır ve uygulamada da gösterilir.

### Testler

```bash
cd backend
npm test                          # birim testleri
TEST_DATABASE_URL=postgresql://…/rebebek_test npm run test:e2e   # adı _test ile biten veritabanı şart
npm run lint

cd ../apps/mobile
flutter analyze && flutter test
```

## Railway'e kurulum

1. Yeni bir proje açın ve bu depoyu bağlayın. Servisin **Root Directory** ayarını `backend` yapın.
2. Projeye bir **PostgreSQL** ekleyin. Servise `DATABASE_URL=${{Postgres.DATABASE_URL}}` değişkenini verin.
3. Servise bir **Volume** ekleyin (örneğin `/data`) ve `UPLOAD_DIR=/data/uploads` ayarlayın. Yüklenen fotoğraflar burada saklanır.
4. Ortam değişkenleri:
   - `JWT_SECRET`: en az 32 karakterlik rastgele bir değer.
   - `PUBLIC_BASE_URL`: servisin genel adresi, örneğin `https://api.rebebek.app`.
   - `CORS_ORIGINS`: web uygulamasının adresleri, virgülle ayrılmış.
   - İsteğe bağlı: `COMMISSION_RATE_BP` (varsayılan 800, yani %8).
5. `backend/railway.json` kurulumu otomatik yapar. Her yayından önce `prisma migrate deploy` ve seed çalışır, sağlık kontrolü `/health` adresindedir.

Web uygulaması statik dosyalardan oluşur:

```bash
flutter build web --no-web-resources-cdn --dart-define=API_URL=https://api.rebebek.app
```

Çıkan `build/web` klasörü herhangi bir statik barındırmaya konabilir.

## Henüz yapılmayanlar

- Gerçek ödeme (iyzico veya PayTR), alt üye işyeri ve satıcıya ödeme aktarımı
- Gerçek SMS sağlayıcısı (Netgsm veya İleti Merkezi)
- Fotoğrafları nesne depolamaya taşımak (Cloudflare R2); şu an disk veya volume kullanılıyor
- Google ve Apple ile giriş, anlık bildirimler (FCM/APNs)
- İngilizce dil desteği: `apps/mobile/lib/l10n/app_en.arb` eklemek yeterli. Sunucudaki kategorilerin `nameEn` alanı hazır.
