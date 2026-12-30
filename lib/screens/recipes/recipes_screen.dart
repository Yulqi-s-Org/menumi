import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../core/explore_catalog.dart';
import '../../core/ingredient_matcher.dart';
import '../../core/provider_helpers.dart';
import '../../l10n/app_localizations.dart';
import '../../models/recipe.dart';
import '../../models/recipe_detail_data.dart';
import '../../providers/pantry_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/recipe_provider.dart';
import '../../widgets/explore_recipe_card.dart';
import '../../widgets/food_photo.dart';
import 'recipe_detail_screen.dart';

enum _ExploreSortMode { recommended, fastest, highestMatch }

/// Halaman Explore / Daftar Resep sesuai desain `figma/Explore Page.png`,
/// menampilkan katalog live Supabase dengan pencarian, filter tag/favorit,
/// shortcut kategori, serta skor kecocokan dinamis melalui [IngredientMatcher].
class RecipesScreen extends StatefulWidget {
  const RecipesScreen({super.key});

  @override
  State<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String? _selectedTag;
  ExploreShortcutType? _selectedShortcut;
  _ExploreSortMode _sortMode = _ExploreSortMode.recommended;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasActiveFilter =>
      _query.trim().isNotEmpty ||
      _selectedTag != null ||
      _selectedShortcut != null ||
      _sortMode != _ExploreSortMode.recommended;

  int? _computeMatchPercent(Recipe recipe, List<String> ownedNames) {
    if (ownedNames.isEmpty) return null;
    return IngredientMatcher.evaluate(
      requiredIngredients: recipe.ingredients.map((i) => i.name).toList(),
      ownedIngredients: ownedNames,
    ).matchPercent;
  }

  List<Recipe> _filteredRecipes(
    List<Recipe> allRecipes,
    List<String> ownedNames,
    RecipeProvider? recipeProvider,
    AppLocalizations l10n,
  ) {
    final normalizedQuery = _query.trim().toLowerCase();

    final matches = allRecipes.where((recipe) {
      final isFav = recipeProvider?.isFavorite(recipe.id) ?? false;

      if (_selectedTag != null) {
        if (_selectedTag == ExploreCatalog.favoriteTag) {
          if (!isFav) return false;
        } else if (!recipe.tags.contains(_selectedTag)) {
          return false;
        }
      }
      if (_selectedShortcut != null &&
          !ExploreCatalog.matchesShortcut(
            recipe,
            _selectedShortcut!,
            matchPercent: _computeMatchPercent(recipe, ownedNames),
            isFavorite: isFav,
          )) {
        return false;
      }
      if (normalizedQuery.isNotEmpty) {
        final inTitle = recipe.title.toLowerCase().contains(normalizedQuery);
        final inDesc =
            (recipe.description ?? '').toLowerCase().contains(normalizedQuery);
        final inTags = recipe.tags.any(
          (t) =>
              t.toLowerCase().contains(normalizedQuery) ||
              l10n.exploreTagLabel(t).toLowerCase().contains(normalizedQuery),
        );
        final rawCat = recipe.category ?? '';
        final inCategory = rawCat.toLowerCase().contains(normalizedQuery) ||
            l10n
                .recipeCategoryLabel(recipe.category)
                .toLowerCase()
                .contains(normalizedQuery);
        final inIngredients = recipe.ingredients.any(
          (i) => i.name.toLowerCase().contains(normalizedQuery),
        );
        if (!inTitle && !inDesc && !inTags && !inCategory && !inIngredients) {
          return false;
        }
      }
      return true;
    }).toList();

    switch (_sortMode) {
      case _ExploreSortMode.recommended:
        break;
      case _ExploreSortMode.fastest:
        matches.sort(
          (a, b) => (a.cookTime ?? 999).compareTo(b.cookTime ?? 999),
        );
      case _ExploreSortMode.highestMatch:
        matches.sort(
          (a, b) => (_computeMatchPercent(b, ownedNames) ?? -1)
              .compareTo(_computeMatchPercent(a, ownedNames) ?? -1),
        );
    }

    return matches;
  }

