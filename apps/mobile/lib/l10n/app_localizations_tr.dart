// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'ReBebek';

  @override
  String get navExplore => 'Keşfet';

  @override
  String get navSearch => 'Ara';

  @override
  String get navSell => 'İlan ver';

  @override
  String get navMessages => 'Mesajlar';

  @override
  String get navProfile => 'Profil';

  @override
  String get filterAll => 'Tümü';

  @override
  String get filterSale => 'Satılık';

  @override
  String get filterGift => 'Hediye';

  @override
  String get searchHint => 'Body, puset, masal kitabı ara…';

  @override
  String get nearbyGifts => 'Yakınındaki hediyeler';

  @override
  String get featured => 'Öne çıkanlar';

  @override
  String get newListings => 'Yeni ilanlar';

  @override
  String get seeAll => 'Tümü';

  @override
  String get emptyListings => 'Şimdilik burada ilan yok.';

  @override
  String get loadMore => 'Daha fazla';

  @override
  String get retry => 'Tekrar dene';

  @override
  String get genericError => 'Bir şeyler ters gitti.';

  @override
  String get networkError =>
      'Sunucuya ulaşılamadı. İnternet bağlantını kontrol et.';

  @override
  String get giftBadge => 'Hediye';

  @override
  String get boostedBadge => 'Öne çıkan';

  @override
  String get reservedBadge => 'Rezerve';

  @override
  String get soldBadge => 'Satıldı';

  @override
  String get givenBadge => 'Teslim edildi';

  @override
  String price(String amount) {
    return '$amount ₺';
  }

  @override
  String distanceKm(String km) {
    return '~$km km';
  }

  @override
  String ageMonths(int min, int max) {
    return '$min-$max ay';
  }

  @override
  String ageYears(String min, String max) {
    return '$min-$max yaş';
  }

  @override
  String get conditionNewWithTags => 'Yeni etiketli';

  @override
  String get conditionVeryGood => 'Çok iyi';

  @override
  String get conditionGood => 'İyi';

  @override
  String get conditionUsed => 'Kullanılmış';

  @override
  String get genderGirl => 'Kız';

  @override
  String get genderBoy => 'Erkek';

  @override
  String get genderUnisex => 'Unisex';

  @override
  String get deliveryHand => 'Elden';

  @override
  String get deliveryShipping => 'Kargo';

  @override
  String get deliveryBoth => 'Elden veya kargo';

  @override
  String get factAge => 'Yaş';

  @override
  String get factSize => 'Beden';

  @override
  String get factGender => 'Cinsiyet';

  @override
  String get factCondition => 'Durum';

  @override
  String viewsCount(int count) {
    return '$count görüntülenme';
  }

  @override
  String memberSince(String year) {
    return '$year\'ten beri üye';
  }

  @override
  String ratingLine(String rating, int count) {
    return '$rating puan · $count değerlendirme';
  }

  @override
  String get noRatingYet => 'Henüz değerlendirme yok';

  @override
  String get verified => 'Doğrulanmış';

  @override
  String giftRequestCount(int count) {
    return '$count kişi talep etti.';
  }

  @override
  String get message => 'Mesaj';

  @override
  String get iWantIt => 'İstiyorum';

  @override
  String get buyNow => 'Satın al';

  @override
  String get requestSent => 'Talebin gönderildi';

  @override
  String get requestAccepted => 'Hediye sana ayrıldı';

  @override
  String get requestDeclined => 'Talebin bu sefer seçilmedi';

  @override
  String get giftRequestTitle => 'Neden istiyorsun?';

  @override
  String get giftRequestHint =>
      'Örn: Ekimde doğum yapacağım, hafta içi akşam alabilirim.';

  @override
  String get send => 'Gönder';

  @override
  String get cancel => 'Vazgeç';

  @override
  String get ownListing => 'Bu senin ilanın';

  @override
  String get manageRequests => 'Talepleri gör';

  @override
  String get boostListing => 'Öne çıkar';

  @override
  String get markGiven => 'Teslim edildi';

  @override
  String get markSold => 'Satıldı';

  @override
  String get removeListing => 'Yayından kaldır';

  @override
  String get report => 'Şikayet et';

  @override
  String get reportSent => 'Şikayetin alındı, teşekkürler.';

  @override
  String get giftRequestsTitle => 'Hediye talepleri';

  @override
  String get giftRequestsHelp =>
      'Birini seç; seçtiğin kişiyle sohbet açılır, diğerlerine nazik bir bildirim gider.';

  @override
  String get chooseThisPerson => 'Bu kişiyi seç';

  @override
  String get decline => 'Reddet';

  @override
  String get noRequestsYet => 'Henüz talep yok.';

  @override
  String get statusAccepted => 'Seçildi';

  @override
  String get statusDeclined => 'Seçilmedi';

  @override
  String get statusPending => 'Bekliyor';

  @override
  String get sellTitle => 'Yeni ilan';

  @override
  String get addPhoto => 'Fotoğraf';

  @override
  String photosCount(int count) {
    return '$count / 8';
  }

  @override
  String get coverPhoto => 'Kapak';

  @override
  String get listingType => 'İlan tipi';

  @override
  String get typeSaleHelp => 'Fiyat belirle';

  @override
  String get typeGiftHelp => 'Ücretsiz ver';

  @override
  String get titleLabel => 'Başlık';

  @override
  String get descriptionLabel => 'Açıklama';

  @override
  String get categoryLabel => 'Kategori';

  @override
  String get priceLabel => 'Fiyat (₺)';

  @override
  String get ageRangeLabel => 'Yaş aralığı';

  @override
  String get sizeLabel => 'Beden (isteğe bağlı)';

  @override
  String get conditionLabel => 'Durumu';

  @override
  String get deliveryLabel => 'Teslim';

  @override
  String get cityLabel => 'İl';

  @override
  String get districtLabel => 'İlçe';

  @override
  String get publish => 'Yayınla';

  @override
  String get published => 'İlanın yayında!';

  @override
  String get requiredField => 'Bu alan gerekli';

  @override
  String get photoRequired => 'En az bir fotoğraf ekle';

  @override
  String get uploading => 'Yükleniyor…';

  @override
  String get conversationsTitle => 'Mesajlar';

  @override
  String get noConversations =>
      'Henüz mesajın yok. Beğendiğin bir ilana yazarak başla.';

  @override
  String get typeMessage => 'Mesaj yaz…';

  @override
  String get safetyTip =>
      'Güvenliğin için kapora veya IBAN isteyen kişilere ödeme yapma. Buluşmaları kalabalık yerlerde yap.';

  @override
  String get today => 'Bugün';

  @override
  String get profileTitle => 'Profilim';

  @override
  String get tabActive => 'Aktif';

  @override
  String get tabReserved => 'Rezerve';

  @override
  String get tabClosed => 'Kapanan';

  @override
  String get favorites => 'Favorilerim';

  @override
  String get myOrders => 'Siparişlerim';

  @override
  String get mySales => 'Satışlarım';

  @override
  String get myGiftRequests => 'Hediye taleplerim';

  @override
  String get logout => 'Çıkış yap';

  @override
  String get deleteAccount => 'Hesabımı sil';

  @override
  String get deleteAccountConfirm =>
      'Hesabın ve ilanların kalıcı olarak silinecek. Emin misin?';

  @override
  String get privacy => 'Gizlilik ve KVKK';

  @override
  String get giftsGiven => 'hediye verdi';

  @override
  String get salesCount => 'satış';

  @override
  String get loginTitle => 'Tekrar hoş geldin';

  @override
  String get registerTitle => 'Aramıza katıl';

  @override
  String get loginSubtitle => 'Bebeğinin büyüdüğü eşyalara yeni bir yuva bul.';

  @override
  String get emailLabel => 'E-posta';

  @override
  String get passwordLabel => 'Şifre';

  @override
  String get nameLabel => 'Ad soyad';

  @override
  String get login => 'Giriş yap';

  @override
  String get register => 'Kayıt ol';

  @override
  String get noAccount => 'Hesabın yok mu? Kayıt ol';

  @override
  String get haveAccount => 'Zaten üye misin? Giriş yap';

  @override
  String get passwordTooShort => 'Şifre en az 8 karakter olmalı';

  @override
  String get invalidEmail => 'Geçerli bir e-posta gir';

  @override
  String get termsNote =>
      'Devam ederek Kullanım Koşulları\'nı ve Aydınlatma Metni\'ni kabul etmiş olursun.';

  @override
  String get loginRequired => 'Bu işlem için giriş yapmalısın.';

  @override
  String get phoneTitle => 'Telefonunu doğrula';

  @override
  String get phoneSubtitle =>
      'İlan vermek ve mesajlaşmak için telefon doğrulaması gerekiyor. Numaran kimseyle paylaşılmaz.';

  @override
  String get phoneLabel => 'Cep telefonu';

  @override
  String get sendCode => 'Kod gönder';

  @override
  String get codeLabel => '6 haneli kod';

  @override
  String get verify => 'Doğrula';

  @override
  String devCodeHint(String code) {
    return 'Geliştirme kodu: $code';
  }

  @override
  String get phoneVerified => 'Telefonun doğrulandı';

  @override
  String get checkoutTitle => 'Ödeme';

  @override
  String get handDeliveryFree => 'Ücretsiz';

  @override
  String get addressTitle => 'Teslimat adresi';

  @override
  String get addressLine => 'Adres';

  @override
  String get cardTitle => 'Kart bilgileri';

  @override
  String get testMode => 'Test modu';

  @override
  String get testModeNote =>
      'Şu an gerçek ödeme alınmıyor. Kart bilgileri ReBebek sunucusuna hiç gönderilmez. Başarılı ödeme için 4242 4242 4242 4242, yetersiz bakiye için 4000 0000 0000 9995 kullan.';

  @override
  String get cardNumber => 'Kart numarası';

  @override
  String get cardExpiry => 'Son kullanma';

  @override
  String get cardCvv => 'CVV';

  @override
  String get cardHolder => 'Kart üzerindeki isim';

  @override
  String get summaryItem => 'Ürün';

  @override
  String get summaryShipping => 'Kargo';

  @override
  String get summaryTotal => 'Toplam';

  @override
  String get escrowNote =>
      'Paran, ürünü teslim alıp onaylayana kadar güvencede bekler.';

  @override
  String payAmount(String amount) {
    return '$amount ₺ öde';
  }

  @override
  String get paymentSuccess => 'Ödeme alındı! Satıcı ürünü hazırlıyor.';

  @override
  String get orderTitle => 'Sipariş';

  @override
  String get orderPendingPayment => 'Ödeme bekleniyor';

  @override
  String get orderPaid => 'Ödendi, gönderilmeyi bekliyor';

  @override
  String get orderShipped => 'Yolda';

  @override
  String get orderCompleted => 'Tamamlandı';

  @override
  String get orderCancelled => 'İptal edildi';

  @override
  String get markShipped => 'Gönderdim';

  @override
  String get trackingCode => 'Kargo takip numarası';

  @override
  String get confirmReceived => 'Teslim aldım';

  @override
  String get cancelOrder => 'Siparişi iptal et';

  @override
  String sellerPayout(String amount, String fee) {
    return 'Sana aktarılacak: $amount ₺ (komisyon $fee ₺)';
  }

  @override
  String get noOrders => 'Henüz sipariş yok.';

  @override
  String get rateTitle => 'Nasıl geçti?';

  @override
  String get rateSubmit => 'Değerlendir';

  @override
  String get thanksForRating => 'Teşekkürler!';

  @override
  String get boostTitle => 'İlanını öne çıkar';

  @override
  String get boostSubtitle =>
      'Ana sayfadaki \"Öne çıkanlar\" alanında ve aramaların en üstünde görün.';

  @override
  String get boostMostPopular => 'En çok tercih edilen';

  @override
  String boostDays(int days) {
    return '$days gün';
  }

  @override
  String perDay(String amount) {
    return 'Günlüğü $amount ₺';
  }

  @override
  String get boostNoteExpire => 'Süre bitince ilan normal sıralamada kalır';

  @override
  String get boostNoteStack => 'Süren devam ederken alırsan üstüne eklenir';

  @override
  String boostCta(int days, String amount) {
    return '$days gün öne çıkar · $amount ₺';
  }

  @override
  String boostedUntil(String date) {
    return '$date tarihine kadar öne çıkarıldı';
  }

  @override
  String get errAUTH_REQUIRED => 'Giriş yapmalısın.';

  @override
  String get errBAD_CREDENTIALS => 'E-posta veya şifre hatalı.';

  @override
  String get errEMAIL_TAKEN => 'Bu e-posta ile kayıtlı bir hesap var.';

  @override
  String get errPHONE_NOT_VERIFIED => 'İlan vermek için telefonunu doğrula.';

  @override
  String get errLISTING_NOT_AVAILABLE => 'Bu ilan artık müsait değil.';

  @override
  String get errPAYMENT_FAILED =>
      'Ödeme alınamadı. Kart bilgilerini kontrol et.';

  @override
  String get errTOO_MANY_REQUESTS =>
      'Aynı anda en fazla 5 bekleyen hediye talebin olabilir.';

  @override
  String get errALREADY_REQUESTED => 'Bu hediyeyi zaten talep ettin.';

  @override
  String get errCODE_INVALID => 'Kod hatalı veya süresi dolmuş.';

  @override
  String get errRATE_LIMITED => 'Çok fazla deneme yaptın, biraz bekle.';

  @override
  String get errVALIDATION_FAILED => 'Bilgileri kontrol et.';

  @override
  String get cardInvalid => 'Bilgiyi kontrol et';

  @override
  String get phoneInvalid => '+905xxxxxxxxx biçiminde gir';

  @override
  String get reviewHint => 'İstersen birkaç kelime ekle';
}
