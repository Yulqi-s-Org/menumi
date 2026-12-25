import 'package:intl/intl.dart';

import 'recipe.dart';

/// Waktu makan. `value` adalah nilai yang disimpan di database.
enum MealType {
  breakfast('breakfast', 'Sarapan'),
  lunch('lunch', 'Makan Siang'),
  dinner('dinner', 'Makan Malam');

  const MealType(this.value, this.label);

  final String value;
  final String label;

  static MealType fromValue(String value) {
    return MealType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => MealType.lunch,
    );
  }
}

/// Jadwal makan pengguna (tabel `meal_plans`).
class MealPlan {
  const MealPlan({
    required this.id,
    required this.userId,
    required this.recipeId,
    required this.date,
    required this.mealType,
    this.scheduledTime,
    this.recipe,
  });

  final String id;
  final String userId;
  final String recipeId;
  final DateTime date;
  final MealType mealType;
  final String? scheduledTime;

  /// Terisi bila di-query dengan `select('*, recipes(*)')`.
  final Recipe? recipe;

  static final _dbDateFormat = DateFormat('yyyy-MM-dd');

  factory MealPlan.fromMap(Map<String, dynamic> map) {
    final recipeMap = map['recipes'] as Map<String, dynamic>?;
    return MealPlan(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      recipeId: map['recipe_id'] as String,
      date: DateTime.parse(map['date'] as String),
      mealType: MealType.fromValue(map['meal_type'] as String),
      scheduledTime: map['scheduled_time'] as String?,
      recipe: recipeMap == null ? null : Recipe.fromMap(recipeMap),
    );
  }

  Map<String, dynamic> toWriteMap() {
    return {
      'user_id': userId,
      'recipe_id': recipeId,
      'date': formatDbDate(date),
      'meal_type': mealType.value,
      'scheduled_time': scheduledTime,
    };
  }

  MealPlan copyWith({
    String? id,
    String? userId,
    String? recipeId,
    DateTime? date,
    MealType? mealType,
    String? scheduledTime,
    Recipe? recipe,
  }) {
    return MealPlan(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      recipeId: recipeId ?? this.recipeId,
      date: date ?? this.date,
      mealType: mealType ?? this.mealType,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      recipe: recipe ?? this.recipe,
    );
  }

  static String formatDbDate(DateTime date) => _dbDateFormat.format(date);
}
