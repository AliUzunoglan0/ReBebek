import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import 'api.dart';

final _money = NumberFormat.decimalPattern('tr_TR');
final _moneyCents = NumberFormat('#,##0.00', 'tr_TR');

/// Kuruş → "1.800" ya da küsurat varsa "49,90".
String formatMoney(int kurus) => kurus % 100 == 0 ? _money.format(kurus ~/ 100) : _moneyCents.format(kurus / 100);

/// Kuruş → her zaman iki ondalık: "299,90".
String formatMoneyExact(int kurus) => _moneyCents.format(kurus / 100);

String _years(int months) {
  final y = months / 12;
  return y == y.roundToDouble() ? y.toInt().toString() : y.toStringAsFixed(1).replaceAll('.', ',');
}

String formatAge(AppLocalizations l, int min, int max) =>
    max < 24 ? l.ageMonths(min, max) : l.ageYears(_years(min), _years(max));

String formatDistance(AppLocalizations l, double km) =>
    l.distanceKm(km < 10 ? km.toStringAsFixed(1).replaceAll('.', ',').replaceAll(RegExp(r',0$'), '') : km.round().toString());

String conditionLabel(AppLocalizations l, String c) => switch (c) {
      'NEW_WITH_TAGS' => l.conditionNewWithTags,
      'VERY_GOOD' => l.conditionVeryGood,
      'GOOD' => l.conditionGood,
      _ => l.conditionUsed,
    };

String genderLabel(AppLocalizations l, String g) => switch (g) {
      'GIRL' => l.genderGirl,
      'BOY' => l.genderBoy,
      _ => l.genderUnisex,
    };

String deliveryLabel(AppLocalizations l, String d) => switch (d) {
      'SHIPPING' => l.deliveryShipping,
      'BOTH' => l.deliveryBoth,
      _ => l.deliveryHand,
    };

String orderStatusLabel(AppLocalizations l, String s) => switch (s) {
      'PENDING_PAYMENT' => l.orderPendingPayment,
      'PAID' => l.orderPaid,
      'SHIPPED' => l.orderShipped,
      'COMPLETED' => l.orderCompleted,
      _ => l.orderCancelled,
    };

/// Sunucu hata kodunu kullanıcının diline çevirir; bilinmeyen kodda sunucunun mesajını gösterir.
String errorText(AppLocalizations l, Object error) {
  if (error is! ApiException) return l.genericError;
  return switch (error.code) {
    'NETWORK' => l.networkError,
    'AUTH_REQUIRED' || 'TOKEN_INVALID' => l.errAUTH_REQUIRED,
    'BAD_CREDENTIALS' => l.errBAD_CREDENTIALS,
    'EMAIL_TAKEN' => l.errEMAIL_TAKEN,
    'PHONE_NOT_VERIFIED' => l.errPHONE_NOT_VERIFIED,
    'LISTING_NOT_AVAILABLE' => l.errLISTING_NOT_AVAILABLE,
    'PAYMENT_FAILED' => l.errPAYMENT_FAILED,
    'TOO_MANY_REQUESTS' => l.errTOO_MANY_REQUESTS,
    'ALREADY_REQUESTED' => l.errALREADY_REQUESTED,
    'CODE_INVALID' => l.errCODE_INVALID,
    'RATE_LIMITED' => l.errRATE_LIMITED,
    'VALIDATION_FAILED' => l.errVALIDATION_FAILED,
    _ => error.message.isNotEmpty ? error.message : l.genericError,
  };
}
