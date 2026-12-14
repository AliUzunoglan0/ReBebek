import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/api.dart';
import '../../core/data.dart';
import '../../core/format.dart';
import '../../core/models.dart';
import '../../widgets/card_form.dart';
import '../../widgets/common.dart';

class BoostScreen extends ConsumerStatefulWidget {
  const BoostScreen({super.key, required this.listingId});
  final String listingId;

  @override
  ConsumerState<BoostScreen> createState() => _BoostScreenState();
}

class _BoostScreenState extends ConsumerState<BoostScreen> {
  final _form = GlobalKey<FormState>();
  final _card = CardFormController();
  String? _code;
  bool _busy = false;

  @override
  void dispose() {
    _card.dispose();
    super.dispose();
  }

  Future<void> _buy(BoostPackage p) async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await ref.read(apiProvider).post<Json>('/listings/${widget.listingId}/boost', {
        'packageCode': p.code,
        'paymentToken': _card.toTestToken(),
      });
      ref.invalidate(listingDetailProvider(widget.listingId));
      ref.invalidate(myListingsProvider);
      if (!mounted) return;
      context.toast(context.l.paymentSuccess);
      context.pop();
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.boostTitle)),
      body: AsyncView(
        value: ref.watch(boostPackagesProvider),
        onRetry: () => ref.invalidate(boostPackagesProvider),
        data: (packages) {
          if (packages.isEmpty) return EmptyView(l.genericError);
          // Orta paket "en çok tercih edilen" olarak öne çıkarılır.
          final popular = packages[packages.length ~/ 2];
          final selected = packages.firstWhere((p) => p.code == _code, orElse: () => popular);
          return Form(
            key: _form,
            child: ListView(padding: const EdgeInsets.all(16), children: [
              Text(l.boostSubtitle, style: const TextStyle(color: AppColors.muted)),
              const SizedBox(height: 16),
              for (final p in packages)
                _PackageTile(p, selected: p == selected, popular: p == popular, onTap: () => setState(() => _code = p.code)),
              const SizedBox(height: 8),
              for (final note in [l.boostNoteExpire, l.boostNoteStack])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(children: [
                    const Icon(Icons.check_circle_rounded, size: 18, color: AppColors.giftText),
                    const SizedBox(width: 8),
                    Expanded(child: Text(note, style: const TextStyle(fontSize: 13))),
                  ]),
                ),
              const SizedBox(height: 20),
              CardForm(controller: _card),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _busy ? null : () => _buy(selected),
                child: _busy
                    ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(l.boostCta(selected.days, formatMoneyExact(selected.price))),
              ),
            ]),
          );
        },
      ),
    );
  }
}

class _PackageTile extends StatelessWidget {
  const _PackageTile(this.p, {required this.selected, required this.popular, required this.onTap});
  final BoostPackage p;
  final bool selected, popular;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        selected: selected,
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: selected ? AppColors.primaryTint : AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: selected ? AppColors.primary : AppColors.line, width: selected ? 2 : 1),
            ),
            child: Row(children: [
              Icon(selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                  color: selected ? AppColors.primary : AppColors.muted),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Text(l.boostDays(p.days), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    if (popular) ...[const SizedBox(width: 8), Pill(l.boostMostPopular, bg: AppColors.warnBg, fg: AppColors.warnFg)],
                  ]),
                  Text(l.perDay(formatMoneyExact((p.price / p.days).round())), style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                ]),
              ),
              PriceText(p.price, size: 18),
            ]),
          ),
        ),
      ),
    );
  }
}
