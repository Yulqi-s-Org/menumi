import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/explore_catalog.dart';
import '../core/provider_helpers.dart';
import '../models/meal_plan.dart';
import '../models/recipe.dart';
import '../providers/recipe_provider.dart';
import 'food_photo.dart';

/// Bottom sheet untuk menjadwalkan resep live dari Supabase ke tanggal & slot waktu makan.
class AddMealPlanSheet extends StatefulWidget {
  const AddMealPlanSheet({
    super.key,
    required this.initialDate,
    required this.initialSlot,
    this.preselectedRecipe,
    this.allowDateChange = false,
  });

  final DateTime initialDate;
  final MealType initialSlot;
  final Recipe? preselectedRecipe;
  final bool allowDateChange;

  @override
  State<AddMealPlanSheet> createState() => _AddMealPlanSheetState();
}

class _AddMealPlanSheetState extends State<AddMealPlanSheet> {
  static const _fullDays = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];
  static const _months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  final _searchController = TextEditingController();
  late MealType _selectedSlot;
  late String _selectedTime;
  late DateTime _selectedDate;
  Recipe? _selectedRecipe;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _selectedSlot = widget.initialSlot;
    _selectedTime = widget.initialSlot.defaultTime;
    _selectedDate = DateTime(
      widget.initialDate.year,
      widget.initialDate.month,
      widget.initialDate.day,
    );
    _selectedRecipe = widget.preselectedRecipe;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatDateLabel(DateTime date) =>
      '${_fullDays[date.weekday - 1]}, ${date.day} ${_months[date.month - 1]} ${date.year}';

  void _onSlotChanged(MealType slot) {
    setState(() {
      _selectedSlot = slot;
      _selectedTime = slot.defaultTime;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedDate = DateTime(picked.year, picked.month, picked.day);
    });
  }

  void _submit(Recipe? fallbackRecipe) {
    final recipe = _selectedRecipe ?? fallbackRecipe;
    if (recipe == null) return;

    final draft = MealPlan(
      id: 'mp-${DateTime.now().microsecondsSinceEpoch}',
      userId: '',
      recipeId: recipe.id,
      date: _selectedDate,
      mealType: _selectedSlot,
      scheduledTime: _selectedTime,
      recipe: recipe,
    );
    Navigator.of(context).pop(draft);
  }

  @override
  Widget build(BuildContext context) {
    final recipeProvider = maybeWatch<RecipeProvider>(context);
    final allRecipes = recipeProvider?.recipes ?? const <Recipe>[];
    final combinedRecipes = widget.preselectedRecipe != null &&
            !allRecipes.any((r) => r.id == widget.preselectedRecipe!.id)
        ? [widget.preselectedRecipe!, ...allRecipes]
        : allRecipes;

    final normalizedQuery = _searchQuery.trim().toLowerCase();
    final filteredRecipes = normalizedQuery.isEmpty
        ? combinedRecipes
        : combinedRecipes.where((r) {
            return r.title.toLowerCase().contains(normalizedQuery) ||
                (r.category?.toLowerCase().contains(normalizedQuery) ?? false);
          }).toList();

    final effectiveSelected = _selectedRecipe ??
        (filteredRecipes.isNotEmpty ? filteredRecipes.first : null);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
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
                'Tambah Menu ${_selectedSlot.label}',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _formatDateLabel(_selectedDate),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  if (widget.allowDateChange)
                    TextButton.icon(
                      onPressed: _pickDate,
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      icon: const Icon(Icons.edit_calendar_rounded, size: 16),
                      label: const Text('Ubah Tanggal'),
                    ),
                ],
              ),
              const SizedBox(height: 14),

              // Pilihan Slot Waktu Makan
              Row(
                children: [
                  for (var i = 0; i < MealType.values.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: _SlotChoiceChip(
                        label: MealType.values[i].label,
                        selected: _selectedSlot == MealType.values[i],
                        onTap: () => _onSlotChanged(MealType.values[i]),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),

              // Pilihan Jam Makan
              const Text(
                'Pilih Jam',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _selectedSlot.timeOptions.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final time = _selectedSlot.timeOptions[index];
                    final selected = time == _selectedTime;
                    return Material(
                      color: selected ? AppColors.primary : AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      child: InkWell(
                        onTap: () => setState(() => _selectedTime = time),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: selected
                                ? null
                                : Border.all(color: AppColors.border),
                          ),
                          child: Center(
                            child: Text(
                              time,
                              style: TextStyle(
                                color: selected
                                    ? Colors.white
                                    : AppColors.textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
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

              // Daftar Resep Supabase yang Dapat Dipilih
              const Text(
                'Pilih Resep',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              if (combinedRecipes.length > 5) ...[
                TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: 'Cari resep...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                            icon: const Icon(Icons.close_rounded, size: 18),
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              if (recipeProvider?.isLoading == true && combinedRecipes.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 28),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (filteredRecipes.isEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.blush.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    combinedRecipes.isEmpty
                        ? 'Resep belum tersedia. Pastikan koneksi internet aktif lalu muat ulang.'
                        : 'Tidak ada resep yang cocok dengan pencarian "$_searchQuery".',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                    ),
                  ),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 240),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: filteredRecipes.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final recipe = filteredRecipes[index];
                      final selected = effectiveSelected?.id == recipe.id;
                      return Material(
                        color: selected ? AppColors.blush : AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          onTap: () =>
                              setState(() => _selectedRecipe = recipe),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.border.withValues(alpha: 0.7),
                                width: selected ? 1.6 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                FoodPhotoCircle(
                                  size: 42,
                                  imageUrl: recipe.imageUrl,
                                  fallbackColor:
                                      ExploreCatalog.fallbackColorForCategory(
                                    recipe.category,
                                  ),
                                  fallbackIcon:
                                      ExploreCatalog.iconForCategory(
                                    recipe.category,
                                  ),
                                  ringColor: AppColors.primary,
                                  ringWidth: 1.4,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        recipe.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: AppColors.primary,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        recipe.cookTime == null
                                            ? '-'
                                            : '${recipe.cookTime} mnt',
                                        style: const TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  selected
                                      ? Icons.check_circle_rounded
                                      : Icons.radio_button_unchecked_rounded,
                                  color: selected
                                      ? AppColors.primary
                                      : AppColors.border,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: effectiveSelected == null
                          ? null
                          : () => _submit(effectiveSelected),
                      child: const Text('Simpan'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlotChoiceChip extends StatelessWidget {
  const _SlotChoiceChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.chipDark,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
