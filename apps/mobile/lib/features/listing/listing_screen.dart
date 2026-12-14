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

class ListingScreen extends ConsumerWidget {
  const ListingScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(listingDetailProvider(id));
    return Scaffold(
      body: AsyncView(
        value: detail,
        onRetry: () => ref.invalidate(listingDetailProvider(id)),
        data: (d) => _Body(d),
      ),
      bottomNavigationBar: detail.hasValue ? _ActionBar(detail.value!) : null,
    );
  }
}

class _Body extends ConsumerStatefulWidget {
  const _Body(this.d);
  final ListingDetail d;

  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState extends ConsumerState<_Body> {
  int _photo = 0;

  Future<void> _toggleFavorite() async {
    if (!requireAuth(context, ref)) return;
    final api = ref.read(apiProvider);
    try {
      widget.d.isFavorite
          ? await api.delete<void>('/listings/${widget.d.id}/favorite')
          : await api.put<void>('/listings/${widget.d.id}/favorite');
      ref.invalidate(listingDetailProvider(widget.d.id));
    } catch (e) {
      if (mounted) context.toastError(e);
    }
  }

  Future<void> _report() async {
    if (!requireAuth(context, ref)) return;
    try {
      await ref.read(apiProvider).post<void>('/reports', {'targetType': 'LISTING', 'targetId': widget.d.id, 'reason': 'OTHER'});
      if (mounted) context.toast(context.l.reportSent);
    } catch (e) {
      if (mounted) context.toastError(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final d = widget.d;
    final t = Theme.of(context).textTheme;
    final photos = d.photos.isEmpty ? <String?>[null] : d.photos;
    final status = statusPill(context, d.status);

    return CustomScrollView(slivers: [
      SliverAppBar(
        pinned: true,
        expandedHeight: 360,
        backgroundColor: AppColors.background,
        actions: [
          IconButton(
            tooltip: l.favorites,
            onPressed: _toggleFavorite,
            icon: Icon(d.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: AppColors.primary),
          ),
          if (!d.isOwner)
            PopupMenuButton<String>(
              onSelected: (_) => _report(),
              itemBuilder: (_) => [PopupMenuItem(value: 'report', child: Text(l.report))],
            ),
        ],
        flexibleSpace: FlexibleSpaceBar(
          background: Stack(fit: StackFit.expand, children: [
            PageView.builder(
              itemCount: photos.length,
              onPageChanged: (i) => setState(() => _photo = i),
              itemBuilder: (_, i) => Photo(photos[i], seed: d.id.hashCode + i, radius: 0, fit: BoxFit.cover),
            ),
            if (photos.length > 1)
              Positioned(
                bottom: 12,
                left: 0,
                right: 0,
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  for (var i = 0; i < photos.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == _photo ? 18 : 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: i == _photo ? AppColors.primary : Colors.white,
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                ]),
              ),
          ]),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        sliver: SliverList.list(children: [
          Wrap(spacing: 6, runSpacing: 6, children: [
            if (d.isGift) Pill.gift(context),
            if (d.isBoosted) Pill.boosted(context),
            ?status,
            Pill(d.categoryName, bg: AppColors.chipBg, fg: AppColors.inkSoft),
          ]),
          const SizedBox(height: 10),
          Text(d.title, style: t.headlineSmall),
          const SizedBox(height: 6),
          Row(children: [
            PriceText(d.price, size: 24),
            const Spacer(),
            Text('${d.district}, ${d.city}', style: const TextStyle(color: AppColors.muted)),
          ]),
          if (d.isGift && (d.giftRequestCount ?? 0) > 0) ...[
            const SizedBox(height: 4),
            Text(l.giftRequestCount(d.giftRequestCount!), style: const TextStyle(color: AppColors.giftText, fontWeight: FontWeight.w700)),
          ],
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 3.2,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            children: [
              _Fact(l.factAge, formatAge(l, d.ageMinMonths, d.ageMaxMonths), AppColors.pastels[0]),
              _Fact(l.factSize, d.size ?? '—', AppColors.pastels[1]),
              _Fact(l.factGender, genderLabel(l, d.gender), AppColors.pastels[2]),
              _Fact(l.factCondition, conditionLabel(l, d.condition), AppColors.pastels[3]),
            ],
          ),
          const SizedBox(height: 16),
          Text(d.description, style: t.bodyLarge),
          const SizedBox(height: 10),
          Row(children: [
            const Icon(Icons.local_shipping_outlined, size: 18, color: AppColors.muted),
            const SizedBox(width: 6),
            Text(deliveryLabel(l, d.delivery), style: const TextStyle(color: AppColors.muted)),
            const Spacer(),
            Text(l.viewsCount(d.viewCount), style: const TextStyle(color: AppColors.muted, fontSize: 12)),
          ]),
          const SizedBox(height: 16),
          _SellerCard(d.seller),
          if (d.isOwner && d.boostedUntil != null && d.boostedUntil!.isAfter(DateTime.now())) ...[
            const SizedBox(height: 12),
            Text(l.boostedUntil(DateFormat('d MMMM HH:mm', 'tr').format(d.boostedUntil!)),
                style: const TextStyle(color: AppColors.warnFg, fontWeight: FontWeight.w700)),
          ],
          if (!d.isOwner) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.warnBg, borderRadius: BorderRadius.circular(14)),
              child: Text(l.safetyTip, style: const TextStyle(color: AppColors.warnFg, fontSize: 13)),
            ),
          ],
        ]),
      ),
    ]);
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value, this.color);
  final String label, value;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(14)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.inkSoft)),
          Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
        ]),
      );
}

