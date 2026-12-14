import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/data.dart';
import '../../widgets/category_icon.dart';
import '../../widgets/common.dart';
import '../../widgets/listing_card.dart';

final homeTypeProvider = StateProvider<String?>((ref) => null);

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final type = ref.watch(homeTypeProvider);
    final query = ListingQuery(type: type);
    final page = ref.watch(listingsProvider(query));
    final categories = ref.watch(categoriesProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(listingsProvider(query).future),
          child: CustomScrollView(slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(children: [
                  SvgPicture.asset('assets/brand/logo-wordmark.svg', height: 34, semanticsLabel: l.appName),
                  const Spacer(),
                  IconButton(
                    tooltip: l.favorites,
                    onPressed: () => requireAuth(context, ref) ? context.push('/favorites') : null,
                    icon: const Icon(Icons.favorite_border_rounded),
                  ),
                ]),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Material(
                  color: AppColors.surface,
                  shape: StadiumBorder(side: const BorderSide(color: AppColors.line)),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: () => context.go('/search'),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: Row(children: [
                        const Icon(Icons.search_rounded, color: AppColors.muted),
                        const SizedBox(width: 10),
                        Expanded(child: Text(l.searchHint, style: const TextStyle(color: AppColors.muted))),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 44,
                child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), children: [
                  for (final (value, label) in [(null, l.filterAll), ('SALE', l.filterSale), ('GIFT', l.filterGift)])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(label),
                        selected: type == value,
                        onSelected: (_) => ref.read(homeTypeProvider.notifier).state = value,
                      ),
                    ),
                ]),
              ),
            ),
            SliverToBoxAdapter(
              child: categories.maybeWhen(
                data: (cats) => SizedBox(
                  height: 104,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    itemCount: cats.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (_, i) => _CategoryTile(
                      label: cats[i].name,
                      icon: categoryIcon(cats[i].icon),
                      color: AppColors.pastels[i % AppColors.pastels.length],
                      onTap: () => context.go('/search?category=${cats[i].slug}'),
                    ),
                  ),
                ),
                orElse: () => const SizedBox(height: 8),
              ),
            ),
            ...switch (page) {
              AsyncData(:final value) => [
                  if (value.featured.isNotEmpty) ...[
                    SliverToBoxAdapter(child: SectionTitle(l.featured)),
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 250,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          itemCount: value.featured.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 10),
                          itemBuilder: (_, i) => SizedBox(width: 170, child: ListingCardView(value.featured[i])),
                        ),
                      ),
                    ),
                  ],
                  SliverToBoxAdapter(
                    child: SectionTitle(l.newListings, action: l.seeAll, onAction: () => context.go('/search')),
                  ),
                  if (value.items.isEmpty)
                    SliverToBoxAdapter(child: EmptyView(l.emptyListings))
                  else
                    ListingGrid(value.items),
                ],
              AsyncError(:final error) => [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: ErrorView(error: error, onRetry: () => ref.invalidate(listingsProvider(query))),
                  ),
                ],
              _ => [const SliverFillRemaining(hasScrollBody: false, child: Center(child: CircularProgressIndicator()))],
            },
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ]),
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.label, required this.icon, required this.color, required this.onTap});
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          width: 74,
          child: Column(children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
              child: Icon(icon, color: AppColors.ink, size: 28),
            ),
            const SizedBox(height: 6),
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          ]),
        ),
      );
}
