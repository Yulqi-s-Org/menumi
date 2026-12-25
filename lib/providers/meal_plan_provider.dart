import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants.dart';
import '../data/dummy_meal_plan_data.dart';
import '../models/meal_plan.dart';
import '../services/meal_plan_service.dart';

/// State jadwal makan yang disinkronkan di seluruh tab
/// (Jadwal, Detail Resep, Home, dan statistik Profil).
class MealPlanProvider extends ChangeNotifier {
  MealPlanProvider({MealPlanService? service, bool? useDummyData})
      // ignore: prefer_initializing_formals
      : _service = service,
        _useDummyData = useDummyData ?? AppConstants.useDummyData {
    if (_useDummyData) {
      _entries = List<DummyMealPlanEntry>.from(
        DummyMealPlanData.initialEntries(),
      );
    }
  }

  final MealPlanService? _service;
  final bool _useDummyData;

  List<DummyMealPlanEntry> _entries = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<DummyMealPlanEntry> get entries => List.unmodifiable(_entries);
  int get totalCount => _entries.length;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Tanggal aktif default (mockup 12 Des 2026 saat mode dummy, hari ini saat live).
  DateTime get defaultSelectedDate =>
      _useDummyData ? DummyMealPlanData.initialSelectedDate : DateTime.now();

  List<DummyMealPlanEntry> entriesForDate(DateTime date) {
    final key = DummyMealPlanData.formatDateKey(date);
    return _entries.where((e) => e.dateKey == key).toList();
  }

  List<DummyMealPlanEntry> entriesForDateAndSlot(
    DateTime date,
    MealSlotType slot,
  ) {
    final key = DummyMealPlanData.formatDateKey(date);
    return _entries.where((e) => e.dateKey == key && e.slot == slot).toList();
  }

  bool hasMealsOnDate(DateTime date) {
    final key = DummyMealPlanData.formatDateKey(date);
    return _entries.any((e) => e.dateKey == key);
  }

  Future<void> load() async {
    if (_useDummyData || _service == null) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final rows = await _service.fetchMealPlans();
      _entries = rows.map(_mapRemoteEntry).toList();
    } on PostgrestException catch (e) {
      _errorMessage = 'Gagal memuat jadwal: ${e.message}';
    } catch (_) {
      _errorMessage = 'Tidak dapat terhubung. Periksa koneksi internet kamu.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addEntry(DummyMealPlanEntry entry) async {
    if (_useDummyData || _service == null) {
      _entries = [..._entries, entry];
      notifyListeners();
      return;
    }

    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;

    final mealType = _toMealType(entry.slot);
    final created = await _service.addMealPlan(
      userId: userId,
      recipeId: entry.recipe.id,
      date: DateTime.parse(entry.dateKey),
      mealType: mealType,
      scheduledTime: entry.scheduledTime,
    );
    _entries = [..._entries, _mapRemoteEntry(created)];
    notifyListeners();
  }

  Future<({DummyMealPlanEntry entry, int index})?> deleteEntry(
    String id,
  ) async {
    final idx = _entries.indexWhere((e) => e.id == id);
    if (idx == -1) return null;

    final removed = _entries[idx];
    final next = List<DummyMealPlanEntry>.from(_entries)..removeAt(idx);
    _entries = next;
    notifyListeners();

    if (!_useDummyData && _service != null) {
      try {
        await _service.deleteMealPlan(id);
      } catch (_) {
        final rollback = List<DummyMealPlanEntry>.from(_entries);
        rollback.insert(idx.clamp(0, rollback.length), removed);
        _entries = rollback;
        notifyListeners();
        rethrow;
      }
    }

    return (entry: removed, index: idx);
  }

  Future<void> restoreEntry(int index, DummyMealPlanEntry entry) async {
    final next = List<DummyMealPlanEntry>.from(_entries);
    final target = index.clamp(0, next.length);
    next.insert(target, entry);
    _entries = next;
    notifyListeners();

    if (!_useDummyData && _service != null) {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) return;
      await _service.addMealPlan(
        userId: userId,
        recipeId: entry.recipe.id,
        date: DateTime.parse(entry.dateKey),
        mealType: _toMealType(entry.slot),
        scheduledTime: entry.scheduledTime,
      );
    }
  }

  static MealType _toMealType(MealSlotType slot) {
    switch (slot) {
      case MealSlotType.breakfast:
        return MealType.breakfast;
      case MealSlotType.lunch:
        return MealType.lunch;
      case MealSlotType.dinner:
        return MealType.dinner;
    }
  }

  static MealSlotType _toSlotType(MealType type) {
    switch (type) {
      case MealType.breakfast:
        return MealSlotType.breakfast;
      case MealType.lunch:
        return MealSlotType.lunch;
      case MealType.dinner:
        return MealSlotType.dinner;
    }
  }

  static DummyMealPlanEntry _mapRemoteEntry(MealPlan plan) {
    final slot = _toSlotType(plan.mealType);
    final recipe = plan.recipe;
    return DummyMealPlanEntry(
      id: plan.id,
      dateKey: MealPlan.formatDbDate(plan.date),
      slot: slot,
      scheduledTime: plan.scheduledTime ?? slot.defaultTime,
      recipe: MealPlanRecipeOption(
        id: plan.recipeId,
        title: recipe?.title ?? 'Resep',
        cookTimeMinutes: recipe?.cookTime ?? 20,
        fallbackColor: AppColors.primary,
        icon: DummyMealPlanData.recipeOptions.first.icon,
        imageUrl: recipe?.imageUrl,
      ),
    );
  }
}
