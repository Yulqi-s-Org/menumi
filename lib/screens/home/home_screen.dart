import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../app_router.dart';
import '../../core/constants.dart';
import '../../core/explore_catalog.dart';
import '../../core/ingredient_matcher.dart';
import '../../core/provider_helpers.dart';
import '../../l10n/app_localizations.dart';
import '../../models/meal_plan.dart';
import '../../models/recipe.dart';
import '../../models/recipe_detail_data.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/meal_plan_provider.dart';
import '../../providers/pantry_provider.dart';
import '../../providers/recipe_provider.dart';
import '../../widgets/food_photo.dart';
import '../recipes/recipe_detail_screen.dart';

/// Halaman Home sesuai desain `figma/Home Page.png`, sepenuhnya terhubung
/// ke Supabase live melalui [PantryProvider], [RecipeProvider], dan [MealPlanProvider].
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final PageController _heroPageController;
  int _activeHeroIndex = 0;
  bool _onboardingDismissed = false;
  MealPlan? _selectedTodayMeal;

  @override
  void initState() {
    super.initState();
    _heroPageController = PageController(
      initialPage: 0,
      viewportFraction: 0.56,
    );
  }

  @override
  void dispose() {
    _heroPageController.dispose();
    super.dispose();
  }

  String _greeting(AppLocalizations l10n) {
    final hour = DateTime.now().hour;
    if (hour < 11) return l10n.greetingMorning;
    if (hour < 15) return l10n.greetingAfternoon;
    if (hour < 18) return l10n.greetingEvening;
    return l10n.greetingNight;
  }

  void _goToHeroPage(int targetIndex, int total) {
    if (total <= 0) return;
    final wrapped = (targetIndex % total + total) % total;
    _heroPageController.animateToPage(
      wrapped,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _refreshAll() async {
    final pantry = maybeRead<PantryProvider>(context);
    final recipes = maybeRead<RecipeProvider>(context);
    final mealPlans = maybeRead<MealPlanProvider>(context);
    await Future.wait([
      if (pantry != null) pantry.load(),
      if (recipes != null) recipes.load(),
      if (mealPlans != null) mealPlans.load(),
    ]);
  }

  List<_ScoredRecipe> _buildHeroRecipes(
    List<Recipe> allRecipes,
    List<String> ownedNames,
  ) {
    if (allRecipes.isEmpty) return const [];

    if (ownedNames.isNotEmpty) {
      final scored = allRecipes.map((recipe) {
        final summary = IngredientMatcher.evaluate(
          requiredIngredients: recipe.ingredients.map((i) => i.name).toList(),
          ownedIngredients: ownedNames,
        );
        return _ScoredRecipe(recipe: recipe, summary: summary);
      }).toList();

      scored.sort((a, b) {
        final byScore =
            b.summary!.matchPercent.compareTo(a.summary!.matchPercent);
        if (byScore != 0) return byScore;
        return a.summary!.missingIngredients.length.compareTo(
          b.summary!.missingIngredients.length,
        );
      });
      return scored.take(5).toList();
    }

    final favoritesFirst = [
      ...allRecipes.where((r) => r.tags.contains('Favorit')),
      ...allRecipes.where((r) => !r.tags.contains('Favorit')),
    ];
    return favoritesFirst
        .take(5)
        .map((r) => _ScoredRecipe(recipe: r, summary: null))
        .toList();
  }

  List<_HomeSlotDisplay> _buildTodaySlots(List<MealPlan> todayMeals) {
    final slots = <_HomeSlotDisplay>[
      const _HomeSlotDisplay(time: '08.00', mealPlan: null),
      const _HomeSlotDisplay(time: '12.00', mealPlan: null),
      const _HomeSlotDisplay(time: '19.00', mealPlan: null),
    ];

    for (final meal in todayMeals) {
      final existingIdx = slots.indexWhere(
        (s) => s.time == meal.effectiveTime,
      );
      final entry = _HomeSlotDisplay(
        time: meal.effectiveTime,
        mealPlan: meal,
      );
      if (existingIdx != -1) {
        slots[existingIdx] = entry;
      } else {
        slots.add(entry);
      }
    }

    slots.sort((a, b) => a.time.compareTo(b.time));
    return slots;
  }

  void _openNotificationSheet(List<MealPlan> todayMeals) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusXL),
        ),
      ),
      builder: (sheetContext) {
        final l10n = AppLocalizations.of(sheetContext);
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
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
                const SizedBox(height: 16),
                Text(
                  l10n.todayScheduleSheetTitle,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                if (todayMeals.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      l10n.todayScheduleEmpty,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13.5,
                        height: 1.4,
                      ),
                    ),
                  )
                else
                  for (final meal in todayMeals)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.blush,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Text(
                              meal.effectiveTime,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                '${l10n.mealTypeLabel(meal.mealType)}: ${meal.recipe?.title ?? l10n.recipeFallbackTitle}',
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                const SizedBox(height: 4),
                Text(
                  l10n.todayScheduleReminderNote,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    context.go(AppRoutes.mealPlan);
                  },
                  child: Text(l10n.openMealPlanButton),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openCollectionTag(String tag) {
    final recipeProvider = maybeRead<RecipeProvider>(context);
    recipeProvider?.setPendingTagFilter(tag);
    context.go(AppRoutes.recipes);
  }

  @override
  Widget build(BuildContext context) {
    maybeWatch<LocaleProvider>(context);
    final l10n = AppLocalizations.of(context);
    final auth = context.watch<AuthProvider>();
    final pantryProvider = maybeWatch<PantryProvider>(context);
    final recipeProvider = maybeWatch<RecipeProvider>(context);
    final mealPlanProvider = maybeWatch<MealPlanProvider>(context);

    final displayName = auth.displayName.trim().isEmpty
        ? l10n.defaultUserName
        : auth.displayName.trim();
    final initial = displayName[0].toUpperCase();
    final today = l10n.formatFullDate(DateTime.now());

    final ownedNames = pantryProvider?.rawOwnedNames ?? const <String>[];
    final allRecipes = recipeProvider?.recipes ?? const <Recipe>[];
    final heroItems = _buildHeroRecipes(allRecipes, ownedNames);
    final safeHeroIndex = heroItems.isEmpty
        ? 0
        : _activeHeroIndex.clamp(0, heroItems.length - 1);

    final todayMeals = mealPlanProvider?.entriesForDate(DateTime.now()) ??
        const <MealPlan>[];
    final slots = _buildTodaySlots(todayMeals);
    final activeFeaturedMeal = todayMeals.isEmpty
        ? null
        : (todayMeals.any((m) => m.id == _selectedTodayMeal?.id)
            ? todayMeals.firstWhere((m) => m.id == _selectedTodayMeal?.id)
            : todayMeals.first);

    final showOnboarding = pantryProvider != null &&
        pantryProvider.hasLoaded &&
        pantryProvider.items.isEmpty &&
        !_onboardingDismissed;

    final riceRecipes =
        allRecipes.where((r) => r.tags.contains('Olahan Nasi')).toList();
    final lowCalRecipes =
        allRecipes.where((r) => r.tags.contains('Rendah Kalori')).toList();

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: _refreshAll,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _HomeHeader(
                  greeting: _greeting(l10n),
                  todayLabel: today,
                  displayName: displayName,
                  avatarInitial: initial,
                  avatarUrl: auth.avatarUrl,
                  hasNotifications: todayMeals.isNotEmpty,
                  onNotificationTap: () => _openNotificationSheet(todayMeals),
                  onAvatarTap: () => context.go(AppRoutes.profile),
                ),
              ),
              SliverToBoxAdapter(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(AppSizes.radiusXL),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
                      Center(
                        child: Container(
                          width: 112,
                          height: 3.5,
                          decoration: BoxDecoration(
                            color: AppColors.accent,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Banner onboarding untuk user baru yang belum input bahan
                      if (showOnboarding) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: _OnboardingPersonalizeCard(
                            onAddIngredients: () =>
                                context.go(AppRoutes.ingredients),
                            onDismiss: () =>
                                setState(() => _onboardingDismissed = true),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // Section 1: Hero Rekomendasi
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          l10n.homeQuestionTitle,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (recipeProvider?.isLoading == true &&
                          heroItems.isEmpty)
                        _HomeHeroPlaceholder(
                          isLoading: true,
                          message: l10n.homeLoadingRecipes,
                        )
                      else if (recipeProvider?.errorMessage != null &&
                          heroItems.isEmpty)
                        _HomeHeroPlaceholder(
                          isLoading: false,
                          message: recipeProvider!.errorMessage!,
                          actionLabel: l10n.retry,
                          onAction: () => recipeProvider.load(),
                        )
                      else if (heroItems.isEmpty)
                        _HomeHeroPlaceholder(
                          isLoading: false,
                          message: l10n.homeNoRecipesMessage,
                          actionLabel: l10n.reload,
                          onAction: _refreshAll,
                        )
                      else
                        _HeroRecommendationCard(
                          controller: _heroPageController,
                          activeIndex: safeHeroIndex,
                          items: heroItems,
                          hasPantryItems: ownedNames.isNotEmpty,
                          onPageChanged: (index) {
                            setState(() => _activeHeroIndex = index);
                          },
                          onPrevious: () => _goToHeroPage(
                            safeHeroIndex - 1,
                            heroItems.length,
                          ),
                          onNext: () => _goToHeroPage(
                            safeHeroIndex + 1,
                            heroItems.length,
                          ),
                          onCardTap: (item) => openRecipeDetail(
                            context,
                            RecipeDetailData.fromRecipe(item.recipe),
                          ),
                        ),
                      const SizedBox(height: 24),

                      // Section 2: Rencana Makan Hari Ini
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          l10n.homeTodayPlanTitle,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 82,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: slots.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final item = slots[index];
                            return _HourlyMealSlotCard(
                              slot: item,
                              isActive: activeFeaturedMeal != null &&
                                  item.mealPlan?.id == activeFeaturedMeal.id,
                              onTap: () {
                                if (item.mealPlan != null) {
                                  setState(
                                    () => _selectedTodayMeal = item.mealPlan,
                                  );
                                } else {
                                  context.go(AppRoutes.mealPlan);
                                }
                              },
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Section 3: Sorotan Meal Plan Hari Ini atau Empty State
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: activeFeaturedMeal == null
                            ? _EmptyTodayPlanCard(
                                onOpenMealPlan: () =>
                                    context.go(AppRoutes.mealPlan),
                              )
                            : _FeaturedMealCard(
                                mealPlan: activeFeaturedMeal,
                                onOpenRecipe: () {
                                  final recipe = activeFeaturedMeal.recipe ??
                                      recipeProvider?.findById(
                                        activeFeaturedMeal.recipeId,
                                      );
                                  if (recipe == null) return;
                                  openRecipeDetail(
                                    context,
                                    RecipeDetailData.fromRecipe(recipe),
                                  );
                                },
                              ),
                      ),
                      const SizedBox(height: 22),

                      // Section 4 & 5: Koleksi Resep Live berdasarkan Tag
                      if (riceRecipes.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            l10n.homeRiceCollectionTitle,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 17.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: _RecipeCollectionBanner(
                            recipes: riceRecipes,
                            onOpenAll: () => _openCollectionTag('Olahan Nasi'),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                      if (lowCalRecipes.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            l10n.homeLowCalCollectionTitle,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 17.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: _RecipeCollectionBanner(
                            recipes: lowCalRecipes,
                            onOpenAll: () =>
                                _openCollectionTag('Rendah Kalori'),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScoredRecipe {
  const _ScoredRecipe({required this.recipe, required this.summary});

  final Recipe recipe;
  final IngredientMatchSummary? summary;
}

class _HomeSlotDisplay {
  const _HomeSlotDisplay({required this.time, required this.mealPlan});

  final String time;
  final MealPlan? mealPlan;

  bool get isFilled => mealPlan != null;

  String shortLabel(String emptyLabel) {
    final title = mealPlan?.recipe?.title ?? '';
    if (title.isEmpty) return emptyLabel;
    return title.length > 7 ? '${title.substring(0, 6)}...' : title;
  }
}

class _OnboardingPersonalizeCard extends StatelessWidget {
  const _OnboardingPersonalizeCard({
    required this.onAddIngredients,
    required this.onDismiss,
  });

  final VoidCallback onAddIngredients;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    maybeWatch<LocaleProvider>(context);
    final l10n = AppLocalizations.of(context);
    return Container(
      key: const Key('home_onboarding_card'),
      padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
      decoration: BoxDecoration(
        color: AppColors.blush,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.accent, width: 1.4),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.kitchen_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.onboardingTitle,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.onboardingBody,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    height: 1.38,
                  ),
                ),
                const SizedBox(height: 10),
                _CompactMaroonButton(
                  label: l10n.onboardingAction,
                  onTap: onAddIngredients,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.dismissGuideTooltip,
            onPressed: onDismiss,
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              Icons.close_rounded,
              size: 18,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeHeroPlaceholder extends StatelessWidget {
  const _HomeHeroPlaceholder({
    required this.isLoading,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final bool isLoading;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.blush,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        children: [
          if (isLoading)
            const CircularProgressIndicator()
          else
            const Icon(
              Icons.restaurant_menu_rounded,
              size: 42,
              color: AppColors.primary,
            ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 14),
            _CompactMaroonButton(label: actionLabel!, onTap: onAction!),
          ],
        ],
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.greeting,
    required this.todayLabel,
    required this.displayName,
    required this.avatarInitial,
    required this.hasNotifications,
    required this.onNotificationTap,
    required this.onAvatarTap,
    this.avatarUrl,
  });

  final String greeting;
  final String todayLabel;
  final String displayName;
  final String avatarInitial;
  final String? avatarUrl;
  final bool hasNotifications;
  final VoidCallback onNotificationTap;
  final VoidCallback onAvatarTap;

  @override
  Widget build(BuildContext context) {
    maybeWatch<LocaleProvider>(context);
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 16, 22),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Stack(
              children: [
                IconButton(
                  tooltip: l10n.notificationsTooltip,
                  onPressed: onNotificationTap,
                  icon: const Icon(
                    Icons.notifications_none_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
                if (hasNotifications)
                  Positioned(
                    right: 10,
                    top: 10,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.blush,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      greeting,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 16,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      todayLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.blush.withValues(alpha: 0.9),
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: onAvatarTap,
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.blush,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.85),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: avatarUrl != null
                        ? CachedNetworkImage(
                            imageUrl: avatarUrl!,
                            fit: BoxFit.cover,
                            alignment: Alignment.center,
                            placeholder: (_, _) => Center(
                              child: Text(
                                avatarInitial,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            errorWidget: (_, _, _) => Center(
                              child: Text(
                                avatarInitial,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          )
                        : Center(
                            child: Text(
                              avatarInitial,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroRecommendationCard extends StatelessWidget {
  const _HeroRecommendationCard({
    required this.controller,
    required this.activeIndex,
    required this.items,
    required this.hasPantryItems,
    required this.onPageChanged,
    required this.onPrevious,
    required this.onNext,
    required this.onCardTap,
  });

  final PageController controller;
  final int activeIndex;
  final List<_ScoredRecipe> items;
  final bool hasPantryItems;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final ValueChanged<_ScoredRecipe> onCardTap;

  @override
  Widget build(BuildContext context) {
    maybeWatch<LocaleProvider>(context);
    final l10n = AppLocalizations.of(context);
    final current = items[activeIndex];
    final recipe = current.recipe;
    final ingredientPreview = recipe.ingredients.isEmpty
        ? '-'
        : recipe.ingredients.take(5).map((i) => i.name).join(', ');
    final matchLine = hasPantryItems && current.summary != null
        ? l10n.heroMatchFromPantry(current.summary!.matchPercent)
        : l10n.heroPromptAddIngredients;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.blush,
        borderRadius: BorderRadius.circular(26),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          const SizedBox(height: 18),
          SizedBox(
            height: 196,
            child: PageView.builder(
              controller: controller,
              itemCount: items.length,
              onPageChanged: onPageChanged,
              itemBuilder: (context, index) {
                final item = items[index];
                final isSelected = index == activeIndex;

                return GestureDetector(
                  onTap: () => onCardTap(item),
                  child: Center(
                    child: AnimatedScale(
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOut,
                      scale: isSelected ? 1.0 : 0.62,
                      child: FoodPhotoCircle(
                        size: 182,
                        imageUrl: item.recipe.imageUrl,
                        fallbackColor: ExploreCatalog.fallbackColorForCategory(
                          item.recipe.category,
                        ),
                        fallbackIcon: ExploreCatalog.iconForCategory(
                          item.recipe.category,
                        ),
                        ringColor: AppColors.accent,
                        ringWidth: 5,
                        showInnerWhiteRim: true,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),

          // Navigasi panah kiri - titik indikator - panah kanan
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _TriangleArrowButton(
                direction: _ArrowDirection.left,
                tooltip: l10n.previousRecipeTooltip,
                onTap: onPrevious,
              ),
              const SizedBox(width: 14),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(items.length, (i) {
                  final active = i == activeIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4.5),
                    width: active ? 10 : 8.5,
                    height: active ? 10 : 8.5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: active ? AppColors.primary : AppColors.background,
                    ),
                  );
                }),
              ),
              const SizedBox(width: 14),
              _TriangleArrowButton(
                direction: _ArrowDirection.right,
                tooltip: l10n.nextRecipeTooltip,
                onTap: onNext,
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Judul & info singkat resep aktif
          Padding(
            padding: const EdgeInsets.fromLTRB(26, 0, 26, 22),
            child: Column(
              children: [
                Text(
                  recipe.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 18.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _RecipeInfoLine(
                        label: l10n.heroMainIngredientsLabel,
                        value: ingredientPreview,
                      ),
                      const SizedBox(height: 3),
                      _RecipeInfoLine(
                        label: l10n.heroTimeServingsLabel,
                        value:
                            '${l10n.formatCookTimeMinutes(recipe.cookTime)} • ${l10n.formatServings(recipe.servings)}',
                      ),
                      const SizedBox(height: 3),
                      _RecipeInfoLine(
                        label: l10n.heroStatusLabel,
                        value: matchLine,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecipeInfoLine extends StatelessWidget {
  const _RecipeInfoLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 12,
          height: 1.4,
        ),
        children: [
          TextSpan(
            text: label,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          TextSpan(text: value),
        ],
      ),
    );
  }
}

enum _ArrowDirection { left, right }

class _TriangleArrowButton extends StatelessWidget {
  const _TriangleArrowButton({
    required this.direction,
    required this.tooltip,
    required this.onTap,
  });

  final _ArrowDirection direction;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkResponse(
        onTap: onTap,
        radius: 22,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: SizedBox(
            width: 24,
            height: 22,
            child: CustomPaint(
              painter: _ChevronArrowPainter(
                isLeft: direction == _ArrowDirection.left,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChevronArrowPainter extends CustomPainter {
  const _ChevronArrowPainter({required this.isLeft, required this.color});

  final bool isLeft;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    if (isLeft) {
      path
        ..moveTo(size.width * 0.12, size.height * 0.5)
        ..lineTo(size.width * 0.88, size.height * 0.08)
        ..lineTo(size.width * 0.66, size.height * 0.5)
        ..lineTo(size.width * 0.88, size.height * 0.92)
        ..close();
    } else {
      path
        ..moveTo(size.width * 0.88, size.height * 0.5)
        ..lineTo(size.width * 0.12, size.height * 0.08)
        ..lineTo(size.width * 0.34, size.height * 0.5)
        ..lineTo(size.width * 0.12, size.height * 0.92)
        ..close();
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ChevronArrowPainter oldDelegate) {
    return oldDelegate.isLeft != isLeft || oldDelegate.color != color;
  }
}

class _HourlyMealSlotCard extends StatelessWidget {
  const _HourlyMealSlotCard({
    required this.slot,
    required this.isActive,
    required this.onTap,
  });

  final _HomeSlotDisplay slot;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    maybeWatch<LocaleProvider>(context);
    final l10n = AppLocalizations.of(context);
    final filled = slot.isFilled;

    return Material(
      color: filled ? AppColors.primary : AppColors.surface,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 74,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: isActive
                ? Border.all(color: AppColors.accent, width: 2)
                : (filled
                    ? null
                    : Border.all(
                        color: AppColors.border.withValues(alpha: 0.45),
                      )),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                slot.time,
                maxLines: 1,
                style: TextStyle(
                  color: filled ? Colors.white : AppColors.textPrimary,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                slot.shortLabel(l10n.homeEmptySlotShortLabel),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: filled ? AppColors.blush : AppColors.textSecondary,
                  fontSize: 11.5,
                  fontWeight: filled ? FontWeight.w500 : FontWeight.w400,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyTodayPlanCard extends StatelessWidget {
  const _EmptyTodayPlanCard({required this.onOpenMealPlan});

  final VoidCallback onOpenMealPlan;

  @override
  Widget build(BuildContext context) {
    maybeWatch<LocaleProvider>(context);
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.blush,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.calendar_today_rounded,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.homeEmptyTodayTitle,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  l10n.homeEmptyTodaySubtitle,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 11.5,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: _CompactMaroonButton(
                    label: l10n.setScheduleButton,
                    onTap: onOpenMealPlan,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturedMealCard extends StatelessWidget {
  const _FeaturedMealCard({
    required this.mealPlan,
    required this.onOpenRecipe,
  });

  final MealPlan mealPlan;
  final VoidCallback onOpenRecipe;

  @override
  Widget build(BuildContext context) {
    maybeWatch<LocaleProvider>(context);
    final l10n = AppLocalizations.of(context);
    final recipe = mealPlan.recipe;
    final title = recipe?.title ?? l10n.recipeFallbackTitle;
    final mealTypeText = l10n.mealTypeLabel(mealPlan.mealType);
    final description = recipe?.description ??
        l10n.scheduledMealDefaultDescription(
          mealPlan.effectiveTime,
          mealTypeText,
        );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.blush,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          FoodPhotoCircle(
            size: 76,
            imageUrl: recipe?.imageUrl,
            fallbackColor:
                ExploreCatalog.fallbackColorForCategory(recipe?.category),
            fallbackIcon: ExploreCatalog.iconForCategory(recipe?.category),
            ringColor: AppColors.background,
            ringWidth: 2,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text.rich(
                  TextSpan(
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 11.5,
                      height: 1.35,
                    ),
                    children: [
                      TextSpan(text: '$description '),
                      TextSpan(
                        text: '$mealTypeText • ${mealPlan.effectiveTime}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: _CompactMaroonButton(
                    label: l10n.seeRecipeButton,
                    onTap: onOpenRecipe,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecipeCollectionBanner extends StatelessWidget {
  const _RecipeCollectionBanner({
    required this.recipes,
    required this.onOpenAll,
  });

  final List<Recipe> recipes;
  final VoidCallback onOpenAll;

  @override
  Widget build(BuildContext context) {
    const thumbSize = 44.0;
    const overlapStep = 23.0;
    const badgeSize = 46.0;
    final shown = recipes.take(5).toList();
    final extra = recipes.length - shown.length;
    final extraLabel = extra > 0 ? '$extra+' : '${recipes.length}';
    final stackWidth = (shown.length * overlapStep) + badgeSize;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.blush,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: stackWidth,
                height: badgeSize,
                child: Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    for (var i = 0; i < shown.length; i++)
                      Positioned(
                        left: i * overlapStep,
                        child: FoodPhotoCircle(
                          size: thumbSize,
                          imageUrl: shown[i].imageUrl,
                          fallbackColor:
                              ExploreCatalog.fallbackColorForCategory(
                            shown[i].category,
                          ),
                          fallbackIcon: ExploreCatalog.iconForCategory(
                            shown[i].category,
                          ),
                          ringColor: AppColors.background,
                          ringWidth: 1.5,
                        ),
                      ),
                    Positioned(
                      left: shown.length * overlapStep,
                      child: Container(
                        width: badgeSize,
                        height: badgeSize,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.12),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            extraLabel,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          _CompactMaroonButton(
            label: AppLocalizations.of(context).seeAllButton,
            onTap: onOpenAll,
          ),
        ],
      ),
    );
  }
}

class _CompactMaroonButton extends StatelessWidget {
  const _CompactMaroonButton({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(7),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(7),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
