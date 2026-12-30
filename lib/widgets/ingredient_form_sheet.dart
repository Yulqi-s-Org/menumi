import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/ingredient_matcher.dart';
import '../core/provider_helpers.dart';
import '../l10n/app_localizations.dart';
import '../models/pantry_item.dart';
import '../providers/recipe_provider.dart';

/// Bottom sheet form untuk menambah atau mengedit bahan pengguna.
/// Dilengkapi saran autocomplete kanonik untuk mengurangi salah ketik nama bahan.
class IngredientFormSheet extends StatefulWidget {
  const IngredientFormSheet({super.key, this.initialItem});

  final PantryItem? initialItem;

  bool get isEditing => initialItem != null;

  @override
  State<IngredientFormSheet> createState() => _IngredientFormSheetState();
}

class _IngredientFormSheetState extends State<IngredientFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _quantityController;
  late String _selectedUnit;
  late String _selectedCategory;
  List<String> _suggestions = const [];

  @override
  void initState() {
    super.initState();
    final item = widget.initialItem;
    _nameController = TextEditingController(text: _displayName(item?.name));
    final q = item?.quantity;
    _quantityController = TextEditingController(
      text: q == null
          ? ''
          : (q == q.roundToDouble() ? q.toInt().toString() : q.toString()),
    );
    _selectedUnit = (item?.unit != null && AppConstants.units.contains(item!.unit))
        ? item.unit!
        : AppConstants.units.first;
    _selectedCategory = (item != null &&
            AppConstants.editableIngredientCategories.contains(item.category))
        ? item.category
        : AppConstants.editableIngredientCategories.first;
  }

  String _displayName(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';
    return raw
        .trim()
        .split(' ')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  void _onNameChanged(String value) {
    final recipeProvider = maybeRead<RecipeProvider>(context);
    final extra = recipeProvider?.allIngredientSuggestions ?? const <String>[];
    final next = IngredientMatcher.suggest(
      value,
      extraSuggestions: extra,
      limit: 5,
    );
    setState(() => _suggestions = next);
  }

  void _applySuggestion(String suggestion) {
    final formatted = _displayName(suggestion);
    _nameController.text = formatted;
    _nameController.selection = TextSelection.fromPosition(
      TextPosition(offset: formatted.length),
    );
    setState(() => _suggestions = const []);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final parsedQty = double.parse(
      _quantityController.text.trim().replaceAll(',', '.'),
    );

    final result = PantryItem(
      id: widget.initialItem?.id ??
          'ing-${DateTime.now().microsecondsSinceEpoch}',
      userId: widget.initialItem?.userId ?? '',
      name: _nameController.text.trim(),
      quantity: parsedQty,
      unit: _selectedUnit,
      category: _selectedCategory,
      createdAt: widget.initialItem?.createdAt,
    );

    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Form(
            key: _formKey,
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
                  widget.isEditing
                      ? l10n.editIngredientTitle
                      : l10n.addIngredientTitle,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.ingredientFormSubtitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  onChanged: _onNameChanged,
                  decoration: InputDecoration(
                    labelText: l10n.ingredientNameLabel,
                    hintText: l10n.ingredientNameHint,
                    prefixIcon: const Icon(Icons.kitchen_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.ingredientNameRequired;
                    }
                    return null;
                  },
                ),
                if (_suggestions.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final suggestion in _suggestions)
                        ActionChip(
                          label: Text(
                            suggestion,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          backgroundColor: AppColors.blush,
                          side: const BorderSide(
                            color: AppColors.border,
                            width: 1,
                          ),
                          onPressed: () => _applySuggestion(suggestion),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 5,
                      child: TextFormField(
                        controller: _quantityController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        textInputAction: TextInputAction.done,
                        decoration: InputDecoration(
                          labelText: l10n.quantityLabel,
                          hintText: l10n.quantityHint,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return l10n.quantityRequired;
                          }
                          final parsed = double.tryParse(
                            value.trim().replaceAll(',', '.'),
                          );
                          if (parsed == null || parsed <= 0) {
                            return l10n.quantityMustBePositive;
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 6,
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedUnit,
                        decoration: InputDecoration(labelText: l10n.unitLabelTitle),
                        items: AppConstants.units
                            .map(
                              (unit) => DropdownMenuItem<String>(
                                value: unit,
                                child: Text(l10n.unitLabel(unit)),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _selectedUnit = value);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _selectedCategory,
                  decoration: InputDecoration(
                    labelText: l10n.categoryLabelTitle,
                    prefixIcon: const Icon(Icons.category_outlined),
                  ),
                  items: AppConstants.editableIngredientCategories
                      .map(
                        (cat) => DropdownMenuItem<String>(
                          value: cat,
                          child: Text(l10n.ingredientCategoryLabel(cat)),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedCategory = value);
                    }
                  },
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(l10n.cancel),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _submit,
                        child: Text(widget.isEditing ? l10n.save : l10n.add),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
