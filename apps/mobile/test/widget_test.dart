import 'package:flutter_test/flutter_test.dart';
import 'package:rebebek/core/format.dart';
import 'package:rebebek/widgets/card_form.dart';

void main() {
  test('kuruş tutarları Türkçe biçimlenir', () {
    expect(formatMoney(180000), '1.800');
    expect(formatMoney(4990), '49,90');
    expect(formatMoneyExact(29990), '299,90');
  });

  test('test kartları doğru belirtece çevrilir; kart numarası gönderilmez', () {
    final c = CardFormController();
    c.number.text = '4242 4242 4242 4242';
    expect(c.toTestToken(), 'tok_success');
    c.number.text = '4000 0000 0000 9995';
    expect(c.toTestToken(), 'tok_insufficient');
    c.number.text = '5555 5555 5555 4444';
    expect(c.toTestToken(), 'tok_declined');
    c.dispose();
  });
}