  List<String> _sectionTitles(List<Recipe> allRecipes) {
    final present = allRecipes
        .map((r) => r.category ?? 'Menu Pilihan')
        .toSet();
    final ordered = <String>[
      for (final section in ExploreCatalog.sectionOrder)
        if (present.contains(section)) section,
    ];
    for (final extra in present) {
      if (!ordered.contains(extra)) ordered.add(extra);
    }
    return ordered;
  }

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _query = '';
      _selectedTag = null;
      _selectedShortcut = null;
      _sortMode = _ExploreSortMode.recommended;
    });
  }

  void _openSortSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusL),
        ),
      ),
      builder: (sheetContext) {
        final l10n = AppLocalizations.of(sheetContext);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.sortSheetTitle,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                _SortOptionTile(
                  label: l10n.sortRecommended,
                  selected: _sortMode == _ExploreSortMode.recommended,
                  onTap: () {
                    setState(() => _sortMode = _ExploreSortMode.recommended);
                    Navigator.of(sheetContext).pop();
                  },
                ),
                _SortOptionTile(
                  label: l10n.sortFastest,
                  selected: _sortMode == _ExploreSortMode.fastest,
                  onTap: () {
                    setState(() => _sortMode = _ExploreSortMode.fastest);
                    Navigator.of(sheetContext).pop();
                  },
                ),
                _SortOptionTile(
                  label: l10n.sortHighestMatch,
                  selected: _sortMode == _ExploreSortMode.highestMatch,
                  onTap: () {
                    setState(() => _sortMode = _ExploreSortMode.highestMatch);
                    Navigator.of(sheetContext).pop();
                  },
                ),
                if (_hasActiveFilter) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        _resetFilters();
                      },
                      child: Text(l10n.resetAllFilters),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  void _openRecipePreview(Recipe recipe, List<String> ownedNames) {
    final l10n = AppLocalizations.of(context);
    final summary = IngredientMatcher.evaluate(
      requiredIngredients: recipe.ingredients.map((i) => i.name).toList(),
      ownedIngredients: ownedNames,
    );
    final hasPantry = ownedNames.isNotEmpty;
    final cookTimeText = l10n.formatCookTimeMinutes(recipe.cookTime);
    final servingsText = l10n.formatServings(recipe.servings);
    final metaLine = hasPantry
        ? '$cookTimeText • $servingsText • ${l10n.matchBadge(summary.matchPercent)}'
        : '$cookTimeText • $servingsText';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusXL),
        ),
      ),
      builder: (sheetContext) {
        final sheetL10n = AppLocalizations.of(sheetContext);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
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
                const SizedBox(height: 16),
                Row(
                  children: [
                    FoodPhotoCircle(
                      size: 72,
                      imageUrl: recipe.imageUrl,
                      fallbackColor: ExploreCatalog.fallbackColorForCategory(
                        recipe.category,
                      ),
                      fallbackIcon: ExploreCatalog.iconForCategory(
                        recipe.category,
                      ),
                      ringColor: AppColors.accent,
                      ringWidth: 3,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            recipe.title,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            metaLine,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  recipe.description ?? sheetL10n.defaultRecipeDescription,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13.5,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.blush,
                    borderRadius: BorderRadius.circular(AppSizes.radius),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sheetL10n.previewMainIngredientsTitle,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      for (final ingredient in recipe.ingredients.take(6))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            children: [
                              Icon(
                                !hasPantry ||
                                        summary.isIngredientAvailable(
                                          ingredient.name,
                                        )
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                size: 15,
                                color: !hasPantry ||
                                        summary.isIngredientAvailable(
                                          ingredient.name,
                                        )
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  ingredient.quantityText == null ||
                                          ingredient.quantityText!
                                              .trim()
                                              .isEmpty
                                      ? ingredient.name
                                      : '${ingredient.name} (${ingredient.quantityText})',
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        child: Text(sheetL10n.close),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(sheetContext).pop();
                          openRecipeDetail(
                            context,
                            RecipeDetailData.fromRecipe(recipe),
                          );
                        },
                        child: Text(sheetL10n.viewDetailsButton),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    maybeWatch<LocaleProvider>(context);
    final l10n = AppLocalizations.of(context);
    final pantryProvider = maybeWatch<PantryProvider>(context);
    final recipeProvider = maybeWatch<RecipeProvider>(context);
    final pendingTag = recipeProvider?.consumePendingTagFilter();
    if (pendingTag != null && pendingTag != _selectedTag) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() {
          _selectedTag = pendingTag;
          _selectedShortcut = null;
        });
      });
    }

    final ownedNames = pantryProvider?.rawOwnedNames ?? const <String>[];
    final allRecipes = recipeProvider?.recipes ?? const <Recipe>[];
    final filtered =
        _filteredRecipes(allRecipes, ownedNames, recipeProvider, l10n);
    final sections = _sectionTitles(allRecipes);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async => recipeProvider?.load(),
          child: CustomScrollView(
            slivers: [
              // 1. Search bar + Tag chips + 4 Circular shortcuts
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ExploreSearchBar(
                        controller: _searchController,
                        hasQuery: _query.isNotEmpty,
                        onChanged: (value) => setState(() => _query = value),
                        onClear: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
                      const SizedBox(height: 12),
                      _TagFilterRow(
                        tags: ExploreCatalog.filterTags,
                        selectedTag: _selectedTag,
                        hasActiveSort:
                            _sortMode != _ExploreSortMode.recommended,
                        onSelectTag: (tag) {
                          setState(() {
                            _selectedTag = _selectedTag == tag ? null : tag;
                          });
                        },
                        onSortTap: _openSortSheet,
                      ),
                      const SizedBox(height: 18),
                      _CategoryShortcutsRow(
                        shortcuts: ExploreCatalog.shortcuts,
                        selectedType: _selectedShortcut,
                        onSelect: (type) {
                          setState(() {
                            _selectedShortcut =
                                _selectedShortcut == type ? null : type;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),

              if (recipeProvider?.isLoading == true && allRecipes.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (recipeProvider?.errorMessage != null &&
                  allRecipes.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.blush,
                        borderRadius: BorderRadius.circular(AppSizes.radiusL),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.wifi_off_rounded,
                            size: 46,
                            color: AppColors.primary,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            recipeProvider!.errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13.5,
                            ),
                          ),
                          const SizedBox(height: 14),
                          ElevatedButton(
                            onPressed: () => recipeProvider.load(),
                            child: Text(l10n.retry),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else if (_hasActiveFilter) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.showingRecipeCount(filtered.length),
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: _resetFilters,
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                          ),
                          child: Text(l10n.reset),
                        ),
                      ],
                    ),
                  ),
                ),
                if (filtered.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppColors.blush,
                          borderRadius: BorderRadius.circular(AppSizes.radiusL),
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.search_off_rounded,
                              size: 46,
                              color: AppColors.primary,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              l10n.recipesNotFoundTitle,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _selectedShortcut ==
                                          ExploreShortcutType.readyFromPantry &&
                                      ownedNames.isEmpty
                                  ? l10n.recipesNotFoundNeedPantryHint
                                  : l10n.recipesNotFoundFilterHint,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 14),
                            ElevatedButton(
                              onPressed: _resetFilters,
                              child: Text(l10n.resetFilterButton),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
                    sliver: SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.96,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final recipe = filtered[index];
                          return ExploreRecipeCard(
                            recipe: recipe,
                            matchPercent:
                                _computeMatchPercent(recipe, ownedNames),
                            isFavorite:
                                recipeProvider?.isFavorite(recipe.id) ?? false,
                            onTap: () =>
                                _openRecipePreview(recipe, ownedNames),
                          );
                        },
                        childCount: filtered.length,
                      ),
                    ),
                  ),
              ] else ...[
                for (final sectionTitle in sections) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
                      child: Text(
                        l10n.recipeCategoryLabel(sectionTitle),
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
                    sliver: _buildSectionGrid(
                      sectionTitle,
                      allRecipes,
                      ownedNames,
                      recipeProvider,
                    ),
                  ),
                ],
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  SliverGrid _buildSectionGrid(
    String sectionTitle,
    List<Recipe> allRecipes,
    List<String> ownedNames,
    RecipeProvider? recipeProvider,
  ) {
    final sectionItems = allRecipes
        .where((recipe) => (recipe.category ?? 'Menu Pilihan') == sectionTitle)
        .toList();

    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.96,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final recipe = sectionItems[index];
          return ExploreRecipeCard(
            recipe: recipe,
            matchPercent: _computeMatchPercent(recipe, ownedNames),
            isFavorite: recipeProvider?.isFavorite(recipe.id) ?? false,
            onTap: () => _openRecipePreview(recipe, ownedNames),
          );
        },
        childCount: sectionItems.length,
      ),
    );
  }
}

