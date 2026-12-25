import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../data/dummy_explore_data.dart';
import '../data/dummy_home_data.dart';
import '../data/dummy_ingredients_data.dart';
import '../data/dummy_meal_plan_data.dart';
import 'recipe.dart';

/// Data resep terpadu untuk tampilan Detail Resep & penjadwalan lintas tab.
/// Dapat dibentuk dari model Supabase [Recipe] maupun dari data dummy UI.
class RecipeDetailData {
  const RecipeDetailData({
    required this.id,
    required this.title,
    required this.description,
    required this.cookTimeMinutes,
    required this.servings,
    required this.ingredients,
    required this.steps,
    required this.fallbackColor,
    required this.icon,
    this.imageUrl,
    this.tags = const [],
    this.category,
  });

  final String id;
  final String title;
  final String description;
  final int cookTimeMinutes;
  final int servings;
  final List<String> ingredients;
  final List<String> steps;
  final Color fallbackColor;
  final IconData icon;
  final String? imageUrl;
  final List<String> tags;
  final String? category;

  factory RecipeDetailData.fromRecipe(Recipe recipe) {
    return RecipeDetailData(
      id: recipe.id,
      title: recipe.title,
      description: recipe.description ?? 'Resep masakan rumahan praktis.',
      cookTimeMinutes: recipe.cookTime ?? 20,
      servings: recipe.servings ?? 2,
      ingredients: recipe.ingredients.map((i) => i.name).toList(),
      steps: recipe.steps,
      fallbackColor: AppColors.primary,
      icon: Icons.restaurant_menu_rounded,
      imageUrl: recipe.imageUrl,
      tags: recipe.tags,
      category: recipe.category,
    );
  }

  factory RecipeDetailData.fromExplore(
    ExploreRecipeItem item, {
    List<String>? steps,
  }) {
    return RecipeDetailData(
      id: item.id,
      title: item.title,
      description: item.description,
      cookTimeMinutes: item.cookTimeMinutes,
      servings: item.servings,
      ingredients: item.ingredientsPreview,
      steps: steps ?? _defaultStepsForExplore(item.id),
      fallbackColor: item.fallbackColor,
      icon: item.icon,
      imageUrl: item.imageUrl,
      tags: item.tags,
      category: item.sectionTitle,
    );
  }

