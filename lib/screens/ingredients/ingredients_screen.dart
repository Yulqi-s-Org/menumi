import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../core/explore_catalog.dart';
import '../../core/ingredient_matcher.dart';
import '../../core/provider_helpers.dart';
import '../../l10n/app_localizations.dart';
import '../../models/pantry_item.dart';
import '../../models/recipe.dart';
import '../../models/recipe_detail_data.dart';
import '../../providers/pantry_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/recipe_provider.dart';
import '../../widgets/food_photo.dart';
import '../../widgets/ingredient_form_sheet.dart';
import '../recipes/recipe_detail_screen.dart';

/// Halaman Bahan Saya / Insert Bahan sesuai desain `figma/Insert Bahan Page.png`.
/// Sepenuhnya terhubung ke [PantryProvider] & [RecipeProvider] (Supabase live)
/// dengan panduan & highlight untuk pengguna baru yang belum punya bahan.
class IngredientsScreen extends StatefulWidget {
  const IngredientsScreen({super.key});

  @override
  State<IngredientsScreen> createState() => _IngredientsScreenState();
}

class _IngredientsScreenState extends State<IngredientsScreen> {
  static const _collapsedLimit = 5;

  final _searchController = TextEditingController();
  final List<PantryItem> _localItems = [];
  String _query = '';
  String _selectedCategory = 'Semua';
  bool _isExpanded = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<PantryItem> _currentItems(PantryProvider? provider) =>
      provider?.items ?? _localItems;

  List<PantryItem> _filterItems(
    List<PantryItem> items,
    AppLocalizations l10n,
  ) {
    final normalized = _query.trim().toLowerCase();
    return items.where((item) {
      if (_selectedCategory != 'Semua' && item.category != _selectedCategory) {
        return false;
      }
      if (normalized.isNotEmpty) {
        final inName = item.name.toLowerCase().contains(normalized);
        final rawUnit = item.unit ?? '';
        final inUnit = rawUnit.toLowerCase().contains(normalized) ||
            l10n.unitLabel(rawUnit).toLowerCase().contains(normalized);
        final inCat = item.category.toLowerCase().contains(normalized) ||
            l10n
                .ingredientCategoryLabel(item.category)
                .toLowerCase()
                .contains(normalized);
        if (!inName && !inUnit && !inCat) return false;
      }
      return true;
    }).toList();
  }

  List<_CookableMatch> _computeCookableMatches(
    List<PantryItem> items,
    List<Recipe> recipes,
  ) {
    if (items.isEmpty || recipes.isEmpty) return const [];

    final ownedNames = items.map((e) => e.name).toList();
    final matches = recipes.map((recipe) {
      final summary = IngredientMatcher.evaluate(
        requiredIngredients: recipe.ingredients.map((i) => i.name).toList(),
        ownedIngredients: ownedNames,
      );
      return _CookableMatch(recipe: recipe, summary: summary);
    }).toList();

    matches.sort((a, b) {
      final byScore = b.summary.matchPercent.compareTo(a.summary.matchPercent);
      if (byScore != 0) return byScore;
      return a.summary.missingIngredients.length.compareTo(
        b.summary.missingIngredients.length,
      );
    });
    return matches.take(6).toList();
  }

