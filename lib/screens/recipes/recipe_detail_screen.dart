import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_router.dart';
import '../../core/constants.dart';
import '../../core/ingredient_matcher.dart';
import '../../core/provider_helpers.dart';
import '../../l10n/app_localizations.dart';
import '../../models/meal_plan.dart';
import '../../models/recipe_detail_data.dart';
import '../../providers/meal_plan_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/pantry_provider.dart';
import '../../providers/recipe_provider.dart';
import '../../widgets/add_meal_plan_sheet.dart';
import '../../widgets/food_photo.dart';

/// Helper navigasi ke [RecipeDetailScreen] yang aman dipakai baik di dalam
/// [GoRouter] maupun di widget test `MaterialApp` standalone.
Future<void> openRecipeDetail(
  BuildContext context,
  RecipeDetailData recipe,
) async {
  final hasRouter = GoRouter.maybeOf(context) != null;
  if (hasRouter) {
    await context.push(
      AppRoutes.recipeDetailPath(recipe.id),
      extra: recipe,
    );
    return;
  }

  await Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => RecipeDetailScreen(
        recipeId: recipe.id,
        initialRecipe: recipe,
      ),
    ),
  );
}

/// Halaman Detail Resep dengan palet Maroon/Krem/Blush Menumi.
/// Menampilkan foto, waktu masak, porsi, skor kecocokan dinamis,
/// daftar bahan (tersedia / bahan dasar / kurang), langkah memasak,
/// toggle favorit, dan CTA "Tambah ke Jadwal Makan".
class RecipeDetailScreen extends StatelessWidget {
  const RecipeDetailScreen({
    super.key,
    required this.recipeId,
    this.initialRecipe,
  });

  final String recipeId;
  final RecipeDetailData? initialRecipe;

