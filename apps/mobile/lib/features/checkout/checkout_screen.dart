import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/api.dart';
import '../../core/auth.dart';
import '../../core/data.dart';
import '../../core/format.dart';
import '../../core/models.dart';
import '../../widgets/card_form.dart';
import '../../widgets/common.dart';

final _quoteProvider = FutureProvider.autoDispose.family<Json, (String, String)>((ref, args) =>
    ref.watch(apiProvider).get<Json>('/listings/${args.$1}/checkout-quote', query: {'deliveryMethod': args.$2}));

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key, required this.listingId});
  final String listingId;

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _form = GlobalKey<FormState>();
  final _card = CardFormController();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _city = TextEditingController();
  final _district = TextEditingController();
  final _line = TextEditingController();
  String? _delivery;
  String? _orderId; // ödeme başarısız olursa aynı siparişle tekrar denenir
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final me = ref.read(authProvider).me;
    _name.text = me?.name ?? '';
    _phone.text = me?.phone ?? '+90';
    _city.text = me?.city ?? '';
    _district.text = me?.district ?? '';
  }

  @override
  void dispose() {
    _card.dispose();
    for (final c in [_name, _phone, _city, _district, _line]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pay() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final api = ref.read(apiProvider);
    try {
      _orderId ??= (await api.post<Json>('/orders', {
        'listingId': widget.listingId,
        'deliveryMethod': _delivery,
        if (_delivery == 'SHIPPING')
          'shippingAddress': {
            'fullName': _name.text.trim(),
            'phone': _phone.text.replaceAll(' ', ''),
            'city': _city.text.trim(),
            'district': _district.text.trim(),
            'line': _line.text.trim(),
          },
      }))['id'] as String;
      await api.post<Json>('/orders/$_orderId/pay', {'paymentToken': _card.toTestToken()});
      ref
        ..invalidate(listingDetailProvider(widget.listingId))
        ..invalidate(ordersProvider('buyer'));
      if (!mounted) return;
      context.toast(context.l.paymentSuccess);
      context.pushReplacement('/orders/$_orderId');
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final detail = ref.watch(listingDetailProvider(widget.listingId));
    return Scaffold(
      appBar: AppBar(title: Text(l.checkoutTitle)),
      body: AsyncView(
        value: detail,
        data: (d) {
          final canShip = d.delivery != 'HAND';
          final canHand = d.delivery != 'SHIPPING';
          final delivery = _delivery ??= canShip ? 'SHIPPING' : 'HAND';
          final quote = ref.watch(_quoteProvider((d.id, delivery)));
          return Form(
            key: _form,
            child: ListView(padding: const EdgeInsets.all(16), children: [
              Row(children: [
                SizedBox.square(dimension: 64, child: Photo(d.photos.firstOrNull, seed: d.id.hashCode, radius: 14)),
                const SizedBox(width: 12),
                Expanded(child: Text(d.title, style: const TextStyle(fontWeight: FontWeight.w800))),
              ]),
              const SizedBox(height: 16),
              SegmentedButton<String>(
                segments: [
                  if (canShip) ButtonSegment(value: 'SHIPPING', label: Text(l.deliveryShipping), icon: const Icon(Icons.local_shipping_rounded)),
                  if (canHand) ButtonSegment(value: 'HAND', label: Text(l.deliveryHand), icon: const Icon(Icons.handshake_rounded)),
                ],
                selected: {delivery},
                onSelectionChanged: _orderId != null ? null : (s) => setState(() => _delivery = s.first),
              ),
              if (delivery == 'SHIPPING') ...[
                const SizedBox(height: 20),
                Text(l.addressTitle, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                TextFormField(controller: _name, decoration: InputDecoration(labelText: l.nameLabel),
                    validator: (v) => (v ?? '').trim().length < 3 ? l.requiredField : null),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]'))],
                  decoration: InputDecoration(labelText: l.phoneLabel, hintText: '+905xxxxxxxxx'),
                  validator: (v) => RegExp(r'^\+905\d{9}$').hasMatch((v ?? '').replaceAll(' ', '')) ? null : l.phoneInvalid,
                ),
                const SizedBox(height: 12),
                Row(spacing: 12, children: [
                  Expanded(child: TextFormField(controller: _city, decoration: InputDecoration(labelText: l.cityLabel),
                      validator: (v) => (v ?? '').trim().length < 2 ? l.requiredField : null)),
                  Expanded(child: TextFormField(controller: _district, decoration: InputDecoration(labelText: l.districtLabel),
                      validator: (v) => (v ?? '').trim().length < 2 ? l.requiredField : null)),
                ]),
                const SizedBox(height: 12),
                TextFormField(controller: _line, minLines: 2, maxLines: 3, decoration: InputDecoration(labelText: l.addressLine),
                    validator: (v) => (v ?? '').trim().length < 5 ? l.requiredField : null),
              ],
              const SizedBox(height: 24),
              CardForm(controller: _card),
              const SizedBox(height: 20),
              AsyncView(
                value: quote,
                data: (q) => _Summary(item: q['itemPrice'] as int, shipping: q['shippingFee'] as int, total: q['totalAmount'] as int),
              ),
              const SizedBox(height: 12),
              Row(children: [
                const Icon(Icons.lock_rounded, size: 18, color: AppColors.giftText),
                const SizedBox(width: 8),
                Expanded(child: Text(l.escrowNote, style: const TextStyle(color: AppColors.muted, fontSize: 13))),
              ]),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _busy || !quote.hasValue ? null : _pay,
                child: _busy
                    ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(l.payAmount(formatMoneyExact((quote.value?['totalAmount'] as int?) ?? 0))),
              ),
            ]),
          );
        },
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.item, required this.shipping, required this.total});
  final int item, shipping, total;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    Widget row(String a, String b, {bool bold = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(children: [
            Expanded(child: Text(a, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w400))),
            Text(b, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w600, color: bold ? AppColors.price : AppColors.ink)),
          ]),
        );
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.line)),
      child: Column(children: [
        row(l.summaryItem, l.price(formatMoneyExact(item))),
        row(l.summaryShipping, shipping == 0 ? l.handDeliveryFree : l.price(formatMoneyExact(shipping))),
        const Divider(color: AppColors.line),
        row(l.summaryTotal, l.price(formatMoneyExact(total)), bold: true),
      ]),
    );
  }
}