  Future<void> _openIngredientForm({PantryItem? editingItem}) async {
    final result = await showModalBottomSheet<PantryItem>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusXL),
        ),
      ),
      builder: (_) => IngredientFormSheet(initialItem: editingItem),
    );

    if (result == null || !mounted) return;

    final provider = maybeRead<PantryProvider>(context);
    try {
      if (provider != null) {
        if (editingItem == null) {
          await provider.addItem(result);
        } else {
          await provider.updateItem(result);
        }
      } else {
        setState(() {
          if (editingItem == null) {
            _localItems.insert(0, result);
          } else {
            final idx = _localItems.indexWhere((i) => i.id == editingItem.id);
            if (idx != -1) {
              _localItems[idx] = result;
            }
          }
        });
      }
    } catch (_) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.saveIngredientError),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final qtyText = l10n.formatQuantityNumberUnit(result.quantity, result.unit);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            editingItem == null
                ? l10n.ingredientAddedMessage(
                    _displayName(result.name),
                    qtyText,
                  )
                : l10n.ingredientUpdatedMessage(
                    _displayName(result.name),
                    qtyText,
                  ),
          ),
        ),
      );
  }

  Future<void> _deleteItem(PantryItem item) async {
    final provider = maybeRead<PantryProvider>(context);
    int removedIndex = -1;

    if (provider != null) {
      try {
        final removed = await provider.deleteItem(item.id);
        if (removed == null) return;
        removedIndex = removed.index;
      } catch (_) {
        if (!mounted) return;
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.deleteIngredientError),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
    } else {
      removedIndex = _localItems.indexWhere((i) => i.id == item.id);
      if (removedIndex == -1) return;
      setState(() {
        _localItems.removeAt(removedIndex);
      });
    }

    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.ingredientDeletedMessage(_displayName(item.name))),
          action: SnackBarAction(
            label: l10n.undo,
            textColor: AppColors.blush,
            onPressed: () {
              if (!mounted) return;
              if (provider != null) {
                provider.restoreItem(removedIndex, item);
              } else {
                setState(() {
                  final targetIdx = removedIndex.clamp(0, _localItems.length);
                  _localItems.insert(targetIdx, item);
                });
              }
            },
          ),
        ),
      );
  }

  String _displayName(String raw) {
    return raw
        .trim()
        .split(' ')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  void _openRecipeDetail(_CookableMatch match) {
    openRecipeDetail(
      context,
      RecipeDetailData.fromRecipe(match.recipe),
    );
  }

  @override
  Widget build(BuildContext context) {
    maybeWatch<LocaleProvider>(context);
    final l10n = AppLocalizations.of(context);
    final pantryProvider = maybeWatch<PantryProvider>(context);
    final recipeProvider = maybeWatch<RecipeProvider>(context);
    final items = _currentItems(pantryProvider);
    final filtered = _filterItems(items, l10n);
    final hasMore = filtered.length > _collapsedLimit;
    final visibleItems = (!_isExpanded && hasMore)
        ? filtered.take(_collapsedLimit).toList()
        : filtered;
    final remainingCount = filtered.length - _collapsedLimit;
    final recommendations = _computeCookableMatches(
      items,
      recipeProvider?.recipes ?? const <Recipe>[],
    );
    final isEmptyPantry = items.isEmpty &&
        pantryProvider?.isLoading != true &&
        pantryProvider?.errorMessage == null;

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isEmptyPantry) ...[
            Container(
              key: const Key('fab_add_ingredient_hint'),
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: Colors.white, width: 1.4),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Text(
                l10n.addIngredientFabHint,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.2),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.28),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: FloatingActionButton(
              tooltip: l10n.addIngredientTooltip,
              elevation: 0,
              onPressed: () => _openIngredientForm(),
              child: const Icon(Icons.add_rounded, size: 32),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Header Maroon melengkung sesuai Insert Bahan Page.png
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(24),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.myIngredientsTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.totalIngredientsAvailable(items.length),
                      style: TextStyle(
                        color: AppColors.blush.withValues(alpha: 0.95),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Konten scrollable
          Expanded(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () async {
                await Future.wait([
                  if (pantryProvider != null) pantryProvider.load(),
                  if (recipeProvider != null) recipeProvider.load(),
                ]);
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 96),
                children: [
                  if (pantryProvider?.isLoading == true && items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (pantryProvider?.errorMessage != null &&
                      items.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.blush,
                        borderRadius: BorderRadius.circular(AppSizes.radiusL),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.wifi_off_rounded,
                            size: 40,
                            color: AppColors.primary,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            pantryProvider!.errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () => pantryProvider.load(),
                            child: Text(l10n.retry),
                          ),
                        ],
                      ),
                    )
                  else if (items.isEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: AppColors.blush,
                        borderRadius: BorderRadius.circular(AppSizes.radiusL),
                        border: Border.all(
                          color: AppColors.accent.withValues(alpha: 0.7),
                          width: 1.2,
                        ),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.kitchen_rounded,
                              size: 32,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            l10n.emptyPantryTitle,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.emptyPantryBody,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () => _openIngredientForm(),
                            icon: const Icon(Icons.add_rounded),
                            label: Text(l10n.addFirstIngredientButton),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      l10n.whatYouCanMakeTitle,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 18.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.blush.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        l10n.whatYouCanMakeEmptyHint,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 12.5,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ] else ...[
                    // Search Bar
                    _IngredientsSearchBar(
                      controller: _searchController,
                      hasQuery: _query.isNotEmpty,
                      onChanged: (value) => setState(() => _query = value),
                      onClear: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    ),
                    const SizedBox(height: 12),

                    // Chip Filter Kategori
                    SizedBox(
                      height: 36,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: AppConstants.ingredientCategories.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final category =
                              AppConstants.ingredientCategories[index];
                          final isSelected = category == _selectedCategory;
                          return Material(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.chipDark,
                            borderRadius: BorderRadius.circular(7),
                            child: InkWell(
                              onTap: () {
                                setState(() {
                                  _selectedCategory = category;
                                  _isExpanded = false;
                                });
                              },
                              borderRadius: BorderRadius.circular(7),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                child: Center(
                                  child: Text(
                                    l10n.ingredientCategoryLabel(category),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12.5,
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
                    const SizedBox(height: 16),

                    // Daftar Bahan atau Empty State Filter
                    if (visibleItems.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.blush,
                          borderRadius: BorderRadius.circular(AppSizes.radiusL),
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.kitchen_outlined,
                              size: 40,
                              color: AppColors.primary,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.ingredientsNotFoundTitle,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.ingredientsNotFoundSubtitle,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12.5,
                              ),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _query = '';
                                  _selectedCategory = 'Semua';
                                });
                              },
                              child: Text(l10n.resetFilterButton),
                            ),
                          ],
                        ),
                      )
                    else ...[
                      for (var i = 0; i < visibleItems.length; i++) ...[
                        if (i > 0) const SizedBox(height: 10),
                        _IngredientItemCard(
                          item: visibleItems[i],
                          displayName: _displayName(visibleItems[i].name),
                          onEdit: () =>
                              _openIngredientForm(editingItem: visibleItems[i]),
                          onDelete: () => _deleteItem(visibleItems[i]),
                        ),
                      ],

                      if (hasMore) ...[
                        const SizedBox(height: 12),
                        _ExpandIngredientsButton(
                          isExpanded: _isExpanded,
                          remainingCount: remainingCount,
                          onTap: () =>
                              setState(() => _isExpanded = !_isExpanded),
                        ),
                      ],
                    ],

                    const SizedBox(height: 24),

                    // Section: Yang Anda Bisa Buat
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Expanded(
                          child: Text(
                            l10n.whatYouCanMakeTitle,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 18.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            l10n.fromPantrySubtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.textSecondary
                                  .withValues(alpha: 0.9),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (recommendations.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.blush.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Text(
                          l10n.loadingRecipeRecommendations,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 12.5,
                          ),
                        ),
                      )
                    else
                      for (var i = 0; i < recommendations.length; i++) ...[
                        if (i > 0) const SizedBox(height: 10),
                        _CookableRecipeCard(
                          match: recommendations[i],
                          onOpenRecipe: () =>
                              _openRecipeDetail(recommendations[i]),
                        ),
                      ],
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CookableMatch {
  const _CookableMatch({
    required this.recipe,
    required this.summary,
  });

  final Recipe recipe;
  final IngredientMatchSummary summary;

  int get matchPercent => summary.matchPercent;
  List<String> get missing => summary.missingIngredients;
}

class _IngredientsSearchBar extends StatelessWidget {
  const _IngredientsSearchBar({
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
      borderSide: const BorderSide(color: AppColors.textPrimary, width: 1.2),
    );

    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
      decoration: InputDecoration(
        hintText: l10n.searchPantryHint,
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
                icon: const Icon(Icons.close_rounded, color: AppColors.primary),
              )
            : const Icon(
                Icons.search_rounded,
                color: AppColors.textPrimary,
                size: 22,
              ),
      ),
    );
  }
}

class _IngredientItemCard extends StatelessWidget {
  const _IngredientItemCard({
    required this.item,
    required this.displayName,
    required this.onEdit,
    required this.onDelete,
  });

  final PantryItem item;
  final String displayName;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    maybeWatch<LocaleProvider>(context);
    final l10n = AppLocalizations.of(context);
    final qtyText = l10n.formatQuantityNumberUnit(item.quantity, item.unit);
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 8, 12),
      decoration: BoxDecoration(
        color: AppColors.blush,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  qtyText.isEmpty
                      ? l10n.ingredientCategoryLabel(item.category)
                      : qtyText,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.editItemTooltip(displayName),
            onPressed: onEdit,
            icon: const Icon(
              Icons.edit_outlined,
              color: AppColors.primary,
              size: 20,
            ),
            visualDensity: VisualDensity.compact,
          ),
          IconButton(
            tooltip: l10n.deleteItemTooltip(displayName),
            onPressed: onDelete,
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.primary,
              size: 20,
            ),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

class _ExpandIngredientsButton extends StatelessWidget {
  const _ExpandIngredientsButton({
    required this.isExpanded,
    required this.remainingCount,
    required this.onTap,
  });

  final bool isExpanded;
  final int remainingCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    maybeWatch<LocaleProvider>(context);
    final l10n = AppLocalizations.of(context);
    final label = isExpanded
        ? l10n.showLessIngredients
        : l10n.showMoreIngredients(remainingCount);

    return Material(
      color: AppColors.blush.withValues(alpha: 0.72),
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.45),
              width: 1.1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                isExpanded
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                color: AppColors.primary,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CookableRecipeCard extends StatelessWidget {
  const _CookableRecipeCard({
    required this.match,
    required this.onOpenRecipe,
  });

  final _CookableMatch match;
  final VoidCallback onOpenRecipe;

  @override
  Widget build(BuildContext context) {
    maybeWatch<LocaleProvider>(context);
    final l10n = AppLocalizations.of(context);
    final ingredientsText =
        match.recipe.ingredients.take(3).map((i) => i.name).join(', ');
    final matchHint = match.missing.isEmpty
        ? l10n.match100Percent
        : l10n.matchPercentWithMissing(match.matchPercent, match.missing.length);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.blush,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          FoodPhotoCircle(
            size: 56,
            imageUrl: match.recipe.imageUrl,
            fallbackColor: ExploreCatalog.fallbackColorForCategory(
              match.recipe.category,
            ),
            fallbackIcon: ExploreCatalog.iconForCategory(
              match.recipe.category,
            ),
            ringColor: AppColors.primary,
            ringWidth: 1.8,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  match.recipe.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  ingredientsText,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 11.5,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  matchHint,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(99),
            child: InkWell(
              onTap: onOpenRecipe,
              borderRadius: BorderRadius.circular(99),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                child: Text(
                  l10n.seeRecipeButton,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
