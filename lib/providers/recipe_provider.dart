import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/ingredient_matcher.dart';
import '../l10n/app_localizations.dart';
import '../models/recipe.dart';
import '../models/recipe_detail_data.dart';
import '../services/recipe_service.dart';

/// State katalog resep live Supabase & favorit yang disinkronkan di seluruh tab.
class RecipeProvider extends ChangeNotifier {
  RecipeProvider({
    RecipeService? service,
    List<Recipe>? initialRecipes,
    Set<String>? initialFavoriteIds,
    bool initialLoaded = false,
  }) : _service = service, // ignore: prefer_initializing_formals
        _recipes = initialRecipes == null ? [] : List<Recipe>.from(initialRecipes),
        _favoriteIds = initialFavoriteIds == null
            ? {}
            : Set<String>.from(initialFavoriteIds),
        _hasLoaded = initialLoaded || initialRecipes != null;

  final RecipeService? _service;

  List<Recipe> _recipes;
  Set<String> _favoriteIds;
  bool _hasLoaded;
  bool _isLoading = false;
  String? _errorMessage;
  String? _pendingTagFilter;

  List<Recipe> get recipes => List.unmodifiable(_recipes);
  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);
  bool get hasLoaded => _hasLoaded;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool isFavorite(String recipeId) => _favoriteIds.contains(recipeId);

  /// Menyimpan filter tag sementara saat pindah dari banner Home ke tab Explore.
  void setPendingTagFilter(String? tag) {
    _pendingTagFilter = tag;
    notifyListeners();
  }

  String? consumePendingTagFilter() {
    final tag = _pendingTagFilter;
    _pendingTagFilter = null;
    return tag;
  }

  /// Daftar saran bahan autocomplete gabungan (kamus kanonik + bahan dari resep DB).
  List<String> get allIngredientSuggestions {
    final extras = <String>{};
    for (final recipe in _recipes) {
      for (final ing in recipe.ingredients) {
        extras.add(ing.name);
      }
    }
    return {
      ...IngredientMatcher.canonicalIngredientSuggestions,
      ...extras.map(IngredientMatcher.canonicalize).where((e) => e.isNotEmpty),
    }.toList()
      ..sort();
  }

  Recipe? findById(String id) {
    for (final recipe in _recipes) {
      if (recipe.id == id) return recipe;
    }
    return null;
  }

  RecipeDetailData? findDetailById(String id) {
    final recipe = findById(id);
    return recipe == null ? null : RecipeDetailData.fromRecipe(recipe);
  }

  Future<void> load() async {
    final service = _service;
    if (service == null) {
      _hasLoaded = true;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _recipes = await service.fetchRecipes();
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId != null) {
        _favoriteIds = await service.fetchFavoriteIds(userId);
      }
      _hasLoaded = true;
    } on PostgrestException catch (e) {
      _errorMessage =
          '${AppLocalizations.current.loadRecipesErrorPrefix}: ${e.message}';
    } catch (_) {
      _errorMessage = AppLocalizations.current.networkError;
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

    final service = _service;
    if (service == null) return;

    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;
    try {
      await service.setFavorite(
        userId: userId,
        recipeId: recipeId,
        isFavorite: willFavorite,
      );
    } catch (_) {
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

  void clear() {
    _recipes = [];
    _favoriteIds = {};
    _hasLoaded = false;
    _isLoading = false;
    _errorMessage = null;
    _pendingTagFilter = null;
    notifyListeners();
  }
}
