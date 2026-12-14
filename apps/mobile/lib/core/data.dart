import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api.dart';
import 'auth.dart';
import 'models.dart';

/// Arama/listeleme filtresi. Eşitlik, sağlayıcı önbelleğinin doğru çalışması için gerekli.
class ListingQuery {
  const ListingQuery({this.q, this.type, this.category, this.ageMonths, this.radiusKm, this.sort = 'newest'});
  final String? q, type, category;
  final int? ageMonths;
  final double? radiusKm;
  final String sort;

  Map<String, dynamic> toQuery() =>
      {'q': q, 'type': type, 'category': category, 'ageMonths': ageMonths, 'radiusKm': radiusKm, 'sort': sort};

  ListingQuery copyWith({String? q, String? type, String? category, bool clearType = false, bool clearCategory = false}) =>
      ListingQuery(
        q: q ?? this.q,
        type: clearType ? null : (type ?? this.type),
        category: clearCategory ? null : (category ?? this.category),
        ageMonths: ageMonths,
        radiusKm: radiusKm,
        sort: sort,
      );

  @override
  bool operator ==(Object other) =>
      other is ListingQuery &&
      other.q == q && other.type == type && other.category == category &&
      other.ageMonths == ageMonths && other.radiusKm == radiusKm && other.sort == sort;

  @override
  int get hashCode => Object.hash(q, type, category, ageMonths, radiusKm, sort);
}

final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  final list = await ref.watch(apiProvider).get<List<dynamic>>('/categories');
  return list.map((e) => Category.fromJson(e as Json)).toList();
});

final listingsProvider = FutureProvider.autoDispose.family<ListingPage, ListingQuery>((ref, q) async {
  ref.watch(authProvider.select((a) => a.status)); // giriş durumu değişince favoriler yenilensin
  return ListingPage.fromJson(await ref.watch(apiProvider).get<Json>('/listings', query: {...q.toQuery(), 'limit': 20}));
});

final listingDetailProvider = FutureProvider.autoDispose.family<ListingDetail, String>((ref, id) async {
  ref.watch(authProvider.select((a) => a.status));
  return ListingDetail.fromJson(await ref.watch(apiProvider).get<Json>('/listings/$id'));
});

final myListingsProvider = FutureProvider.autoDispose<List<ListingCard>>((ref) async {
  final list = await ref.watch(apiProvider).get<List<dynamic>>('/me/listings');
  return list.map((e) => ListingCard.fromJson(e as Json)).toList();
});

final favoritesProvider = FutureProvider.autoDispose<List<ListingCard>>((ref) async {
  final list = await ref.watch(apiProvider).get<List<dynamic>>('/me/favorites');
  return list.map((e) => ListingCard.fromJson(e as Json)).toList();
});

final conversationsProvider = FutureProvider.autoDispose<List<Conversation>>((ref) async {
  final list = await ref.watch(apiProvider).get<List<dynamic>>('/conversations');
  return list.map((e) => Conversation.fromJson(e as Json)).toList();
});

final giftRequestsProvider = FutureProvider.autoDispose.family<List<GiftRequest>, String>((ref, listingId) async {
  final list = await ref.watch(apiProvider).get<List<dynamic>>('/listings/$listingId/gift-requests');
  return list.map((e) => GiftRequest.fromJson(e as Json)).toList();
});

final ordersProvider = FutureProvider.autoDispose.family<List<Order>, String>((ref, role) async {
  final list = await ref.watch(apiProvider).get<List<dynamic>>('/orders', query: {'role': role});
  return list.map((e) => Order.fromJson(e as Json)).toList();
});

final orderProvider = FutureProvider.autoDispose.family<Order, String>((ref, id) async {
  return Order.fromJson(await ref.watch(apiProvider).get<Json>('/orders/$id'));
});

final boostPackagesProvider = FutureProvider<List<BoostPackage>>((ref) async {
  final list = await ref.watch(apiProvider).get<List<dynamic>>('/boost-packages');
  return list.map((e) => BoostPackage.fromJson(e as Json)).toList();
});
