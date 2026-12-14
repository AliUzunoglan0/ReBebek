import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/data.dart';
import '../../widgets/common.dart';
import '../../widgets/listing_card.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.category});
  final String? category;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _text = TextEditingController();
  late ListingQuery _query = ListingQuery(category: widget.category);

  @override
  void didUpdateWidget(SearchScreen old) {
    super.didUpdateWidget(old);
    if (old.category != widget.category) {
      _query = _query.copyWith(category: widget.category, clearCategory: widget.category == null);
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit(String v) => setState(() => _query = ListingQuery(
        q: v.trim().isEmpty ? null : v.trim(),
        type: _query.type,
        category: _query.category,
      ));

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final page = ref.watch(listingsProvider(_query));
    final categories = ref.watch(categoriesProvider).value ?? const [];

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _text,
                textInputAction: TextInputAction.search,
                onSubmitted: _submit,
                decoration: InputDecoration(
                  hintText: l.searchHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: IconButton(
                    tooltip: l.cancel,
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      _text.clear();
                      _submit('');
                    },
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
                      selected: _query.type == value,
                      onSelected: (_) => setState(() => _query = _query.copyWith(type: value, clearType: value == null)),
                    ),
                  ),
                for (final c in categories)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(c.name),
                      selected: _query.category == c.slug,
                      onSelected: (on) => setState(() =>
                          _query = on ? _query.copyWith(category: c.slug) : _query.copyWith(clearCategory: true)),
                    ),
                  ),
              ]),
            ),
          ),
          ...switch (page) {
            AsyncData(:final value) when value.items.isEmpty => [SliverToBoxAdapter(child: EmptyView(l.emptyListings))],
            AsyncData(:final value) => [
                const SliverToBoxAdapter(child: SizedBox(height: 8)),
                ListingGrid([...value.featured, ...value.items]),
              ],
            AsyncError(:final error) => [
                SliverToBoxAdapter(child: ErrorView(error: error, onRetry: () => ref.invalidate(listingsProvider(_query)))),
              ],
            _ => [const SliverToBoxAdapter(child: Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator())))],
          },
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ]),
      ),
      backgroundColor: AppColors.background,
    );
  }
}
