import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants.dart';
import '../core/ingredient_matcher.dart';
import '../data/dummy_explore_data.dart';
import '../data/dummy_home_data.dart';
import '../data/dummy_ingredients_data.dart';
import '../data/dummy_meal_plan_data.dart';
import '../models/recipe.dart';
import '../models/recipe_detail_data.dart';
import '../services/recipe_service.dart';

/// State katalog resep & favorit yang disinkronkan di seluruh tab.
///
/// Secara default berjalan dalam mode dummy (`AppConstants.useDummyData == true`),
/// namun tetap menghitung skor kecocokan bahan secara dinamis memakai [IngredientMatcher].
class RecipeProvider extends ChangeNotifier {
  RecipeProvider({RecipeService? service, bool? useDummyData})
      // ignore: prefer_initializing_formals
      : _service = service,
        _useDummyData = useDummyData ?? AppConstants.useDummyData;

  final RecipeService? _service;
  final bool _useDummyData;

  List<Recipe> _remoteRecipes = [];
  Set<String> _favoriteIds = {};
  bool _isLoading = false;
  String? _errorMessage;

  List<Recipe> get remoteRecipes => List.unmodifiable(_remoteRecipes);
  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool isFavorite(String recipeId) => _favoriteIds.contains(recipeId);

  /// Daftar saran bahan autocomplete gabungan (kamus kanonik + bahan dari resep).
  List<String> get allIngredientSuggestions {
    final extras = <String>{};
    for (final recipe in _remoteRecipes) {
      for (final ing in recipe.ingredients) {
        extras.add(ing.name);
      }
    }
    for (final recipe in DummyExploreData.recipes) {
      extras.addAll(recipe.ingredientsPreview);
    }
    for (final recipe in DummyIngredientsData.cookableRecipes) {
      extras.addAll(recipe.requiredIngredients);
    }
    return {
      ...IngredientMatcher.canonicalIngredientSuggestions,
      ...extras.map(IngredientMatcher.canonicalize).where((e) => e.isNotEmpty),
    }.toList()
      ..sort();
  }

  /// Cari detail resep berdasarkan ID dari mode live maupun dummy.
  RecipeDetailData? findById(String id) {
    if (!_useDummyData && _remoteRecipes.isNotEmpty) {
      for (final r in _remoteRecipes) {
        if (r.id == id) return RecipeDetailData.fromRecipe(r);
      }
    }

    for (final item in DummyExploreData.recipes) {
      if (item.id == id) return RecipeDetailData.fromExplore(item);
    }

    for (final item in DummyIngredientsData.cookableRecipes) {
      if (item.id == id) return RecipeDetailData.fromCookable(item);
    }

    for (var i = 0; i < DummyHomeData.heroRecipes.length; i++) {
      if ('home-hero-$i' == id) {
        return RecipeDetailData.fromHomeHero(DummyHomeData.heroRecipes[i], i);
      }
    }

    if (id == 'home-featured') {
      return RecipeDetailData.fromHomeFeatured(DummyHomeData.featuredRecipe);
    }

    for (final option in DummyMealPlanData.recipeOptions) {
      if (option.id == id) {
        return RecipeDetailData.fromMealPlanOption(option);
      }
    }

    return null;
  }

  /// Pilihan resep untuk bottom sheet tambah jadwal makan.
  List<MealPlanRecipeOption> get mealPlanRecipeOptions {
    if (!_useDummyData && _remoteRecipes.isNotEmpty) {
      return _remoteRecipes
          .map(
            (r) => MealPlanRecipeOption(
              id: r.id,
              title: r.title,
              cookTimeMinutes: r.cookTime ?? 20,
              fallbackColor: AppColors.primary,
              icon: DummyMealPlanData.recipeOptions.first.icon,
              imageUrl: r.imageUrl,
            ),
          )
          .toList();
    }
    return DummyMealPlanData.recipeOptions;
  }

  Future<void> load() async {
    if (_useDummyData || _service == null) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _remoteRecipes = await _service.fetchRecipes();
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId != null) {
        _favoriteIds = await _service.fetchFavoriteIds(userId);
      }
    } on PostgrestException catch (e) {
      _errorMessage = 'Gagal memuat resep: ${e.message}';
    } catch (_) {
      _errorMessage = 'Tidak dapat terhubung. Periksa koneksi internet kamu.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(String recipeId) async {
    final willFavorite = !_favoriteIds.contains(recipeId);
    final next = Set<String>.from(_favoriteIds);
    if (willFavorite) {
      next.add(recipeId);
    } else {
      next.remove(recipeId);
    }
    _favoriteIds = next;
    notifyListeners();

    if (!_useDummyData && _service != null) {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) return;
      try {
        await _service.setFavorite(
          userId: userId,
          recipeId: recipeId,
          isFavorite: willFavorite,
        );
      } catch (_) {
        // Rollback jika gagal menyimpan favorit
        final rollback = Set<String>.from(_favoriteIds);
        if (willFavorite) {
          rollback.remove(recipeId);
        } else {
          rollback.add(recipeId);
        }
        _favoriteIds = rollback;
        notifyListeners();
      }
    }
  }
}
