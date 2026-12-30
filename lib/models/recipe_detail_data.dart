import 'package:material_ui/material_ui.dart';

import '../core/explore_catalog.dart';
import '../l10n/app_localizations.dart';
import 'recipe.dart';

/// Satu baris bahan pada halaman Detail Resep beserta takarannya.
class RecipeIngredientLine {
  const RecipeIngredientLine({
    required this.name,
    this.quantityText,
  });

  final String name;
  final String? quantityText;

  String get displayLabel =>
      (quantityText == null || quantityText!.trim().isEmpty)
          ? name
          : '$name ($quantityText)';
}

/// Data resep terpadu untuk tampilan Detail Resep & penjadwalan lintas tab.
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
    this.suitableMealTypes = const [],
  });

  final String id;
  final String title;
  final String description;
  final int cookTimeMinutes;
  final int servings;
  final List<RecipeIngredientLine> ingredients;
  final List<String> steps;
  final Color fallbackColor;
  final IconData icon;
  final String? imageUrl;
  final List<String> tags;
  final String? category;
  final List<String> suitableMealTypes;

  List<String> get ingredientNames => ingredients.map((e) => e.name).toList();

  factory RecipeDetailData.fromRecipe(Recipe recipe) {
    return RecipeDetailData(
      id: recipe.id,
      title: recipe.title,
      description:
          recipe.description ?? AppLocalizations.current.defaultRecipeDescription,
      cookTimeMinutes: recipe.cookTime ?? 20,
      servings: recipe.servings ?? 2,
      ingredients: recipe.ingredients
          .map(
            (i) => RecipeIngredientLine(
              name: i.name,
              quantityText: i.quantityText,
            ),
          )
          .toList(),
      steps: recipe.steps,
      fallbackColor: ExploreCatalog.fallbackColorForCategory(recipe.category),
      icon: ExploreCatalog.iconForCategory(recipe.category),
      imageUrl: recipe.imageUrl,
      tags: recipe.tags,
      category: recipe.category,
      suitableMealTypes: recipe.suitableMealTypes,
    );
  }

  Recipe toRecipe() {
    return Recipe(
      id: id,
      title: title,
      description: description,
      imageUrl: imageUrl,
      cookTime: cookTimeMinutes,
      servings: servings,
      steps: steps,
      category: category,
      tags: tags,
      suitableMealTypes: suitableMealTypes,
      ingredients: [
        for (var i = 0; i < ingredients.length; i++)
          RecipeIngredient(
            id: '$id-ing-$i',
            recipeId: id,
            name: ingredients[i].name,
            quantityText: ingredients[i].quantityText,
          ),
      ],
    );
  }
}
