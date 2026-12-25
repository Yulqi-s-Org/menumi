import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/recipe.dart';

/// Akses Supabase untuk tabel `recipes`, `recipe_ingredients`, dan `favorite_recipes`.
class RecipeService {
  RecipeService(this._client);

  final SupabaseClient _client;

  Future<List<Recipe>> fetchRecipes() async {
    final rows = await _client
        .from('recipes')
        .select('*, recipe_ingredients(*)')
        .order('title', ascending: true);

    return (rows as List<dynamic>)
        .map((row) => Recipe.fromMap(row as Map<String, dynamic>))
        .toList();
  }

  Future<Set<String>> fetchFavoriteIds(String userId) async {
    final rows = await _client
        .from('favorite_recipes')
        .select('recipe_id')
        .eq('user_id', userId);

    return (rows as List<dynamic>)
        .map((row) => (row as Map<String, dynamic>)['recipe_id'] as String)
        .toSet();
  }

  Future<void> setFavorite({
    required String userId,
    required String recipeId,
    required bool isFavorite,
  }) async {
    if (isFavorite) {
      await _client.from('favorite_recipes').upsert({
        'user_id': userId,
        'recipe_id': recipeId,
      });
    } else {
      await _client
          .from('favorite_recipes')
          .delete()
          .eq('user_id', userId)
          .eq('recipe_id', recipeId);
    }
  }
}
