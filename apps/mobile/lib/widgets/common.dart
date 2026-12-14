import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../core/auth.dart';
import '../core/format.dart';
import '../l10n/app_localizations.dart';

extension L10nX on BuildContext {
  AppLocalizations get l => AppLocalizations.of(this);

  void toast(String text) => ScaffoldMessenger.of(this)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  void toastError(Object error) => toast(errorText(l, error));
}

/// Giriş gerektiren eylemden önce çağrılır; oturum yoksa giriş ekranına yollar.
bool requireAuth(BuildContext context, WidgetRef ref) {
  if (ref.read(authProvider).signedIn) return true;
  context.toast(context.l.loginRequired);
  context.push('/login');
  return false;
}

/// İlan vermek / mesajlaşmak için doğrulanmış telefon gerekir.
bool requirePhone(BuildContext context, WidgetRef ref) {
  if (!requireAuth(context, ref)) return false;
  if (ref.read(authProvider).me?.phoneVerified ?? false) return true;
  context.push('/verify-phone');
  return false;
}

/// AsyncValue için tek tip yükleniyor / hata / veri görünümü.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({super.key, required this.value, required this.data, this.onRetry});
  final AsyncValue<T> value;
  final Widget Function(T) data;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => switch (value) {
        AsyncData(:final value) => data(value),
        AsyncError(:final error) => ErrorView(error: error, onRetry: onRetry),
        _ => const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator())),
      };
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, this.onRetry});
  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.cloud_off_rounded, size: 40, color: AppColors.muted),
            const SizedBox(height: 12),
            Text(errorText(context.l, error), textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: 12),
              OutlinedButton(onPressed: onRetry, child: Text(context.l.retry)),
            ],
          ]),
        ),
      );
}

class EmptyView extends StatelessWidget {
  const EmptyView(this.text, {super.key, this.icon = Icons.child_friendly_rounded});
  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(color: AppColors.primaryTint, shape: BoxShape.circle),
              child: Icon(icon, size: 36, color: AppColors.primary),
            ),
            const SizedBox(height: 14),
            Text(text, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
          ]),
        ),
      );
}

/// Ağdan fotoğraf; yüklenirken ve yoksa pastel bir zemin gösterir.
class Photo extends StatelessWidget {
  const Photo(this.url, {super.key, this.seed = 0, this.radius = 18, this.fit = BoxFit.cover});
  final String? url;
  final int seed;
  final double radius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final bg = AppColors.pastels[seed.abs() % AppColors.pastels.length];
    final placeholder = Container(
      color: bg,
      alignment: Alignment.center,
      child: const Icon(Icons.child_care_rounded, color: Colors.white, size: 36),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: url == null
          ? placeholder
          : CachedNetworkImage(
              imageUrl: url!,
              fit: fit,
              placeholder: (_, _) => placeholder,
              errorWidget: (_, _, _) => placeholder,
            ),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, required this.bg, required this.fg, this.icon});
  final String text;
  final Color bg, fg;
  final IconData? icon;

  factory Pill.gift(BuildContext context) =>
      Pill(context.l.giftBadge, bg: AppColors.giftBg, fg: AppColors.giftFg, icon: Icons.card_giftcard_rounded);
  factory Pill.boosted(BuildContext context) =>
      Pill(context.l.boostedBadge, bg: AppColors.warnBg, fg: AppColors.warnFg, icon: Icons.star_rounded);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: 13, color: fg), const SizedBox(width: 3)],
          Text(text, style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w800)),
        ]),
      );
}

/// Durum rozetleri (rezerve, satıldı...). Aktif ilanda bir şey göstermez.
Widget? statusPill(BuildContext context, String status) {
  final l = context.l;
  return switch (status) {
    'RESERVED' => Pill(l.reservedBadge, bg: AppColors.warnBg, fg: AppColors.warnFg),
    'SOLD' => Pill(l.soldBadge, bg: AppColors.line, fg: AppColors.inkSoft),
    'GIVEN' => Pill(l.givenBadge, bg: AppColors.giftBg, fg: AppColors.giftFg),
    _ => null,
  };
}

class PriceText extends StatelessWidget {
  const PriceText(this.kurus, {super.key, this.size = 16});
  final int? kurus;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (kurus == null) {
      return Text(context.l.giftBadge,
          style: TextStyle(color: AppColors.giftText, fontWeight: FontWeight.w800, fontSize: size, fontFamily: 'Baloo2'));
    }
    return Text(context.l.price(formatMoney(kurus!)),
        style: TextStyle(color: AppColors.price, fontWeight: FontWeight.w700, fontSize: size, fontFamily: 'Baloo2'));
  }
}

class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.name, this.url, this.size = 40});
  final String name;
  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final initials = name.trim().split(RegExp(r'\s+')).take(2).map((p) => p.isEmpty ? '' : p[0].toUpperCase()).join();
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: AppColors.pastels[name.hashCode.abs() % AppColors.pastels.length],
      foregroundImage: url == null ? null : CachedNetworkImageProvider(url!),
      child: Text(initials, style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800, fontSize: size * .36)),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.action, this.onAction});
  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 18, 8, 8),
        child: Row(children: [
          Expanded(child: Text(text, style: Theme.of(context).textTheme.titleMedium)),
          if (action != null) TextButton(onPressed: onAction, child: Text(action!)),
        ]),
      );
}