class _ExploreSearchBar extends StatelessWidget {
  const _ExploreSearchBar({
    required this.controller,
    required this.hasQuery,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final bool hasQuery;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    maybeWatch<LocaleProvider>(context);
    final l10n = AppLocalizations.of(context);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(28),
      borderSide: const BorderSide(color: AppColors.textPrimary, width: 1.4),
    );

    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
      decoration: InputDecoration(
        hintText: l10n.exploreSearchHint,
        hintStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 14,
        ),
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 12,
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: AppColors.primary, width: 1.8),
        ),
        suffixIcon: hasQuery
            ? IconButton(
                tooltip: l10n.clearSearchTooltip,
                onPressed: onClear,
                icon: const Icon(
                  Icons.close_rounded,
                  color: AppColors.primary,
                ),
              )
            : const Icon(
                Icons.search_rounded,
                color: AppColors.textPrimary,
                size: 24,
              ),
      ),
    );
  }
}

class _TagFilterRow extends StatelessWidget {
  const _TagFilterRow({
    required this.tags,
    required this.selectedTag,
    required this.hasActiveSort,
    required this.onSelectTag,
    required this.onSortTap,
  });

  final List<String> tags;
  final String? selectedTag;
  final bool hasActiveSort;
  final ValueChanged<String> onSelectTag;
  final VoidCallback onSortTap;

