import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/auth.dart';
import '../../core/data.dart';
import '../../widgets/common.dart';
import '../../widgets/listing_card.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  int _tab = 0;

  Future<void> _deleteAccount() async {
    final l = context.l;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: Text(l.deleteAccountConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
          TextButton(onPressed: () => Navigator.pop(c, true), child: Text(l.deleteAccount)),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(authProvider.notifier).deleteAccount();
    } catch (e) {
      if (mounted) context.toastError(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final me = ref.watch(authProvider).me;
    if (me == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l.profileTitle)),
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            EmptyView(l.loginSubtitle, icon: Icons.person_rounded),
            FilledButton(onPressed: () => context.push('/login'), child: Text(l.login)),
          ]),
        ),
      );
    }
    final listings = ref.watch(myListingsProvider);
    const tabs = [{'ACTIVE'}, {'RESERVED'}, {'SOLD', 'GIVEN', 'REMOVED'}];

    return Scaffold(
      appBar: AppBar(title: Text(l.profileTitle)),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(myListingsProvider.future),
        child: CustomScrollView(slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(children: [
                Avatar(name: me.name, url: me.avatarUrl, size: 64),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(me.name, style: Theme.of(context).textTheme.titleLarge),
                    Text(me.email, style: const TextStyle(color: AppColors.muted)),
                    const SizedBox(height: 4),
                    me.phoneVerified
                        ? Pill(l.verified, bg: AppColors.giftBg, fg: AppColors.giftFg, icon: Icons.verified_rounded)
                        : InkWell(
                            onTap: () => context.push('/verify-phone'),
                            child: Pill(l.phoneTitle, bg: AppColors.warnBg, fg: AppColors.warnFg, icon: Icons.phone_iphone_rounded),
                          ),
                  ]),
                ),
              ]),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(children: [
                for (final (icon, label, path) in [
                  (Icons.favorite_rounded, l.favorites, '/favorites'),
                  (Icons.shopping_bag_rounded, l.myOrders, '/orders?role=buyer'),
                  (Icons.storefront_rounded, l.mySales, '/orders?role=seller'),
                ])
                  ListTile(
                    leading: Icon(icon, color: AppColors.primary),
                    title: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push(path),
                  ),
              ]),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: SegmentedButton<int>(
                segments: [
                  ButtonSegment(value: 0, label: Text(l.tabActive)),
                  ButtonSegment(value: 1, label: Text(l.tabReserved)),
                  ButtonSegment(value: 2, label: Text(l.tabClosed)),
                ],
                selected: {_tab},
                onSelectionChanged: (s) => setState(() => _tab = s.first),
              ),
            ),
          ),
          ...switch (listings) {
            AsyncData(:final value) when value.where((x) => tabs[_tab].contains(x.status)).isEmpty => [
                SliverToBoxAdapter(child: EmptyView(l.emptyListings)),
              ],
            AsyncData(:final value) => [ListingGrid(value.where((x) => tabs[_tab].contains(x.status)).toList())],
            AsyncError(:final error) => [
                SliverToBoxAdapter(child: ErrorView(error: error, onRetry: () => ref.invalidate(myListingsProvider))),
              ],
            _ => [const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator()))],
          },
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 24, 8, 32),
              child: Column(children: [
                ListTile(
                  leading: const Icon(Icons.logout_rounded),
                  title: Text(l.logout),
                  onTap: () => ref.read(authProvider.notifier).logout(),
                ),
                ListTile(
                  leading: const Icon(Icons.delete_outline_rounded, color: AppColors.primaryDark),
                  title: Text(l.deleteAccount, style: const TextStyle(color: AppColors.primaryDark)),
                  onTap: _deleteAccount,
                ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.favorites)),
      body: AsyncView(
        value: ref.watch(favoritesProvider),
        onRetry: () => ref.invalidate(favoritesProvider),
        data: (items) => items.isEmpty
            ? EmptyView(l.emptyListings, icon: Icons.favorite_border_rounded)
            : CustomScrollView(slivers: [const SliverToBoxAdapter(child: SizedBox(height: 12)), ListingGrid(items)]),
      ),
    );
  }
}