  Future<void> _openScheduleSheet(
    BuildContext context,
    RecipeDetailData recipe,
  ) async {
    final mealPlanProvider = maybeRead<MealPlanProvider>(context);
    final defaultDate = mealPlanProvider?.todayDate ?? DateTime.now();

    final created = await showModalBottomSheet<MealPlan>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusXL),
        ),
      ),
      builder: (_) => AddMealPlanSheet(
        initialDate: defaultDate,
        initialSlot: MealType.lunch,
        preselectedRecipe: recipe.toRecipe(),
        allowDateChange: true,
      ),
    );

    if (created == null || !context.mounted) return;

    try {
      await mealPlanProvider?.addEntry(created);
    } catch (_) {
      if (!context.mounted) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.saveMealPlanError),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context);
    final hasRouter = GoRouter.maybeOf(context) != null;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            l10n.mealPlanScheduledMessage(
              recipe.title,
              l10n.mealTypeLabel(created.mealType),
              created.effectiveTime,
            ),
          ),
          action: hasRouter
              ? SnackBarAction(
                  label: l10n.viewScheduleAction,
                  textColor: AppColors.blush,
                  onPressed: () {
                    if (context.mounted) context.go(AppRoutes.mealPlan);
                  },
                )
              : null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    maybeWatch<LocaleProvider>(context);
    final l10n = AppLocalizations.of(context);
    final recipeProvider = maybeWatch<RecipeProvider>(context);
    final pantryProvider = maybeWatch<PantryProvider>(context);

    final recipe = initialRecipe ?? recipeProvider?.findDetailById(recipeId);
    if (recipe == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: Text(l10n.recipeDetailTitle)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              l10n.recipeNotFound,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      );
    }

    final ownedNames = pantryProvider?.rawOwnedNames ?? const <String>[];
    final hasPantryItems = ownedNames.isNotEmpty;
    final match = IngredientMatcher.evaluate(
      requiredIngredients: recipe.ingredientNames,
      ownedIngredients: ownedNames,
    );
    final isFav = recipeProvider?.isFavorite(recipe.id) ?? false;

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
          decoration: BoxDecoration(
            color: AppColors.background,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.08),
                blurRadius: 10,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: ElevatedButton.icon(
            onPressed: () => _openScheduleSheet(context, recipe),
            icon: const Icon(Icons.calendar_today_rounded, size: 18),
            label: Text(l10n.addToMealPlanButton),
          ),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: AppColors.primary.withValues(alpha: 0.72),
                child: IconButton(
                  tooltip: l10n.backTooltip,
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: CircleAvatar(
                  backgroundColor: AppColors.primary.withValues(alpha: 0.72),
                  child: IconButton(
                    tooltip: isFav
                        ? l10n.removeFavoriteTooltip
                        : l10n.saveFavoriteTooltip,
                    icon: Icon(
                      isFav
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: isFav ? AppColors.blush : Colors.white,
                      size: 20,
                    ),
                    onPressed: () => recipeProvider?.toggleFavorite(recipe.id),
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  _HeroHeaderImage(recipe: recipe),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.25),
                          Colors.transparent,
                          AppColors.primary.withValues(alpha: 0.6),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Transform.translate(
              offset: const Offset(0, -18),
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(AppSizes.radiusXL),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 48,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.accent.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    if (recipe.category != null &&
                        recipe.category!.trim().isNotEmpty) ...[
                      Text(
                        l10n.recipeCategoryLabel(recipe.category),
                        style: const TextStyle(
                          color: AppColors.accent,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                    ],
                    Text(
                      recipe.title,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      recipe.description,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Metadata Pills
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _MetaPill(
                          icon: Icons.schedule_rounded,
                          label: l10n.formatCookTimeShort(recipe.cookTimeMinutes),
                        ),
                        _MetaPill(
                          icon: Icons.restaurant_rounded,
                          label: l10n.formatServings(recipe.servings),
                        ),
                        _MetaPill(
                          icon: Icons.check_circle_outline_rounded,
                          label: hasPantryItems
                              ? l10n.matchBadge(match.matchPercent)
                              : l10n.inputYourIngredientsBadge,
                          highlighted: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Card Bahan-Bahan
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.blush,
                        borderRadius: BorderRadius.circular(AppSizes.radiusL),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l10n.ingredientsSectionTitle,
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              Text(
                                match.missingIngredients.isEmpty
                                    ? l10n.allReadyLabel
                                    : l10n.ratioReadyLabel(
                                        match.availableCount,
                                        match.totalRequired,
                                      ),
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          for (final ingredient in recipe.ingredients)
                            _IngredientStatusRow(
                              label: ingredient.displayLabel,
                              isOwned: match.isIngredientOwned(ingredient.name),
                              isBasic: match.isIngredientBasic(ingredient.name),
                            ),
                          if (!hasPantryItems) ...[
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.background.withValues(
                                  alpha: 0.78,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                l10n.detailPantryEmptyBanner,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ] else if (match.missingIngredients.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.background.withValues(
                                  alpha: 0.72,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                l10n.missingIngredientsSummary(
                                  match.missingIngredients.length,
                                  match.missingIngredients.join(', '),
                                ),
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Card Langkah Memasak
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.blush,
                        borderRadius: BorderRadius.circular(AppSizes.radiusL),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.cookingStepsTitle,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 12),
                          for (var i = 0; i < recipe.steps.length; i++) ...[
                            if (i > 0) const SizedBox(height: 12),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 26,
                                  height: 26,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${i + 1}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 3),
                                    child: Text(
                                      recipe.steps[i],
                                      style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 13.5,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroHeaderImage extends StatelessWidget {
  const _HeroHeaderImage({required this.recipe});

  final RecipeDetailData recipe;

  Widget _fallback() {
    return Container(
      color: AppColors.primary,
      child: Center(
        child: FoodPhotoCircle(
          size: 112,
          fallbackColor: recipe.fallbackColor,
          fallbackIcon: recipe.icon,
          ringColor: AppColors.blush,
          ringWidth: 3,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final url = recipe.imageUrl;
    if (url == null || url.isEmpty) return _fallback();

    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      alignment: Alignment.center,
      placeholder: (_, _) => _fallback(),
      errorWidget: (_, _, _) => _fallback(),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.icon,
    required this.label,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: highlighted ? AppColors.primary : AppColors.surface,
        borderRadius: BorderRadius.circular(99),
        border: highlighted
            ? null
            : Border.all(color: AppColors.border.withValues(alpha: 0.7)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 15,
            color: highlighted ? Colors.white : AppColors.primary,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: highlighted ? Colors.white : AppColors.textPrimary,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _IngredientStatusRow extends StatelessWidget {
  const _IngredientStatusRow({
    required this.label,
    required this.isOwned,
    required this.isBasic,
  });

  final String label;
  final bool isOwned;
  final bool isBasic;

  @override
  Widget build(BuildContext context) {
    maybeWatch<LocaleProvider>(context);
    final l10n = AppLocalizations.of(context);
    final available = isOwned || isBasic;
    final badgeText = isOwned
        ? l10n.ingredientStatusAvailable
        : (isBasic
            ? l10n.ingredientStatusBasic
            : l10n.ingredientStatusMissing);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            available
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            size: 18,
            color: available ? AppColors.primary : AppColors.textSecondary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: available
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
                fontSize: 13.5,
                fontWeight: available ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
          Text(
            badgeText,
            style: TextStyle(
              color: available ? AppColors.primary : AppColors.textSecondary,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
