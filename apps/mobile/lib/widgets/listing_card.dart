import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../core/format.dart';
import '../core/models.dart';
import 'common.dart';

class ListingCardView extends StatelessWidget {
  const ListingCardView(this.item, {super.key});
  final ListingCard item;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final status = statusPill(context, item.status);
    return Semantics(
      button: true,
      label: item.title,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => context.push('/listing/${item.id}'),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.line),
          ),
          padding: const EdgeInsets.all(6),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            AspectRatio(
              aspectRatio: 1,
              child: Stack(fit: StackFit.expand, children: [
                Photo(item.photoUrl, seed: item.id.hashCode, radius: 15),
                Positioned(
                  left: 6,
                  top: 6,
                  child: Wrap(spacing: 4, children: [
                    if (item.isGift) Pill.gift(context),
                    if (item.isBoosted) Pill.boosted(context),
                    ?status,
                  ]),
                ),
                if (item.isFavorite)
                  const Positioned(right: 8, top: 8, child: Icon(Icons.favorite_rounded, color: AppColors.primary, size: 20)),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 8, 6, 4),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
                const SizedBox(height: 2),
                Text(
                  [formatAge(l, item.ageMinMonths, item.ageMaxMonths), if (item.size != null) item.size!].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
                const SizedBox(height: 4),
                Row(children: [
                  Expanded(child: PriceText(item.price)),
                  Flexible(
                    child: Text(
                      item.distanceKm != null ? formatDistance(l, item.distanceKm!) : item.district,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                  ),
                ]),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

/// İki sütunlu ilan ızgarası (sliver).
class ListingGrid extends StatelessWidget {
  const ListingGrid(this.items, {super.key});
  final List<ListingCard> items;

  @override
  Widget build(BuildContext context) => SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        sliver: SliverGrid.builder(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 240,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: .68,
          ),
          itemCount: items.length,
          itemBuilder: (_, i) => ListingCardView(items[i]),
        ),
      );
}
