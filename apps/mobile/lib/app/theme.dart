import 'package:material_ui/material_ui.dart';

/// Pastel görsel dil. Renk kararları ve kontrast değerleri tasarım tuvalindeki "Pastel" sayfasıyla aynıdır.
abstract final class AppColors {
  static const background = Color(0xFFFFF7FB);
  static const surface = Colors.white;
  static const primary = Color(0xFFC93D6B); // ahududu: eylemler
  static const primaryDark = Color(0xFF8E2450);
  static const primaryTint = Color(0xFFFFE3EE);
  static const price = Color(0xFF7B4FD1); // lila: fiyat
  static const ink = Color(0xFF2B2342);
  static const inkSoft = Color(0xFF4A3F5E);
  static const muted = Color(0xFF6E6585);
  static const line = Color(0xFFF2DDE8);
  static const chipBg = Color(0xFFFBEAF2);
  static const giftBg = Color(0xFFBFEFD9);
  static const giftFg = Color(0xFF0F5C44);
  static const giftText = Color(0xFF0F7A57);
  static const warnBg = Color(0xFFFFF1C7);
  static const warnFg = Color(0xFF7A5200);
  static const star = Color(0xFFFFC94D);

  /// Ürün fotoğrafı yokken kullanılan pastel tonlar.
  static const pastels = [
    Color(0xFFDCEEFF), Color(0xFFFFE9C2), Color(0xFFEBE2FF), Color(0xFFD6F5E8), Color(0xFFFFE3EE),
  ];
}

const _display = 'Baloo2';
const _body = 'Nunito';

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
    onPrimary: Colors.white,
    surface: AppColors.background,
    onSurface: AppColors.ink,
  );
  TextStyle display(double size) =>
      TextStyle(fontFamily: _display, fontWeight: FontWeight.w600, fontSize: size, color: AppColors.ink, height: 1.2);
  final rounded = RoundedRectangleBorder(borderRadius: BorderRadius.circular(20));
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    fontFamily: _body,
    textTheme: TextTheme(
      headlineLarge: display(28),
      headlineMedium: display(24),
      headlineSmall: display(20),
      titleLarge: display(18),
      titleMedium: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.ink),
      bodyLarge: const TextStyle(fontSize: 15, color: AppColors.ink, height: 1.45),
      bodyMedium: const TextStyle(fontSize: 14, color: AppColors.inkSoft, height: 1.45),
      bodySmall: const TextStyle(fontSize: 12, color: AppColors.muted),
      labelLarge: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: display(20),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: rounded,
        textStyle: const TextStyle(fontFamily: _body, fontWeight: FontWeight.w800, fontSize: 16),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.ink,
        minimumSize: const Size(0, 52),
        shape: rounded,
        side: const BorderSide(color: AppColors.ink, width: 1.5),
        textStyle: const TextStyle(fontFamily: _body, fontWeight: FontWeight.w800, fontSize: 15),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        textStyle: const TextStyle(fontFamily: _body, fontWeight: FontWeight.w800),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.line)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.line)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
      labelStyle: const TextStyle(color: AppColors.muted),
      hintStyle: const TextStyle(color: AppColors.muted),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: AppColors.ink,
      labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.ink),
      secondaryLabelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Colors.white),
      side: const BorderSide(color: AppColors.line),
      shape: const StadiumBorder(),
      showCheckmark: false,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22), side: const BorderSide(color: AppColors.line)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: AppColors.primaryTint,
      labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
            fontFamily: _body,
            fontSize: 11,
            fontWeight: s.contains(WidgetState.selected) ? FontWeight.w800 : FontWeight.w600,
            color: s.contains(WidgetState.selected) ? AppColors.primary : AppColors.muted,
          )),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.ink,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}