class _SellerCard extends StatelessWidget {
  const _SellerCard(this.s);
  final SellerSummary s;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(children: [
        Avatar(name: s.name, url: s.avatarUrl, size: 46),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(child: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w800))),
              if (s.phoneVerified) ...[
                const SizedBox(width: 4),
                Icon(Icons.verified_rounded, size: 16, color: AppColors.giftText, semanticLabel: l.verified),
              ],
            ]),
            Text(
              s.rating == null ? l.noRatingYet : l.ratingLine(s.rating!.toStringAsFixed(1).replaceAll('.', ','), s.reviewCount),
              style: const TextStyle(color: AppColors.muted, fontSize: 13),
            ),
            Text(l.memberSince(s.memberSince.year.toString()), style: const TextStyle(color: AppColors.muted, fontSize: 12)),
          ]),
        ),
      ]),
    );
  }
}

class _ActionBar extends ConsumerWidget {
  const _ActionBar(this.d);
  final ListingDetail d;

  Future<void> _openChat(BuildContext context, WidgetRef ref) async {
    if (!requirePhone(context, ref)) return;
    try {
      final conv = await ref.read(apiProvider).post<Json>('/conversations', {'listingId': d.id});
      if (context.mounted) context.push('/chat/${conv['id']}');
    } catch (e) {
      if (context.mounted) context.toastError(e);
    }
  }

  Future<void> _requestGift(BuildContext context, WidgetRef ref) async {
    if (!requirePhone(context, ref)) return;
    final note = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _GiftRequestSheet(),
    );
    if (note == null || !context.mounted) return;
    try {
      await ref.read(apiProvider).post<Json>('/listings/${d.id}/gift-requests', {'note': note});
      ref.invalidate(listingDetailProvider(d.id));
      if (context.mounted) context.toast(context.l.requestSent);
    } catch (e) {
      if (context.mounted) context.toastError(e);
    }
  }

  Future<void> _setStatus(BuildContext context, WidgetRef ref, String status) async {
    try {
      await ref.read(apiProvider).post<Json>('/listings/${d.id}/status', {'status': status});
      ref.invalidate(listingDetailProvider(d.id));
      ref.invalidate(myListingsProvider);
    } catch (e) {
      if (context.mounted) context.toastError(e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final List<Widget> buttons;
    if (d.isOwner) {
      buttons = [
        if (d.isGift)
          Expanded(child: OutlinedButton(onPressed: () => context.push('/listing/${d.id}/requests'), child: Text(l.manageRequests))),
        if (d.status == 'ACTIVE')
          Expanded(
            child: FilledButton.icon(
              onPressed: () => context.push('/listing/${d.id}/boost'),
              icon: const Icon(Icons.star_rounded),
              label: Text(l.boostListing),
            ),
          ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert_rounded),
          onSelected: (s) => _setStatus(context, ref, s),
          itemBuilder: (_) => [
            PopupMenuItem(value: d.isGift ? 'GIVEN' : 'SOLD', child: Text(d.isGift ? l.markGiven : l.markSold)),
            PopupMenuItem(value: 'REMOVED', child: Text(l.removeListing)),
          ],
        ),
      ];
    } else {
      final available = d.status == 'ACTIVE';
      final myReq = d.myGiftRequestStatus;
      buttons = [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _openChat(context, ref),
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            label: Text(l.message),
          ),
        ),
        Expanded(
          flex: 2,
          child: d.isGift
              ? FilledButton(
                  onPressed: available && myReq == null ? () => _requestGift(context, ref) : null,
                  child: Text(switch (myReq) {
                    'PENDING' => l.requestSent,
                    'ACCEPTED' => l.requestAccepted,
                    'DECLINED' => l.requestDeclined,
                    _ => l.iWantIt,
                  }),
                )
              : FilledButton(
                  onPressed: available ? () => requireAuth(context, ref) ? context.push('/checkout/${d.id}') : null : null,
                  child: Text(l.buyNow),
                ),
        ),
      ];
    }
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        decoration: const BoxDecoration(color: AppColors.surface, border: Border(top: BorderSide(color: AppColors.line))),
        child: Row(spacing: 10, children: buttons),
      ),
    );
  }
}

class _GiftRequestSheet extends StatefulWidget {
  const _GiftRequestSheet();

  @override
  State<_GiftRequestSheet> createState() => _GiftRequestSheetState();
}

class _GiftRequestSheetState extends State<_GiftRequestSheet> {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(l.giftRequestTitle, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        TextField(
          controller: _note,
          autofocus: true,
          maxLength: 300,
          minLines: 3,
          maxLines: 5,
          decoration: InputDecoration(hintText: l.giftRequestHint),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: _note.text.trim().length < 2 ? null : () => Navigator.pop(context, _note.text.trim()),
          child: Text(l.send),
        ),
      ]),
    );
  }
}
