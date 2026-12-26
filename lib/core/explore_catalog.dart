import 'package:material_ui/material_ui.dart';

import '../models/recipe.dart';

/// Jenis shortcut kategori lingkaran di Explore Page.
enum ExploreShortcutType {
  readyFromPantry,
  quickUnder20,
  budgetKos,
  weeklyFavorite,
}

/// Metadata visual untuk shortcut kategori lingkaran di Explore Page.
class ExploreShortcut {
  const ExploreShortcut({
    required this.type,
    required this.label,
    required this.fallbackColor,
    required this.icon,
    this.imageUrl,
  });

  final ExploreShortcutType type;
  final String label;
  final Color fallbackColor;
  final IconData icon;
  final String? imageUrl;
}

/// Metadata filter, urutan section, dan tampilan fallback untuk katalog resep live.
class ExploreCatalog {
  ExploreCatalog._();

  static const favoriteTag = 'Favorit Saya';

  static const filterTags = <String>[
    'Makanan Diet',
    'Menu Kentang',
    'Menu Wortel',
    'Snack',
    'Tinggi Protein',
    'Olahan Nasi',
    'Rendah Kalori',
    favoriteTag,
  ];

  static const shortcuts = <ExploreShortcut>[
    ExploreShortcut(
      type: ExploreShortcutType.readyFromPantry,
      label: 'Siap Masak dari\nBahanmu',
      fallbackColor: Color(0xFFB5651D),
      icon: Icons.kitchen_rounded,
      imageUrl:
          'https://images.unsplash.com/photo-1604908176997-125f25cc6f3d?auto=format&fit=crop&w=260&q=75',
    ),
    ExploreShortcut(
      type: ExploreShortcutType.quickUnder20,
      label: 'Cepat & Praktis\n(< 20 Menit)',
      fallbackColor: Color(0xFF9E2A2B),
      icon: Icons.timer_rounded,
      imageUrl:
          'https://images.unsplash.com/photo-1512058564366-18510be2db19?auto=format&fit=crop&w=260&q=75',
    ),
    ExploreShortcut(
      type: ExploreShortcutType.budgetKos,
      label: 'Menu Hemat\nAnak Kos',
      fallbackColor: Color(0xFF7F4F24),
      icon: Icons.savings_rounded,
      imageUrl:
          'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?auto=format&fit=crop&w=260&q=75',
    ),
    ExploreShortcut(
      type: ExploreShortcutType.weeklyFavorite,
      label: 'Favorit Minggu\nIni!',
      fallbackColor: Color(0xFFC8553D),
      icon: Icons.star_rounded,
      imageUrl:
          'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?auto=format&fit=crop&w=260&q=75',
    ),
  ];

  static const sectionOrder = <String>[
    'Cobain Bikin Snack Ini!',
    'Tanpa Daging Tapi Ada Protein!',
    'Menu Hemat & Praktis Harian',
    'Olahan Nasi & Mie',
    'Sayur & Kuah Segar',
    'Menu Utama Harian',
  ];

  static Color fallbackColorForCategory(String? category) {
    switch (category) {
      case 'Cobain Bikin Snack Ini!':
        return const Color(0xFF8C4A27);
      case 'Tanpa Daging Tapi Ada Protein!':
        return const Color(0xFF7B3F1D);
      case 'Menu Hemat & Praktis Harian':
        return const Color(0xFF5D7B4D);
      case 'Olahan Nasi & Mie':
        return const Color(0xFFB5651D);
      case 'Sayur & Kuah Segar':
        return const Color(0xFF4F7942);
      case 'Menu Utama Harian':
        return const Color(0xFF9E2A2B);
      default:
        return const Color(0xFF600008);
    }
  }

  static IconData iconForCategory(String? category) {
    switch (category) {
      case 'Cobain Bikin Snack Ini!':
        return Icons.bakery_dining_rounded;
      case 'Tanpa Daging Tapi Ada Protein!':
        return Icons.set_meal_rounded;
      case 'Menu Hemat & Praktis Harian':
        return Icons.eco_rounded;
      case 'Olahan Nasi & Mie':
        return Icons.rice_bowl_rounded;
      case 'Sayur & Kuah Segar':
        return Icons.soup_kitchen_rounded;
      case 'Menu Utama Harian':
        return Icons.dinner_dining_rounded;
      default:
        return Icons.restaurant_menu_rounded;
    }
  }

  static bool matchesShortcut(
    Recipe recipe,
    ExploreShortcutType type, {
    required int? matchPercent,
    required bool isFavorite,
  }) {
    switch (type) {
      case ExploreShortcutType.readyFromPantry:
        return matchPercent != null && matchPercent >= 50;
      case ExploreShortcutType.quickUnder20:
        return (recipe.cookTime ?? 999) <= 20;
      case ExploreShortcutType.budgetKos:
        return recipe.tags.contains('Menu Hemat Anak Kos');
      case ExploreShortcutType.weeklyFavorite:
        return isFavorite || recipe.tags.contains('Favorit');
    }
  }
}