  @override
  Widget build(BuildContext context) {
    maybeWatch<LocaleProvider>(context);
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: tags.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final tag = tags[index];
                final selected = tag == selectedTag;
                return Material(
                  color: selected ? AppColors.primary : AppColors.chipDark,
                  borderRadius: BorderRadius.circular(7),
                  child: InkWell(
                    onTap: () => onSelectTag(tag),
                    borderRadius: BorderRadius.circular(7),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Center(
                        child: Text(
                          l10n.exploreTagLabel(tag),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(width: 8),
        Tooltip(
          message: l10n.sortRecipesTooltip,
          child: InkWell(
            onTap: onSortTap,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: SizedBox(
                width: 24,
                height: 22,
                child: CustomPaint(
                  painter: _FilterBarsPainter(
                    color: hasActiveSort
                        ? AppColors.primary
                        : AppColors.chipDark,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FilterBarsPainter extends CustomPainter {
  const _FilterBarsPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    const barHeight = 4.6;
    const radius = Radius.circular(1.8);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 1, size.width, barHeight),
        radius,
      ),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, size.height * 0.40, size.width * 0.68, barHeight),
        radius,
      ),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, size.height * 0.78, size.width * 0.40, barHeight),
        radius,
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _FilterBarsPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _CategoryShortcutsRow extends StatelessWidget {
  const _CategoryShortcutsRow({
    required this.shortcuts,
    required this.selectedType,
    required this.onSelect,
  });

  final List<ExploreShortcut> shortcuts;
  final ExploreShortcutType? selectedType;
  final ValueChanged<ExploreShortcutType> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < shortcuts.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: _ShortcutCircleItem(
              shortcut: shortcuts[i],
              isSelected: shortcuts[i].type == selectedType,
              onTap: () => onSelect(shortcuts[i].type),
            ),
          ),
        ],
      ],
    );
  }
}

class _ShortcutCircleItem extends StatelessWidget {
  const _ShortcutCircleItem({
    required this.shortcut,
    required this.isSelected,
    required this.onTap,
  });

  final ExploreShortcut shortcut;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              duration: const Duration(milliseconds: 180),
              scale: isSelected ? 1.05 : 1.0,
              child: FoodPhotoCircle(
                size: 68,
                imageUrl: shortcut.imageUrl,
                fallbackColor: shortcut.fallbackColor,
                fallbackIcon: shortcut.icon,
                ringColor: isSelected ? AppColors.primary : AppColors.accent,
                ringWidth: isSelected ? 3.8 : 2.8,
                showInnerWhiteRim: isSelected,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              AppLocalizations.of(context).exploreShortcutLabel(shortcut.type),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isSelected ? AppColors.primary : AppColors.accent,
                fontSize: 10.5,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SortOptionTile extends StatelessWidget {
  const _SortOptionTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        label,
        style: TextStyle(
          color: selected ? AppColors.primary : AppColors.textPrimary,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      trailing: selected
          ? const Icon(Icons.check_circle_rounded, color: AppColors.primary)
          : const Icon(Icons.circle_outlined, color: AppColors.border),
      onTap: onTap,
    );
  }
}
