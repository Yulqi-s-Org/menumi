import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../core/explore_catalog.dart';
import '../../core/provider_helpers.dart';
import '../../l10n/app_localizations.dart';
import '../../models/meal_plan.dart';
import '../../models/recipe_detail_data.dart';
import '../../providers/meal_plan_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/recipe_provider.dart';
import '../../widgets/add_meal_plan_sheet.dart';
import '../../widgets/food_photo.dart';
import '../recipes/recipe_detail_screen.dart';

/// Halaman Rencana Makan / Meal Plan sesuai desain `figma/Jadwal Page.png`,
/// terhubung penuh ke [MealPlanProvider] & Supabase.
class MealPlanScreen extends StatefulWidget {
  const MealPlanScreen({super.key});

  @override
  State<MealPlanScreen> createState() => _MealPlanScreenState();
}

class _MealPlanScreenState extends State<MealPlanScreen> {
  late DateTime _weekStart;
  late DateTime _selectedDate;
  final List<MealPlan> _localEntries = [];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _weekStart = _selectedDate.subtract(
      Duration(days: _selectedDate.weekday - 1),
    );
  }

  List<DateTime> get _weekDates =>
      List.generate(7, (i) => _weekStart.add(Duration(days: i)));

  String get _selectedDateKey => MealPlan.formatDbDate(_selectedDate);

  bool get _isTodaySelected {
    final now = DateTime.now();
    return _selectedDate.year == now.year &&
        _selectedDate.month == now.month &&
        _selectedDate.day == now.day;
  }

  List<MealPlan> _currentEntries(MealPlanProvider? provider) =>
      provider?.entries ?? _localEntries;

  bool _hasMealsOnDate(DateTime date, List<MealPlan> entries) {
    final key = MealPlan.formatDbDate(date);
    return entries.any((e) => e.dateKey == key);
  }

  List<MealPlan> _entriesForSlot(MealType slot, List<MealPlan> entries) {
    final list = entries
        .where((e) => e.dateKey == _selectedDateKey && e.mealType == slot)
        .toList();
    list.sort((a, b) => a.effectiveTime.compareTo(b.effectiveTime));
    return list;
  }

  void _shiftWeek(int weekDelta) {
    setState(() {
      _weekStart = _weekStart.add(Duration(days: 7 * weekDelta));
      _selectedDate = _selectedDate.add(Duration(days: 7 * weekDelta));
    });
  }

  void _jumpToToday() {
    final now = DateTime.now();
    setState(() {
      _selectedDate = DateTime(now.year, now.month, now.day);
      _weekStart = _selectedDate.subtract(
        Duration(days: _selectedDate.weekday - 1),
      );
    });
  }

  void _openEntryDetail(MealPlan entry) {
    final recipeProvider = maybeRead<RecipeProvider>(context);
    final recipe = entry.recipe ?? recipeProvider?.findById(entry.recipeId);
    if (recipe == null) return;
    openRecipeDetail(context, RecipeDetailData.fromRecipe(recipe));
  }

  Future<void> _openAddMenuSheet(MealType slot) async {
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
        initialDate: _selectedDate,
        initialSlot: slot,
      ),
    );

    if (created == null || !mounted) return;

    final provider = maybeRead<MealPlanProvider>(context);
    try {
      if (provider != null) {
        await provider.addEntry(created);
      } else {
        setState(() {
          _localEntries.add(created);
        });
      }
    } catch (_) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.saveMealPlanError),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final title = created.recipe?.title ?? l10n.recipeFallbackTitle;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            l10n.mealPlanScheduledMessage(
              title,
              l10n.mealTypeLabel(created.mealType),
              created.effectiveTime,
            ),
          ),
        ),
      );
  }

  Future<void> _deleteEntry(MealPlan entry) async {
    final provider = maybeRead<MealPlanProvider>(context);
    int removedIndex = -1;

    if (provider != null) {
      try {
        final removed = await provider.deleteEntry(entry.id);
        if (removed == null) return;
        removedIndex = removed.index;
      } catch (_) {
        if (!mounted) return;
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.deleteMealPlanError),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
    } else {
      removedIndex = _localEntries.indexWhere((e) => e.id == entry.id);
      if (removedIndex == -1) return;
      setState(() {
        _localEntries.removeAt(removedIndex);
      });
    }

    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final title = entry.recipe?.title ?? l10n.recipeFallbackTitle;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            l10n.mealPlanRemovedMessage(
              title,
              l10n.mealTypeLabel(entry.mealType),
            ),
          ),
          action: SnackBarAction(
            label: l10n.undo,
            textColor: AppColors.blush,
            onPressed: () {
              if (!mounted) return;
              if (provider != null) {
                provider.restoreEntry(removedIndex, entry);
              } else {
                setState(() {
                  final target = removedIndex.clamp(0, _localEntries.length);
                  _localEntries.insert(target, entry);
                });
              }
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    maybeWatch<LocaleProvider>(context);
    final l10n = AppLocalizations.of(context);
    final mealPlanProvider = maybeWatch<MealPlanProvider>(context);
    final entries = _currentEntries(mealPlanProvider);
    final weekDates = _weekDates;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async => mealPlanProvider?.load(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
            children: [
              // Header: Rencana Makan + Bulan/Tahun + navigasi minggu
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      l10n.mealPlanTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.previousWeekTooltip,
                    onPressed: () => _shiftWeek(-1),
                    icon: const Icon(
                      Icons.chevron_left_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints:
                        const BoxConstraints(minWidth: 28, minHeight: 28),
                  ),
                  Text(
                    l10n.formatMonthYear(_selectedDate),
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.nextWeekTooltip,
                    onPressed: () => _shiftWeek(1),
                    icon: const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints:
                        const BoxConstraints(minWidth: 28, minHeight: 28),
                  ),
                ],
              ),
              if (!_isTodaySelected) ...[
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _jumpToToday,
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    icon: const Icon(Icons.today_rounded, size: 16),
                    label: Text(l10n.backToTodayButton),
                  ),
                ),
              ],
              const SizedBox(height: 16),

              // Pemilih Minggu
              Row(
                children: [
                  for (var i = 0; i < weekDates.length; i++) ...[
                    if (i > 0) const SizedBox(width: 6),
                    Expanded(
                      child: _WeekDayPill(
                        dayShort: l10n.shortWeekdays[weekDates[i].weekday - 1],
                        dayNumber: weekDates[i].day,
                        isSelected:
                            MealPlan.formatDbDate(weekDates[i]) ==
                                _selectedDateKey,
                        hasMeals: _hasMealsOnDate(weekDates[i], entries),
                        onTap: () =>
                            setState(() => _selectedDate = weekDates[i]),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 24),

              if (mealPlanProvider?.isLoading == true && entries.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (mealPlanProvider?.errorMessage != null &&
                  entries.isEmpty)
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
                        mealPlanProvider!.errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => mealPlanProvider.load(),
                        child: Text(l10n.retry),
                      ),
                    ],
                  ),
                )
              else ...[
                // 3 Slot Waktu Makan: Sarapan, Makan Siang, Makan Malam
                for (final slot in MealType.values) ...[
                  _MealSlotSection(
                    slot: slot,
                    entries: _entriesForSlot(slot, entries),
                    onAddTap: () => _openAddMenuSheet(slot),
                    onTapEntry: _openEntryDetail,
                    onDeleteEntry: _deleteEntry,
                  ),
                  const SizedBox(height: 22),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _WeekDayPill extends StatelessWidget {
  const _WeekDayPill({
    required this.dayShort,
    required this.dayNumber,
    required this.isSelected,
    required this.hasMeals,
    required this.onTap,
  });

  final String dayShort;
  final int dayNumber;
  final bool isSelected;
  final bool hasMeals;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.primary : AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: isSelected
                ? null
                : Border.all(
                    color: AppColors.border.withValues(alpha: 0.4),
                  ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                dayShort,
                maxLines: 1,
                style: TextStyle(
                  color: isSelected
                      ? AppColors.blush
                      : AppColors.textPrimary.withValues(alpha: 0.8),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$dayNumber',
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                width: 4.5,
                height: 4.5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: hasMeals
                      ? (isSelected ? AppColors.blush : AppColors.primary)
                      : Colors.transparent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MealSlotSection extends StatelessWidget {
  const _MealSlotSection({
    required this.slot,
    required this.entries,
    required this.onAddTap,
    required this.onTapEntry,
    required this.onDeleteEntry,
  });

  final MealType slot;
  final List<MealPlan> entries;
  final VoidCallback onAddTap;
  final ValueChanged<MealPlan> onTapEntry;
  final ValueChanged<MealPlan> onDeleteEntry;

  @override
  Widget build(BuildContext context) {
    maybeWatch<LocaleProvider>(context);
    final l10n = AppLocalizations.of(context);
    final slotLabel = l10n.mealTypeLabel(slot);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                slotLabel,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (entries.isNotEmpty)
              TextButton.icon(
                onPressed: onAddTap,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                icon: const Icon(Icons.add_rounded, size: 17),
                label: Text(l10n.addButton),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (entries.isEmpty)
          _DashedEmptySlotCard(
            buttonLabel: l10n.addMenuForSlot(slotLabel),
            onTap: onAddTap,
          )
        else ...[
          for (var i = 0; i < entries.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            _ScheduledMealCard(
              entry: entries[i],
              onTap: () => onTapEntry(entries[i]),
              onDelete: () => onDeleteEntry(entries[i]),
            ),
          ],
        ],
      ],
    );
  }
}

class _ScheduledMealCard extends StatelessWidget {
  const _ScheduledMealCard({
    required this.entry,
    required this.onTap,
    required this.onDelete,
  });

  final MealPlan entry;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    maybeWatch<LocaleProvider>(context);
    final l10n = AppLocalizations.of(context);
    final recipe = entry.recipe;
    final title = recipe?.title ?? l10n.recipeFallbackTitle;
    final cookTimeLabel = l10n.formatCookTimeShort(recipe?.cookTime);

    return Material(
      color: AppColors.blush,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
          child: Row(
            children: [
              FoodPhotoCircle(
                size: 56,
                imageUrl: recipe?.imageUrl,
                fallbackColor:
                    ExploreCatalog.fallbackColorForCategory(recipe?.category),
                fallbackIcon: ExploreCatalog.iconForCategory(recipe?.category),
                ringColor: AppColors.primary,
                ringWidth: 1.8,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(
                          Icons.schedule_outlined,
                          size: 14,
                          color: AppColors.textPrimary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          cookTimeLabel,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                entry.effectiveTime,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 2),
              IconButton(
                tooltip: l10n.deleteItemTooltip(title),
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
        ),
      ),
    );
  }
}

class _DashedEmptySlotCard extends StatelessWidget {
  const _DashedEmptySlotCard({
    required this.buttonLabel,
    required this.onTap,
  });

  final String buttonLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedRoundedRectPainter(
        color: AppColors.primary.withValues(alpha: 0.45),
        radius: 18,
      ),
      child: Container(
        width: double.infinity,
        height: 92,
        decoration: BoxDecoration(
          color: AppColors.blush.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Center(
          child: Material(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(99),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(99),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    buttonLabel,
                    maxLines: 1,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedRoundedRectPainter extends CustomPainter {
  const _DashedRoundedRectPainter({
    required this.color,
    required this.radius,
  });

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);

    const dashWidth = 6.0;
    const dashSpace = 4.5;

    for (final ui.PathMetric metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRoundedRectPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.radius != radius;
  }
}
