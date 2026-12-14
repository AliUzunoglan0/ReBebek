import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/auth.dart';
import '../core/data.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/phone_screen.dart';
import '../features/boost/boost_screen.dart';
import '../features/chat/chat_screen.dart';
import '../features/chat/conversations_screen.dart';
import '../features/checkout/checkout_screen.dart';
import '../features/home/home_screen.dart';
import '../features/listing/gift_requests_screen.dart';
import '../features/listing/listing_screen.dart';
import '../features/orders/orders_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/search/search_screen.dart';
import '../features/sell/sell_screen.dart';
import '../widgets/common.dart';
import 'theme.dart';

/// Giriş gerektiren yollar; oturum yoksa /login'e yönlendirilir.
const _protected = ['/sell', '/messages', '/chat', '/checkout', '/orders', '/favorites', '/verify-phone', '/listing/*/boost', '/listing/*/requests'];

bool _needsAuth(String path) => _protected.any((p) {
      if (!p.contains('*')) return path == p || path.startsWith('$p/');
      final re = RegExp('^${p.replaceAll('*', '[^/]+')}\$');
      return re.hasMatch(path);
    });

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(authProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      if (auth.status == AuthStatus.unknown) return null;
      if (!auth.signedIn && _needsAuth(state.uri.path)) return '/login';
      return null;
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _Shell(shell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/', builder: (_, _) => const HomeScreen())]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/search', builder: (_, s) => SearchScreen(category: s.uri.queryParameters['category'])),
          ]),
          StatefulShellBranch(routes: [GoRoute(path: '/messages', builder: (_, _) => const ConversationsScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen())]),
        ],
      ),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/verify-phone', builder: (_, _) => const PhoneScreen()),
      GoRoute(path: '/sell', builder: (_, _) => const SellScreen()),
      GoRoute(path: '/favorites', builder: (_, _) => const FavoritesScreen()),
      GoRoute(path: '/listing/:id', builder: (_, s) => ListingScreen(id: s.pathParameters['id']!), routes: [
        GoRoute(path: 'requests', builder: (_, s) => GiftRequestsScreen(listingId: s.pathParameters['id']!)),
        GoRoute(path: 'boost', builder: (_, s) => BoostScreen(listingId: s.pathParameters['id']!)),
      ]),
      GoRoute(path: '/checkout/:id', builder: (_, s) => CheckoutScreen(listingId: s.pathParameters['id']!)),
      GoRoute(path: '/chat/:id', builder: (_, s) => ChatScreen(id: s.pathParameters['id']!)),
      GoRoute(path: '/orders', builder: (_, s) => OrdersScreen(role: s.uri.queryParameters['role'] == 'seller' ? 'seller' : 'buyer')),
      GoRoute(path: '/orders/:id', builder: (_, s) => OrderScreen(id: s.pathParameters['id']!)),
    ],
  );
});

/// Alt gezinme: Keşfet, Ara, [İlan ver], Mesajlar, Profil.
/// Ortadaki düğme bir sekme değil; ilan verme ekranını açar.
class _Shell extends ConsumerWidget {
  const _Shell(this.shell);
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final unread = ref.watch(authProvider).signedIn
        ? (ref.watch(conversationsProvider).value ?? const []).fold<int>(0, (s, c) => s + c.unreadCount)
        : 0;
    final selected = shell.currentIndex < 2 ? shell.currentIndex : shell.currentIndex + 1;
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: (i) {
          if (i == 2) {
            if (requirePhone(context, ref)) context.push('/sell');
            return;
          }
          final branch = i < 2 ? i : i - 1;
          shell.goBranch(branch, initialLocation: branch == shell.currentIndex);
        },
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home_rounded), label: l.navExplore),
          NavigationDestination(icon: const Icon(Icons.search_rounded), label: l.navSearch),
          NavigationDestination(
            icon: Container(
              width: 48,
              height: 34,
              decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(14)),
              child: const Icon(Icons.add_rounded, color: Colors.white),
            ),
            label: l.navSell,
          ),
          NavigationDestination(
            icon: Badge(isLabelVisible: unread > 0, label: Text('$unread'), child: const Icon(Icons.chat_bubble_outline_rounded)),
            selectedIcon: Badge(isLabelVisible: unread > 0, label: Text('$unread'), child: const Icon(Icons.chat_bubble_rounded)),
            label: l.navMessages,
          ),
          NavigationDestination(icon: const Icon(Icons.person_outline_rounded), selectedIcon: const Icon(Icons.person_rounded), label: l.navProfile),
        ],
      ),
    );
  }
}
