import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/api.dart';
import '../../core/data.dart';
import '../../core/format.dart';
import '../../core/models.dart';
import '../../widgets/common.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key, required this.role});
  final String role;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(role == 'seller' ? l.mySales : l.myOrders)),
      body: AsyncView(
        value: ref.watch(ordersProvider(role)),
        onRetry: () => ref.invalidate(ordersProvider(role)),
        data: (orders) => orders.isEmpty
            ? EmptyView(l.noOrders, icon: Icons.shopping_bag_outlined)
            : ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: orders.length,
                separatorBuilder: (_, _) => const Divider(height: 1, color: AppColors.line),
                itemBuilder: (_, i) {
                  final o = orders[i];
                  return ListTile(
                    onTap: () => context.push('/orders/${o.id}'),
                    leading: SizedBox.square(dimension: 52, child: Photo(o.listingPhoto, seed: o.id.hashCode, radius: 12)),
                    title: Text(o.listingTitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text('${orderStatusLabel(l, o.status)} · ${DateFormat('d MMM', 'tr').format(o.createdAt)}'),
                    trailing: Text(l.price(formatMoneyExact(o.totalAmount)),
                        style: const TextStyle(color: AppColors.price, fontWeight: FontWeight.w800)),
                  );
                },
              ),
      ),
    );
  }
}

class OrderScreen extends ConsumerStatefulWidget {
  const OrderScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends ConsumerState<OrderScreen> {
  final _tracking = TextEditingController();
  final _comment = TextEditingController();
  int _rating = 5;
  bool _busy = false, _reviewed = false;

  @override
  void dispose() {
    _tracking.dispose();
    _comment.dispose();
    super.dispose();
  }

  Future<void> _post(String path, [Object? body, String? success]) async {
    setState(() => _busy = true);
    try {
      await ref.read(apiProvider).post<Object?>(path, body);
      ref
        ..invalidate(orderProvider(widget.id))
        ..invalidate(ordersProvider('buyer'))
        ..invalidate(ordersProvider('seller'));
      if (success != null && mounted) context.toast(success);
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _review(Order o) async {
    await _post('/reviews', {
      'listingId': o.listingId,
      'rating': _rating,
      if (_comment.text.trim().isNotEmpty) 'comment': _comment.text.trim(),
    }, context.l.thanksForRating);
    if (mounted) setState(() => _reviewed = true);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.orderTitle)),
      body: AsyncView(
        value: ref.watch(orderProvider(widget.id)),
        onRetry: () => ref.invalidate(orderProvider(widget.id)),
        data: (o) => ListView(padding: const EdgeInsets.all(16), children: [
          InkWell(
            onTap: o.listingId == null ? null : () => context.push('/listing/${o.listingId}'),
            child: Row(children: [
              SizedBox.square(dimension: 64, child: Photo(o.listingPhoto, seed: o.id.hashCode, radius: 14)),
              const SizedBox(width: 12),
              Expanded(child: Text(o.listingTitle, style: const TextStyle(fontWeight: FontWeight.w800))),
            ]),
          ),
          const SizedBox(height: 16),
          _Steps(o.status),
          const SizedBox(height: 16),
          _line(l.summaryItem, l.price(formatMoneyExact(o.itemPrice))),
          _line(l.summaryShipping, o.shippingFee == 0 ? l.handDeliveryFree : l.price(formatMoneyExact(o.shippingFee))),
          _line(l.summaryTotal, l.price(formatMoneyExact(o.totalAmount)), bold: true),
          if (o.isSeller && o.sellerPayout != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.giftBg, borderRadius: BorderRadius.circular(14)),
              child: Text(l.sellerPayout(formatMoneyExact(o.sellerPayout!), formatMoneyExact(o.commissionAmount ?? 0)),
                  style: const TextStyle(color: AppColors.giftFg, fontWeight: FontWeight.w700)),
            ),
          ],
          if (o.trackingCode != null) _line(l.trackingCode, o.trackingCode!),
          const SizedBox(height: 20),
          ..._actions(o),
        ]),
      ),
    );
  }

  List<Widget> _actions(Order o) {
    final l = context.l;
    final widgets = <Widget>[];
    // Elden teslimde satıcının adımı yok; alıcı buluşmada "Teslim aldım"a basar.
    if (o.isSeller && o.status == 'PAID' && o.deliveryMethod == 'SHIPPING') {
      widgets.addAll([
        TextField(controller: _tracking, decoration: InputDecoration(labelText: l.trackingCode)),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _busy ? null : () => _post('/orders/${o.id}/ship', {'trackingCode': _tracking.text.trim()}),
          child: Text(l.markShipped),
        ),
      ]);
    }
    if (!o.isSeller && (o.status == 'SHIPPED' || (o.status == 'PAID' && o.deliveryMethod == 'HAND'))) {
      widgets.add(FilledButton(onPressed: _busy ? null : () => _post('/orders/${o.id}/complete'), child: Text(l.confirmReceived)));
    }
    if (o.status == 'PENDING_PAYMENT' || o.status == 'PAID') {
      widgets.add(TextButton(onPressed: _busy ? null : () => _post('/orders/${o.id}/cancel'), child: Text(l.cancelOrder)));
    }
    if (o.status == 'COMPLETED' && !_reviewed) {
      widgets.addAll([
        Text(l.rateTitle, style: Theme.of(context).textTheme.titleMedium),
        Row(children: [
          for (var i = 1; i <= 5; i++)
            IconButton(
              tooltip: '$i',
              onPressed: () => setState(() => _rating = i),
              icon: Icon(i <= _rating ? Icons.star_rounded : Icons.star_border_rounded, color: AppColors.star, size: 32),
            ),
        ]),
        TextField(controller: _comment, maxLength: 500, decoration: InputDecoration(hintText: l.reviewHint)),
        FilledButton(onPressed: _busy ? null : () => _review(o), child: Text(l.rateSubmit)),
      ]);
    }
    return widgets;
  }

  Widget _line(String a, String b, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Expanded(child: Text(a, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w400))),
          Text(b, style: TextStyle(fontWeight: FontWeight.w700, color: bold ? AppColors.price : AppColors.ink)),
        ]),
      );
}

class _Steps extends StatelessWidget {
  const _Steps(this.status);
  final String status;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    if (status == 'CANCELLED' || status == 'EXPIRED' || status == 'REFUNDED') {
      return Pill(orderStatusLabel(l, status), bg: AppColors.line, fg: AppColors.inkSoft);
    }
    const order = ['PENDING_PAYMENT', 'PAID', 'SHIPPED', 'COMPLETED'];
    final current = order.indexOf(status);
    return Column(children: [
      for (final (i, s) in order.indexed)
        Row(children: [
          Icon(i <= current ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
              color: i <= current ? AppColors.giftText : AppColors.muted),
          const SizedBox(width: 10),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Text(orderStatusLabel(l, s),
                style: TextStyle(fontWeight: i == current ? FontWeight.w800 : FontWeight.w400,
                    color: i <= current ? AppColors.ink : AppColors.muted)),
          ),
        ]),
    ]);
  }
}
