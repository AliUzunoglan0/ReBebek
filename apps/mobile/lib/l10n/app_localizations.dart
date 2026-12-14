import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('tr')];

  /// No description provided for @appName.
  ///
  /// In tr, this message translates to:
  /// **'ReBebek'**
  String get appName;

  /// No description provided for @navExplore.
  ///
  /// In tr, this message translates to:
  /// **'Keşfet'**
  String get navExplore;

  /// No description provided for @navSearch.
  ///
  /// In tr, this message translates to:
  /// **'Ara'**
  String get navSearch;

  /// No description provided for @navSell.
  ///
  /// In tr, this message translates to:
  /// **'İlan ver'**
  String get navSell;

  /// No description provided for @navMessages.
  ///
  /// In tr, this message translates to:
  /// **'Mesajlar'**
  String get navMessages;

  /// No description provided for @navProfile.
  ///
  /// In tr, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @filterAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get filterAll;

  /// No description provided for @filterSale.
  ///
  /// In tr, this message translates to:
  /// **'Satılık'**
  String get filterSale;

  /// No description provided for @filterGift.
  ///
  /// In tr, this message translates to:
  /// **'Hediye'**
  String get filterGift;

  /// No description provided for @searchHint.
  ///
  /// In tr, this message translates to:
  /// **'Body, puset, masal kitabı ara…'**
  String get searchHint;

  /// No description provided for @nearbyGifts.
  ///
  /// In tr, this message translates to:
  /// **'Yakınındaki hediyeler'**
  String get nearbyGifts;

  /// No description provided for @featured.
  ///
  /// In tr, this message translates to:
  /// **'Öne çıkanlar'**
  String get featured;

  /// No description provided for @newListings.
  ///
  /// In tr, this message translates to:
  /// **'Yeni ilanlar'**
  String get newListings;

  /// No description provided for @seeAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get seeAll;

  /// No description provided for @emptyListings.
  ///
  /// In tr, this message translates to:
  /// **'Şimdilik burada ilan yok.'**
  String get emptyListings;

  /// No description provided for @loadMore.
  ///
  /// In tr, this message translates to:
  /// **'Daha fazla'**
  String get loadMore;

  /// No description provided for @retry.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar dene'**
  String get retry;

  /// No description provided for @genericError.
  ///
  /// In tr, this message translates to:
  /// **'Bir şeyler ters gitti.'**
  String get genericError;

  /// No description provided for @networkError.
  ///
  /// In tr, this message translates to:
  /// **'Sunucuya ulaşılamadı. İnternet bağlantını kontrol et.'**
  String get networkError;

  /// No description provided for @giftBadge.
  ///
  /// In tr, this message translates to:
  /// **'Hediye'**
  String get giftBadge;

  /// No description provided for @boostedBadge.
  ///
  /// In tr, this message translates to:
  /// **'Öne çıkan'**
  String get boostedBadge;

  /// No description provided for @reservedBadge.
  ///
  /// In tr, this message translates to:
  /// **'Rezerve'**
  String get reservedBadge;

  /// No description provided for @soldBadge.
  ///
  /// In tr, this message translates to:
  /// **'Satıldı'**
  String get soldBadge;

  /// No description provided for @givenBadge.
  ///
  /// In tr, this message translates to:
  /// **'Teslim edildi'**
  String get givenBadge;

  /// No description provided for @price.
  ///
  /// In tr, this message translates to:
  /// **'{amount} ₺'**
  String price(String amount);

  /// No description provided for @distanceKm.
  ///
  /// In tr, this message translates to:
  /// **'~{km} km'**
  String distanceKm(String km);

  /// No description provided for @ageMonths.
  ///
  /// In tr, this message translates to:
  /// **'{min}-{max} ay'**
  String ageMonths(int min, int max);

  /// No description provided for @ageYears.
  ///
  /// In tr, this message translates to:
  /// **'{min}-{max} yaş'**
  String ageYears(String min, String max);

  /// No description provided for @conditionNewWithTags.
  ///
  /// In tr, this message translates to:
  /// **'Yeni etiketli'**
  String get conditionNewWithTags;

  /// No description provided for @conditionVeryGood.
  ///
  /// In tr, this message translates to:
  /// **'Çok iyi'**
  String get conditionVeryGood;

  /// No description provided for @conditionGood.
  ///
  /// In tr, this message translates to:
  /// **'İyi'**
  String get conditionGood;

  /// No description provided for @conditionUsed.
  ///
  /// In tr, this message translates to:
  /// **'Kullanılmış'**
  String get conditionUsed;

  /// No description provided for @genderGirl.
  ///
  /// In tr, this message translates to:
  /// **'Kız'**
  String get genderGirl;

  /// No description provided for @genderBoy.
  ///
  /// In tr, this message translates to:
  /// **'Erkek'**
  String get genderBoy;

  /// No description provided for @genderUnisex.
  ///
  /// In tr, this message translates to:
  /// **'Unisex'**
  String get genderUnisex;

  /// No description provided for @deliveryHand.
  ///
  /// In tr, this message translates to:
  /// **'Elden'**
  String get deliveryHand;

  /// No description provided for @deliveryShipping.
  ///
  /// In tr, this message translates to:
  /// **'Kargo'**
  String get deliveryShipping;

  /// No description provided for @deliveryBoth.
  ///
  /// In tr, this message translates to:
  /// **'Elden veya kargo'**
  String get deliveryBoth;

  /// No description provided for @factAge.
  ///
  /// In tr, this message translates to:
  /// **'Yaş'**
  String get factAge;

  /// No description provided for @factSize.
  ///
  /// In tr, this message translates to:
  /// **'Beden'**
  String get factSize;

  /// No description provided for @factGender.
  ///
  /// In tr, this message translates to:
  /// **'Cinsiyet'**
  String get factGender;

  /// No description provided for @factCondition.
  ///
  /// In tr, this message translates to:
  /// **'Durum'**
  String get factCondition;

  /// No description provided for @viewsCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} görüntülenme'**
  String viewsCount(int count);

  /// No description provided for @memberSince.
  ///
  /// In tr, this message translates to:
  /// **'{year}\'ten beri üye'**
  String memberSince(String year);

  /// No description provided for @ratingLine.
  ///
  /// In tr, this message translates to:
  /// **'{rating} puan · {count} değerlendirme'**
  String ratingLine(String rating, int count);

  /// No description provided for @noRatingYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz değerlendirme yok'**
  String get noRatingYet;

  /// No description provided for @verified.
  ///
  /// In tr, this message translates to:
  /// **'Doğrulanmış'**
  String get verified;

  /// No description provided for @giftRequestCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} kişi talep etti.'**
  String giftRequestCount(int count);

  /// No description provided for @message.
  ///
  /// In tr, this message translates to:
  /// **'Mesaj'**
  String get message;

  /// No description provided for @iWantIt.
  ///
  /// In tr, this message translates to:
  /// **'İstiyorum'**
  String get iWantIt;

  /// No description provided for @buyNow.
  ///
  /// In tr, this message translates to:
  /// **'Satın al'**
  String get buyNow;

  /// No description provided for @requestSent.
  ///
  /// In tr, this message translates to:
  /// **'Talebin gönderildi'**
  String get requestSent;

  /// No description provided for @requestAccepted.
  ///
  /// In tr, this message translates to:
  /// **'Hediye sana ayrıldı'**
  String get requestAccepted;

  /// No description provided for @requestDeclined.
  ///
  /// In tr, this message translates to:
  /// **'Talebin bu sefer seçilmedi'**
  String get requestDeclined;

  /// No description provided for @giftRequestTitle.
  ///
  /// In tr, this message translates to:
  /// **'Neden istiyorsun?'**
  String get giftRequestTitle;

  /// No description provided for @giftRequestHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn: Ekimde doğum yapacağım, hafta içi akşam alabilirim.'**
  String get giftRequestHint;

  /// No description provided for @send.
  ///
  /// In tr, this message translates to:
  /// **'Gönder'**
  String get send;

  /// No description provided for @cancel.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get cancel;

  /// No description provided for @ownListing.
  ///
  /// In tr, this message translates to:
  /// **'Bu senin ilanın'**
  String get ownListing;

  /// No description provided for @manageRequests.
  ///
  /// In tr, this message translates to:
  /// **'Talepleri gör'**
  String get manageRequests;

  /// No description provided for @boostListing.
  ///
  /// In tr, this message translates to:
  /// **'Öne çıkar'**
  String get boostListing;

  /// No description provided for @markGiven.
  ///
  /// In tr, this message translates to:
  /// **'Teslim edildi'**
  String get markGiven;

  /// No description provided for @markSold.
  ///
  /// In tr, this message translates to:
  /// **'Satıldı'**
  String get markSold;

  /// No description provided for @removeListing.
  ///
  /// In tr, this message translates to:
  /// **'Yayından kaldır'**
  String get removeListing;

  /// No description provided for @report.
  ///
  /// In tr, this message translates to:
  /// **'Şikayet et'**
  String get report;

  /// No description provided for @reportSent.
  ///
  /// In tr, this message translates to:
  /// **'Şikayetin alındı, teşekkürler.'**
  String get reportSent;

  /// No description provided for @giftRequestsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hediye talepleri'**
  String get giftRequestsTitle;

  /// No description provided for @giftRequestsHelp.
  ///
  /// In tr, this message translates to:
  /// **'Birini seç; seçtiğin kişiyle sohbet açılır, diğerlerine nazik bir bildirim gider.'**
  String get giftRequestsHelp;

  /// No description provided for @chooseThisPerson.
  ///
  /// In tr, this message translates to:
  /// **'Bu kişiyi seç'**
  String get chooseThisPerson;

  /// No description provided for @decline.
  ///
  /// In tr, this message translates to:
  /// **'Reddet'**
  String get decline;

  /// No description provided for @noRequestsYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz talep yok.'**
  String get noRequestsYet;

  /// No description provided for @statusAccepted.
  ///
  /// In tr, this message translates to:
  /// **'Seçildi'**
  String get statusAccepted;

  /// No description provided for @statusDeclined.
  ///
  /// In tr, this message translates to:
  /// **'Seçilmedi'**
  String get statusDeclined;

  /// No description provided for @statusPending.
  ///
  /// In tr, this message translates to:
  /// **'Bekliyor'**
  String get statusPending;

  /// No description provided for @sellTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni ilan'**
  String get sellTitle;

  /// No description provided for @addPhoto.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf'**
  String get addPhoto;

  /// No description provided for @photosCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} / 8'**
  String photosCount(int count);

  /// No description provided for @coverPhoto.
  ///
  /// In tr, this message translates to:
  /// **'Kapak'**
  String get coverPhoto;

  /// No description provided for @listingType.
  ///
  /// In tr, this message translates to:
  /// **'İlan tipi'**
  String get listingType;

  /// No description provided for @typeSaleHelp.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat belirle'**
  String get typeSaleHelp;

  /// No description provided for @typeGiftHelp.
  ///
  /// In tr, this message translates to:
  /// **'Ücretsiz ver'**
  String get typeGiftHelp;

  /// No description provided for @titleLabel.
  ///
  /// In tr, this message translates to:
  /// **'Başlık'**
  String get titleLabel;

  /// No description provided for @descriptionLabel.
  ///
  /// In tr, this message translates to:
  /// **'Açıklama'**
  String get descriptionLabel;

  /// No description provided for @categoryLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kategori'**
  String get categoryLabel;

  /// No description provided for @priceLabel.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat (₺)'**
  String get priceLabel;

  /// No description provided for @ageRangeLabel.
  ///
  /// In tr, this message translates to:
  /// **'Yaş aralığı'**
  String get ageRangeLabel;

  /// No description provided for @sizeLabel.
  ///
  /// In tr, this message translates to:
  /// **'Beden (isteğe bağlı)'**
  String get sizeLabel;

  /// No description provided for @conditionLabel.
  ///
  /// In tr, this message translates to:
  /// **'Durumu'**
  String get conditionLabel;

  /// No description provided for @deliveryLabel.
  ///
  /// In tr, this message translates to:
  /// **'Teslim'**
  String get deliveryLabel;

  /// No description provided for @cityLabel.
  ///
  /// In tr, this message translates to:
  /// **'İl'**
  String get cityLabel;

  /// No description provided for @districtLabel.
  ///
  /// In tr, this message translates to:
  /// **'İlçe'**
  String get districtLabel;

  /// No description provided for @publish.
  ///
  /// In tr, this message translates to:
  /// **'Yayınla'**
  String get publish;

  /// No description provided for @published.
  ///
  /// In tr, this message translates to:
  /// **'İlanın yayında!'**
  String get published;

  /// No description provided for @requiredField.
  ///
  /// In tr, this message translates to:
  /// **'Bu alan gerekli'**
  String get requiredField;

  /// No description provided for @photoRequired.
  ///
  /// In tr, this message translates to:
  /// **'En az bir fotoğraf ekle'**
  String get photoRequired;

  /// No description provided for @uploading.
  ///
  /// In tr, this message translates to:
  /// **'Yükleniyor…'**
  String get uploading;

  /// No description provided for @conversationsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Mesajlar'**
  String get conversationsTitle;

  /// No description provided for @noConversations.
  ///
  /// In tr, this message translates to:
  /// **'Henüz mesajın yok. Beğendiğin bir ilana yazarak başla.'**
  String get noConversations;

  /// No description provided for @typeMessage.
  ///
  /// In tr, this message translates to:
  /// **'Mesaj yaz…'**
  String get typeMessage;

  /// No description provided for @safetyTip.
  ///
  /// In tr, this message translates to:
  /// **'Güvenliğin için kapora veya IBAN isteyen kişilere ödeme yapma. Buluşmaları kalabalık yerlerde yap.'**
  String get safetyTip;

  /// No description provided for @today.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get today;

  /// No description provided for @profileTitle.
  ///
  /// In tr, this message translates to:
  /// **'Profilim'**
  String get profileTitle;

  /// No description provided for @tabActive.
  ///
  /// In tr, this message translates to:
  /// **'Aktif'**
  String get tabActive;

  /// No description provided for @tabReserved.
  ///
  /// In tr, this message translates to:
  /// **'Rezerve'**
  String get tabReserved;

  /// No description provided for @tabClosed.
  ///
  /// In tr, this message translates to:
  /// **'Kapanan'**
  String get tabClosed;

  /// No description provided for @favorites.
  ///
  /// In tr, this message translates to:
  /// **'Favorilerim'**
  String get favorites;

  /// No description provided for @myOrders.
  ///
  /// In tr, this message translates to:
  /// **'Siparişlerim'**
  String get myOrders;

  /// No description provided for @mySales.
  ///
  /// In tr, this message translates to:
  /// **'Satışlarım'**
  String get mySales;

  /// No description provided for @myGiftRequests.
  ///
  /// In tr, this message translates to:
  /// **'Hediye taleplerim'**
  String get myGiftRequests;

  /// No description provided for @logout.
  ///
  /// In tr, this message translates to:
  /// **'Çıkış yap'**
  String get logout;

  /// No description provided for @deleteAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesabımı sil'**
  String get deleteAccount;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın ve ilanların kalıcı olarak silinecek. Emin misin?'**
  String get deleteAccountConfirm;

  /// No description provided for @privacy.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik ve KVKK'**
  String get privacy;

  /// No description provided for @giftsGiven.
  ///
  /// In tr, this message translates to:
  /// **'hediye verdi'**
  String get giftsGiven;

  /// No description provided for @salesCount.
  ///
  /// In tr, this message translates to:
  /// **'satış'**
  String get salesCount;

  /// No description provided for @loginTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar hoş geldin'**
  String get loginTitle;

  /// No description provided for @registerTitle.
  ///
  /// In tr, this message translates to:
  /// **'Aramıza katıl'**
  String get registerTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Bebeğinin büyüdüğü eşyalara yeni bir yuva bul.'**
  String get loginSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In tr, this message translates to:
  /// **'E-posta'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In tr, this message translates to:
  /// **'Şifre'**
  String get passwordLabel;

  /// No description provided for @nameLabel.
  ///
  /// In tr, this message translates to:
  /// **'Ad soyad'**
  String get nameLabel;

  /// No description provided for @login.
  ///
  /// In tr, this message translates to:
  /// **'Giriş yap'**
  String get login;

  /// No description provided for @register.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt ol'**
  String get register;

  /// No description provided for @noAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın yok mu? Kayıt ol'**
  String get noAccount;

  /// No description provided for @haveAccount.
  ///
  /// In tr, this message translates to:
  /// **'Zaten üye misin? Giriş yap'**
  String get haveAccount;

  /// No description provided for @passwordTooShort.
  ///
  /// In tr, this message translates to:
  /// **'Şifre en az 8 karakter olmalı'**
  String get passwordTooShort;

  /// No description provided for @invalidEmail.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir e-posta gir'**
  String get invalidEmail;

  /// No description provided for @termsNote.
  ///
  /// In tr, this message translates to:
  /// **'Devam ederek Kullanım Koşulları\'nı ve Aydınlatma Metni\'ni kabul etmiş olursun.'**
  String get termsNote;

  /// No description provided for @loginRequired.
  ///
  /// In tr, this message translates to:
  /// **'Bu işlem için giriş yapmalısın.'**
  String get loginRequired;

  /// No description provided for @phoneTitle.
  ///
  /// In tr, this message translates to:
  /// **'Telefonunu doğrula'**
  String get phoneTitle;

  /// No description provided for @phoneSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'İlan vermek ve mesajlaşmak için telefon doğrulaması gerekiyor. Numaran kimseyle paylaşılmaz.'**
  String get phoneSubtitle;

  /// No description provided for @phoneLabel.
  ///
  /// In tr, this message translates to:
  /// **'Cep telefonu'**
  String get phoneLabel;

  /// No description provided for @sendCode.
  ///
  /// In tr, this message translates to:
  /// **'Kod gönder'**
  String get sendCode;

  /// No description provided for @codeLabel.
  ///
  /// In tr, this message translates to:
  /// **'6 haneli kod'**
  String get codeLabel;

  /// No description provided for @verify.
  ///
  /// In tr, this message translates to:
  /// **'Doğrula'**
  String get verify;

  /// No description provided for @devCodeHint.
  ///
  /// In tr, this message translates to:
  /// **'Geliştirme kodu: {code}'**
  String devCodeHint(String code);

  /// No description provided for @phoneVerified.
  ///
  /// In tr, this message translates to:
  /// **'Telefonun doğrulandı'**
  String get phoneVerified;

  /// No description provided for @checkoutTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ödeme'**
  String get checkoutTitle;

  /// No description provided for @handDeliveryFree.
  ///
  /// In tr, this message translates to:
  /// **'Ücretsiz'**
  String get handDeliveryFree;

  /// No description provided for @addressTitle.
  ///
  /// In tr, this message translates to:
  /// **'Teslimat adresi'**
  String get addressTitle;

  /// No description provided for @addressLine.
  ///
  /// In tr, this message translates to:
  /// **'Adres'**
  String get addressLine;

  /// No description provided for @cardTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kart bilgileri'**
  String get cardTitle;

  /// No description provided for @testMode.
  ///
  /// In tr, this message translates to:
  /// **'Test modu'**
  String get testMode;

  /// No description provided for @testModeNote.
  ///
  /// In tr, this message translates to:
  /// **'Şu an gerçek ödeme alınmıyor. Kart bilgileri ReBebek sunucusuna hiç gönderilmez. Başarılı ödeme için 4242 4242 4242 4242, yetersiz bakiye için 4000 0000 0000 9995 kullan.'**
  String get testModeNote;

  /// No description provided for @cardNumber.
  ///
  /// In tr, this message translates to:
  /// **'Kart numarası'**
  String get cardNumber;

  /// No description provided for @cardExpiry.
  ///
  /// In tr, this message translates to:
  /// **'Son kullanma'**
  String get cardExpiry;

  /// No description provided for @cardCvv.
  ///
  /// In tr, this message translates to:
  /// **'CVV'**
  String get cardCvv;

  /// No description provided for @cardHolder.
  ///
  /// In tr, this message translates to:
  /// **'Kart üzerindeki isim'**
  String get cardHolder;

  /// No description provided for @summaryItem.
  ///
  /// In tr, this message translates to:
  /// **'Ürün'**
  String get summaryItem;

  /// No description provided for @summaryShipping.
  ///
  /// In tr, this message translates to:
  /// **'Kargo'**
  String get summaryShipping;

  /// No description provided for @summaryTotal.
  ///
  /// In tr, this message translates to:
  /// **'Toplam'**
  String get summaryTotal;

  /// No description provided for @escrowNote.
  ///
  /// In tr, this message translates to:
  /// **'Paran, ürünü teslim alıp onaylayana kadar güvencede bekler.'**
  String get escrowNote;

  /// No description provided for @payAmount.
  ///
  /// In tr, this message translates to:
  /// **'{amount} ₺ öde'**
  String payAmount(String amount);

  /// No description provided for @paymentSuccess.
  ///
  /// In tr, this message translates to:
  /// **'Ödeme alındı! Satıcı ürünü hazırlıyor.'**
  String get paymentSuccess;

  /// No description provided for @orderTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sipariş'**
  String get orderTitle;

  /// No description provided for @orderPendingPayment.
  ///
  /// In tr, this message translates to:
  /// **'Ödeme bekleniyor'**
  String get orderPendingPayment;

  /// No description provided for @orderPaid.
  ///
  /// In tr, this message translates to:
  /// **'Ödendi, gönderilmeyi bekliyor'**
  String get orderPaid;

  /// No description provided for @orderShipped.
  ///
  /// In tr, this message translates to:
  /// **'Yolda'**
  String get orderShipped;

  /// No description provided for @orderCompleted.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlandı'**
  String get orderCompleted;

  /// No description provided for @orderCancelled.
  ///
  /// In tr, this message translates to:
  /// **'İptal edildi'**
  String get orderCancelled;

  /// No description provided for @markShipped.
  ///
  /// In tr, this message translates to:
  /// **'Gönderdim'**
  String get markShipped;

  /// No description provided for @trackingCode.
  ///
  /// In tr, this message translates to:
  /// **'Kargo takip numarası'**
  String get trackingCode;

  /// No description provided for @confirmReceived.
  ///
  /// In tr, this message translates to:
  /// **'Teslim aldım'**
  String get confirmReceived;

  /// No description provided for @cancelOrder.
  ///
  /// In tr, this message translates to:
  /// **'Siparişi iptal et'**
  String get cancelOrder;

  /// No description provided for @sellerPayout.
  ///
  /// In tr, this message translates to:
  /// **'Sana aktarılacak: {amount} ₺ (komisyon {fee} ₺)'**
  String sellerPayout(String amount, String fee);

  /// No description provided for @noOrders.
  ///
  /// In tr, this message translates to:
  /// **'Henüz sipariş yok.'**
  String get noOrders;

  /// No description provided for @rateTitle.
  ///
  /// In tr, this message translates to:
  /// **'Nasıl geçti?'**
  String get rateTitle;

  /// No description provided for @rateSubmit.
  ///
  /// In tr, this message translates to:
  /// **'Değerlendir'**
  String get rateSubmit;

  /// No description provided for @thanksForRating.
  ///
  /// In tr, this message translates to:
  /// **'Teşekkürler!'**
  String get thanksForRating;

  /// No description provided for @boostTitle.
  ///
  /// In tr, this message translates to:
  /// **'İlanını öne çıkar'**
  String get boostTitle;

  /// No description provided for @boostSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Ana sayfadaki \"Öne çıkanlar\" alanında ve aramaların en üstünde görün.'**
  String get boostSubtitle;

  /// No description provided for @boostMostPopular.
  ///
  /// In tr, this message translates to:
  /// **'En çok tercih edilen'**
  String get boostMostPopular;

  /// No description provided for @boostDays.
  ///
  /// In tr, this message translates to:
  /// **'{days} gün'**
  String boostDays(int days);

  /// No description provided for @perDay.
  ///
  /// In tr, this message translates to:
  /// **'Günlüğü {amount} ₺'**
  String perDay(String amount);

  /// No description provided for @boostNoteExpire.
  ///
  /// In tr, this message translates to:
  /// **'Süre bitince ilan normal sıralamada kalır'**
  String get boostNoteExpire;

  /// No description provided for @boostNoteStack.
  ///
  /// In tr, this message translates to:
  /// **'Süren devam ederken alırsan üstüne eklenir'**
  String get boostNoteStack;

  /// No description provided for @boostCta.
  ///
  /// In tr, this message translates to:
  /// **'{days} gün öne çıkar · {amount} ₺'**
  String boostCta(int days, String amount);

  /// No description provided for @boostedUntil.
  ///
  /// In tr, this message translates to:
  /// **'{date} tarihine kadar öne çıkarıldı'**
  String boostedUntil(String date);

  /// No description provided for @errAUTH_REQUIRED.
  ///
  /// In tr, this message translates to:
  /// **'Giriş yapmalısın.'**
  String get errAUTH_REQUIRED;

  /// No description provided for @errBAD_CREDENTIALS.
  ///
  /// In tr, this message translates to:
  /// **'E-posta veya şifre hatalı.'**
  String get errBAD_CREDENTIALS;

  /// No description provided for @errEMAIL_TAKEN.
  ///
  /// In tr, this message translates to:
  /// **'Bu e-posta ile kayıtlı bir hesap var.'**
  String get errEMAIL_TAKEN;

  /// No description provided for @errPHONE_NOT_VERIFIED.
  ///
  /// In tr, this message translates to:
  /// **'İlan vermek için telefonunu doğrula.'**
  String get errPHONE_NOT_VERIFIED;

  /// No description provided for @errLISTING_NOT_AVAILABLE.
  ///
  /// In tr, this message translates to:
  /// **'Bu ilan artık müsait değil.'**
  String get errLISTING_NOT_AVAILABLE;

  /// No description provided for @errPAYMENT_FAILED.
  ///
  /// In tr, this message translates to:
  /// **'Ödeme alınamadı. Kart bilgilerini kontrol et.'**
  String get errPAYMENT_FAILED;

  /// No description provided for @errTOO_MANY_REQUESTS.
  ///
  /// In tr, this message translates to:
  /// **'Aynı anda en fazla 5 bekleyen hediye talebin olabilir.'**
  String get errTOO_MANY_REQUESTS;

  /// No description provided for @errALREADY_REQUESTED.
  ///
  /// In tr, this message translates to:
  /// **'Bu hediyeyi zaten talep ettin.'**
  String get errALREADY_REQUESTED;

  /// No description provided for @errCODE_INVALID.
  ///
  /// In tr, this message translates to:
  /// **'Kod hatalı veya süresi dolmuş.'**
  String get errCODE_INVALID;

  /// No description provided for @errRATE_LIMITED.
  ///
  /// In tr, this message translates to:
  /// **'Çok fazla deneme yaptın, biraz bekle.'**
  String get errRATE_LIMITED;

  /// No description provided for @errVALIDATION_FAILED.
  ///
  /// In tr, this message translates to:
  /// **'Bilgileri kontrol et.'**
  String get errVALIDATION_FAILED;

  /// No description provided for @cardInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Bilgiyi kontrol et'**
  String get cardInvalid;

  /// No description provided for @phoneInvalid.
  ///
  /// In tr, this message translates to:
  /// **'+905xxxxxxxxx biçiminde gir'**
  String get phoneInvalid;

  /// No description provided for @reviewHint.
  ///
  /// In tr, this message translates to:
  /// **'İstersen birkaç kelime ekle'**
  String get reviewHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
