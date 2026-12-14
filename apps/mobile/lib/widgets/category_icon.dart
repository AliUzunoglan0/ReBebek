import 'package:material_ui/material_ui.dart';

/// Sunucudaki kategori ikon adını Material ikonuna çevirir.
IconData categoryIcon(String? name) => switch (name) {
      'onesie' => Icons.checkroom_rounded,
      'teddy' => Icons.toys_rounded,
      'book' => Icons.auto_stories_rounded,
      'stroller' => Icons.stroller_rounded,
      'crib' => Icons.crib_rounded,
      'bottle' => Icons.local_drink_rounded,
      _ => Icons.category_rounded,
    };
