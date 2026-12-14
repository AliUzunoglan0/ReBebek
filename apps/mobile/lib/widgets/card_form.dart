import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import 'common.dart';

/// Test modu kart formu. Kart numarası hiçbir zaman sunucuya gönderilmez:
/// gerçek entegrasyonda bu alanlar ödeme kuruluşunun SDK'sı ile tokenlaştırılacak.
/// Şimdilik sahte sağlayıcının anladığı test belirtecine çevrilir.
class CardFormController {
  final number = TextEditingController();
  final expiry = TextEditingController();
  final cvv = TextEditingController();
  final holder = TextEditingController();

  String get _digits => number.text.replaceAll(RegExp(r'\D'), '');

  String toTestToken() => switch (_digits) {
        '4242424242424242' => 'tok_success',
        '4000000000009995' => 'tok_insufficient',
        _ => 'tok_declined',
      };

  void dispose() {
    for (final c in [number, expiry, cvv, holder]) {
      c.dispose();
    }
  }
}

bool _luhn(String digits) {
  var sum = 0;
  for (var i = 0; i < digits.length; i++) {
    var d = int.parse(digits[digits.length - 1 - i]);
    if (i.isOdd) {
      d *= 2;
      if (d > 9) d -= 9;
    }
    sum += d;
  }
  return digits.length >= 15 && sum % 10 == 0;
}

class CardForm extends StatelessWidget {
  const CardForm({super.key, required this.controller});
  final CardFormController controller;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(child: Text(l.cardTitle, style: Theme.of(context).textTheme.titleMedium)),
        Pill(l.testMode, bg: AppColors.warnBg, fg: AppColors.warnFg, icon: Icons.science_rounded),
      ]),
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: AppColors.warnBg, borderRadius: BorderRadius.circular(14)),
        child: Text(l.testModeNote, style: const TextStyle(color: AppColors.warnFg, fontSize: 12.5)),
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: controller.number,
        keyboardType: TextInputType.number,
        autofillHints: const [AutofillHints.creditCardNumber],
        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(16), _GroupFormatter(4, ' ')],
        decoration: InputDecoration(labelText: l.cardNumber, prefixIcon: const Icon(Icons.credit_card_rounded)),
        validator: (v) => _luhn((v ?? '').replaceAll(' ', '')) ? null : l.cardInvalid,
      ),
      const SizedBox(height: 12),
      Row(spacing: 12, children: [
        Expanded(
          child: TextFormField(
            controller: controller.expiry,
            keyboardType: TextInputType.number,
            autofillHints: const [AutofillHints.creditCardExpirationDate],
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4), _GroupFormatter(2, '/')],
            decoration: InputDecoration(labelText: l.cardExpiry, hintText: 'AA/YY'),
            validator: (v) {
              final m = RegExp(r'^(\d{2})/(\d{2})$').firstMatch(v ?? '');
              if (m == null) return l.cardInvalid;
              final month = int.parse(m[1]!), year = 2000 + int.parse(m[2]!);
              final now = DateTime.now();
              if (month < 1 || month > 12 || DateTime(year, month + 1).isBefore(DateTime(now.year, now.month + 1))) {
                return l.cardInvalid;
              }
              return null;
            },
          ),
        ),
        Expanded(
          child: TextFormField(
            controller: controller.cvv,
            keyboardType: TextInputType.number,
            obscureText: true,
            autofillHints: const [AutofillHints.creditCardSecurityCode],
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
            decoration: InputDecoration(labelText: l.cardCvv),
            validator: (v) => (v ?? '').length >= 3 ? null : l.cardInvalid,
          ),
        ),
      ]),
      const SizedBox(height: 12),
      TextFormField(
        controller: controller.holder,
        textCapitalization: TextCapitalization.characters,
        autofillHints: const [AutofillHints.creditCardName],
        decoration: InputDecoration(labelText: l.cardHolder),
        validator: (v) => (v ?? '').trim().length < 3 ? l.requiredField : null,
      ),
    ]);
  }
}

class _GroupFormatter extends TextInputFormatter {
  _GroupFormatter(this.size, this.sep);
  final int size;
  final String sep;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final b = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && i % size == 0 && (sep == ' ' || i == size)) b.write(sep);
      b.write(digits[i]);
    }
    final text = b.toString();
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}
