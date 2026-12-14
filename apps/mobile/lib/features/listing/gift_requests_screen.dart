import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/api.dart';
import '../../core/data.dart';
import '../../core/models.dart';
import '../../widgets/common.dart';

class GiftRequestsScreen extends ConsumerWidget {
  const GiftRequestsScreen({super.key, required this.listingId});
  final String listingId;

  Future<void> _act(BuildContext context, WidgetRef ref, GiftRequest r, bool accept) async {
    try {
      final res = await ref.read(apiProvider).post<Json?>('/gift-requests/${r.id}/${accept ? 'accept' : 'decline'}');
      ref
        ..invalidate(giftRequestsProvider(listingId))
        ..invalidate(listingDetailProvider(listingId))
        ..invalidate(conversationsProvider);
      final convId = res?['conversationId'] as String?;
      if (accept && convId != null && context.mounted) context.push('/chat/$convId');
    } catch (e) {
      if (context.mounted) context.toastError(e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final requests = ref.watch(giftRequestsProvider(listingId));
    return Scaffold(
      appBar: AppBar(title: Text(l.giftRequestsTitle)),
      body: AsyncView(
        value: requests,
        onRetry: () => ref.invalidate(giftRequestsProvider(listingId)),
        data: (list) => list.isEmpty
            ? EmptyView(l.noRequestsYet, icon: Icons.card_giftcard_rounded)
            : ListView(padding: const EdgeInsets.all(16), children: [
                Text(l.giftRequestsHelp, style: const TextStyle(color: AppColors.muted)),
                const SizedBox(height: 12),
                for (final r in list)
                  Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Avatar(name: r.requesterName ?? '?', size: 38),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Row(children: [
                                Flexible(child: Text(r.requesterName ?? '', style: const TextStyle(fontWeight: FontWeight.w800))),
                                if (r.requesterVerified) ...[
                                  const SizedBox(width: 4),
                                  Icon(Icons.verified_rounded, size: 15, color: AppColors.giftText, semanticLabel: l.verified),
                                ],
                              ]),
                              Text(
                                [
                                  if (r.requesterDistrict != null) r.requesterDistrict!,
                                  r.requesterRating == null ? l.noRatingYet : '★ ${r.requesterRating!.toStringAsFixed(1)}',
                                ].join(' · '),
                                style: const TextStyle(color: AppColors.muted, fontSize: 12),
                              ),
                            ]),
                          ),
                          _StatusPill(r.status),
                        ]),
                        const SizedBox(height: 10),
                        Text(r.note),
                        if (r.status == 'PENDING') ...[
                          const SizedBox(height: 12),
                          Row(spacing: 10, children: [
                            Expanded(child: OutlinedButton(onPressed: () => _act(context, ref, r, false), child: Text(l.decline))),
                            Expanded(
                              flex: 2,
                              child: FilledButton(onPressed: () => _act(context, ref, r, true), child: Text(l.chooseThisPerson)),
                            ),
                          ]),
                        ],
                      ]),
                    ),
                  ),
              ]),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill(this.status);
  final String status;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return switch (status) {
      'ACCEPTED' => Pill(l.statusAccepted, bg: AppColors.giftBg, fg: AppColors.giftFg),
      'DECLINED' => Pill(l.statusDeclined, bg: AppColors.line, fg: AppColors.inkSoft),
      _ => Pill(l.statusPending, bg: AppColors.warnBg, fg: AppColors.warnFg),
    };
  }
}