  factory RecipeDetailData.fromHomeHero(HomeHeroRecipe item, int index) {
    final parsedIngredients = item.mainIngredients
        .split(RegExp(r',|\bdan\b'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    return RecipeDetailData(
      id: 'home-hero-$index',
      title: item.title,
      description:
          'Rekomendasi menu pilihan untuk ${item.suitableFor.toLowerCase()}. Estimasi: ${item.caloriesText}.',
      cookTimeMinutes: index == 0 ? 15 : 25,
      servings: 2,
      ingredients: parsedIngredients,
      steps: _defaultStepsForHero(item.title),
      fallbackColor: item.accentColor,
      icon: item.icon,
      imageUrl: item.imageUrl,
      category: 'Rekomendasi Hari Ini',
    );
  }

  factory RecipeDetailData.fromHomeFeatured(HomeFeaturedRecipe item) {
    return RecipeDetailData(
      id: 'home-featured',
      title: item.title,
      description: '${item.description} ${item.highlightNote}',
      cookTimeMinutes: 25,
      servings: 3,
      ingredients: const [
        'daging sapi',
        'bawang putih',
        'tepung tapioka',
        'daun bawang',
        'merica',
        'garam',
        'air',
      ],
      steps: const [
        'Haluskan daging bersama bawang putih, garam, merica, dan sedikit es batu.',
        'Campur dengan tepung tapioka hingga kalis lalu bentuk bulatan bakso.',
        'Rebus bulatan bakso di air panas sampai mengapung dan matang.',
        'Sajikan dalam kuah kaldu hangat dengan taburan daun bawang.',
      ],
      fallbackColor: item.accentColor,
      icon: item.icon,
      imageUrl: item.imageUrl,
      category: 'Sorotan Hari Ini',
    );
  }

  factory RecipeDetailData.fromCookable(DummyCookableRecipe item) {
    return RecipeDetailData(
      id: item.id,
      title: item.title,
      description: item.description,
      cookTimeMinutes: item.cookTimeMinutes,
      servings: 2,
      ingredients: item.requiredIngredients,
      steps: _defaultStepsForHero(item.title),
      fallbackColor: item.fallbackColor,
      icon: item.icon,
      imageUrl: item.imageUrl,
      category: 'Yang Anda Bisa Buat',
    );
  }

  factory RecipeDetailData.fromMealPlanOption(MealPlanRecipeOption item) {
    return RecipeDetailData(
      id: item.id,
      title: item.title,
      description: 'Menu pilihan terjadwal untuk makan harian yang praktis.',
      cookTimeMinutes: item.cookTimeMinutes,
      servings: 2,
      ingredients: _defaultIngredientsForMealPlan(item.id),
      steps: _defaultStepsForHero(item.title),
      fallbackColor: item.fallbackColor,
      icon: item.icon,
      imageUrl: item.imageUrl,
      category: 'Menu Terjadwal',
    );
  }

  static List<String> _defaultIngredientsForMealPlan(String id) {
    switch (id) {
      case 'mp-r1':
        return const [
          'nasi',
          'telur',
          'bawang merah',
          'bawang putih',
          'kecap manis',
          'garam',
          'minyak goreng',
        ];
      case 'mp-r2':
        return const ['ayam', 'bawang putih', 'tomat', 'wortel', 'garam'];
      case 'mp-r3':
        return const [
          'ayam',
          'soun',
          'kol',
          'telur',
          'kunyit',
          'serai',
          'daun jeruk',
        ];
      case 'mp-r4':
        return const [
          'tempe',
          'bawang merah',
          'bawang putih',
          'kecap manis',
          'garam',
        ];
      case 'mp-r5':
        return const ['telur', 'wortel', 'daun bawang', 'keju', 'garam'];
      case 'mp-r6':
        return const [
          'kentang',
          'wortel',
          'bawang putih',
          'daun bawang',
          'seledri',
          'garam',
          'air',
        ];
      default:
        return const ['garam', 'bawang putih', 'air'];
    }
  }

  static List<String> _defaultStepsForExplore(String id) {
    switch (id) {
      case 'exp-1':
        return const [
          'Campur bubuk agar-agar, gula pasir, dan coklat bubuk di panci.',
          'Tuang susu cair perlahan sambil diaduk agar tidak menggumpal.',
          'Masak di atas api sedang hingga mendidih.',
          'Tuang ke cetakan lalu dinginkan di kulkas sebelum disajikan.',
        ];
      case 'exp-2':
        return const [
          'Rebus ayam lalu suwir halus.',
          'Tumis bawang putih, ketumbar, dan ayam suwir hingga harum dan kering.',
          'Buat kulit dadar tipis dari tepung terigu, telur, dan air.',
          'Isi kulit dengan ayam suwir, gulung rapi, lalu goreng keemasan.',
        ];
      case 'exp-3':
        return const [
          'Campur nasi hangat dengan telur, garam, dan merica hingga pulen.',
          'Ambil adonan nasi, pipihkan lalu isi dengan potongan keju.',
          'Bulatkan rapat dan balur ke tepung panir.',
          'Goreng hingga keemasan dan renyah.',
        ];
      case 'exp-4':
        return const [
          'Uleni tepung terigu, margarin, dan sedikit air lalu cetak di teflon.',
          'Kocok susu kental manis, kuning telur, dan air lalu saring.',
          'Tuang isian ke atas kulit pie.',
          'Masak dengan api sangat kecil tertutup sampai isian matang.',
        ];
      case 'exp-5':
        return const [
          'Potong tempe agak tebal.',
          'Haluskan bawang merah, bawang putih, dan ketumbar.',
          'Ungkep tempe dengan bumbu halus, daun salam, kecap, dan air hingga meresap.',
          'Goreng sebentar sampai kecokelatan lalu sajikan.',
        ];
      case 'exp-6':
        return const [
          'Belah tahu pong lalu balik bagian dalamnya ke luar.',
          'Campur tepung tapioka, daun bawang, bawang putih halus, garam, dan air panas.',
          'Isi setiap tahu dengan adonan tapioka.',
          'Goreng dengan api sedang sampai garing keemasan.',
        ];
      case 'exp-7':
        return const [
          'Rendam kacang kedelai lalu buang kulit arinya.',
          'Blender kedelai bersama air matang lalu saring ampasnya.',
          'Rebus sari kedelai dengan daun pandan dan sedikit gula.',
          'Sajikan hangat atau dingin sesuai selera.',
        ];
      case 'exp-8':
        return const [
          'Parut wortel dan iris tipis daun bawang serta bawang merah.',
          'Kocok telur bersama sayuran, garam, dan merica.',
          'Tuang ke wajan anti lengket berapi kecil.',
          'Lipat omelette saat matang dan sajikan hangat.',
        ];
      case 'exp-9':
        return const [
          'Potong dadu kentang dan iris wortel.',
          'Tumis bawang putih geprek hingga harum lalu tuang air.',
          'Rebus kentang dan wortel sampai empuk.',
          'Tambahkan garam, merica, daun bawang, dan seledri.',
        ];
      case 'exp-10':
        return const [
          'Goreng kentang hingga empuk lalu haluskan selagi hangat.',
          'Campur dengan bawang goreng, seledri, merica, dan garam.',
          'Bentuk bulat pipih lalu celupkan ke kocokan telur.',
          'Goreng sampai kuning kecokelatan.',
        ];
      default:
        return const [
          'Siapkan dan cuci bersih semua bahan.',
          'Tumis atau olah bumbu utama sampai harum.',
          'Masukkan bahan utama dan masak hingga matang sempurna.',
          'Koreksi rasa lalu sajikan hangat.',
        ];
    }
  }

  static List<String> _defaultStepsForHero(String title) {
    final lower = title.toLowerCase();
    if (lower.contains('nasi goreng')) {
      return const [
        'Iris bawang merah, bawang putih, dan cabai.',
        'Tumis bumbu sampai harum lalu orak-arik telur.',
        'Masukkan nasi putih, kecap manis, dan garam.',
        'Aduk rata di api besar dan taburi daun bawang.',
      ];
    }
    if (lower.contains('brokoli')) {
      return const [
        'Potong brokoli per kuntum dan iris wortel.',
        'Tumis bawang putih cincang sampai wangi.',
        'Masukkan wortel dan sedikit air hingga setengah empuk.',
        'Tambahkan brokoli dan saus tiram, tumis cepat agar tetap renyah.',
      ];
    }
    if (lower.contains('soto')) {
      return const [
        'Rebus ayam hingga empuk lalu suwir.',
        'Tumis kunyit, bawang, serai, dan daun jeruk lalu masukkan ke kaldu.',
        'Siapkan soun, kol iris, dan telur rebus di mangkuk.',
        'Tata ayam suwir lalu siram kuah soto panas.',
      ];
    }
    if (lower.contains('tempe')) {
      return const [
        'Potong dadu tempe lalu goreng setengah kering.',
        'Tumis irisan bawang merah, bawang putih, dan cabai.',
        'Tambahkan kecap manis, sedikit air, dan garam.',
        'Masukkan tempe dan masak sampai bumbu meresap.',
      ];
    }
    return const [
      'Siapkan dan cuci bersih semua bahan utama.',
      'Haluskan atau iris bumbu sesuai kebutuhan.',
      'Masak bahan utama bersama bumbu hingga matang merata.',
      'Koreksi rasa lalu sajikan hangat.',
    ];
  }
}
