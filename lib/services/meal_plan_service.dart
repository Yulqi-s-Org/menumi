import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/meal_plan.dart';

/// Akses Supabase untuk tabel `meal_plans`.
class MealPlanService {
  MealPlanService(this._client);

  final SupabaseClient _client;
  static const _table = 'meal_plans';

  Future<List<MealPlan>> fetchMealPlans() async {
    final rows = await _client
        .from(_table)
        .select('*, recipes(*, recipe_ingredients(*))')
        .order('date', ascending: true);

    return (rows as List<dynamic>)
        .map((row) => MealPlan.fromMap(row as Map<String, dynamic>))
        .toList();
  }

  Future<MealPlan> addMealPlan({
    required String userId,
    required String recipeId,
    required DateTime date,
    required MealType mealType,
    String? scheduledTime,
  }) async {
    final payload = {
      'user_id': userId,
      'recipe_id': recipeId,
      'date': MealPlan.formatDbDate(date),
      'meal_type': mealType.value,
      'scheduled_time': scheduledTime,
    };

    final row = await _client
        .from(_table)
        .insert(payload)
        .select('*, recipes(*, recipe_ingredients(*))')
        .single();
    return MealPlan.fromMap(row);
  }

  Future<void> deleteMealPlan(String id) async {
    await _client.from(_table).delete().eq('id', id);
  }
}
