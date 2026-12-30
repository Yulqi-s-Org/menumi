import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../l10n/app_localizations.dart';
import '../models/meal_plan.dart';
import '../services/meal_plan_service.dart';
import '../services/notification_service.dart';

/// State jadwal makan yang disinkronkan di seluruh tab
/// (Jadwal, Detail Resep, Home, dan statistik Profil).
class MealPlanProvider extends ChangeNotifier {
  MealPlanProvider({
    MealPlanService? service,
    NotificationService? notificationService,
    List<MealPlan>? initialEntries,
    bool initialLoaded = false,
  }) : _service = service, // ignore: prefer_initializing_formals
        _notificationService = notificationService, // ignore: prefer_initializing_formals
        _entries = initialEntries == null
            ? []
            : List<MealPlan>.from(initialEntries),
        _hasLoaded = initialLoaded || initialEntries != null;

  final MealPlanService? _service;
  final NotificationService? _notificationService;

  List<MealPlan> _entries;
  bool _hasLoaded;
  bool _isLoading = false;
  String? _errorMessage;

  List<MealPlan> get entries => List.unmodifiable(_entries);
  int get totalCount => _entries.length;
  bool get hasLoaded => _hasLoaded;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  DateTime get todayDate {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  List<MealPlan> entriesForDate(DateTime date) {
    final key = MealPlan.formatDbDate(date);
    final list = _entries.where((e) => e.dateKey == key).toList();
    list.sort((a, b) => a.effectiveTime.compareTo(b.effectiveTime));
    return list;
  }

  List<MealPlan> entriesForDateAndSlot(DateTime date, MealType slot) {
    final key = MealPlan.formatDbDate(date);
    final list = _entries
        .where((e) => e.dateKey == key && e.mealType == slot)
        .toList();
    list.sort((a, b) => a.effectiveTime.compareTo(b.effectiveTime));
    return list;
  }

  bool hasMealsOnDate(DateTime date) {
    final key = MealPlan.formatDbDate(date);
    return _entries.any((e) => e.dateKey == key);
  }

  Future<void> load() async {
    final service = _service;
    if (service == null) {
      _hasLoaded = true;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _entries = await service.fetchMealPlans();
      _hasLoaded = true;
      _notificationService?.syncMealReminders(_entries);
    } on PostgrestException catch (e) {
      _errorMessage =
          '${AppLocalizations.current.loadMealPlansErrorPrefix}: ${e.message}';
    } catch (_) {
      _errorMessage = AppLocalizations.current.networkError;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addEntry(MealPlan draft) async {
    final service = _service;
    if (service == null) {
      _entries = [..._entries, draft];
      _hasLoaded = true;
      notifyListeners();
      return;
    }

    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) {
      throw StateError(AppLocalizations.current.sessionExpiredError);
    }

    final created = await service.addMealPlan(
      userId: userId,
      recipeId: draft.recipeId,
      date: draft.date,
      mealType: draft.mealType,
      scheduledTime: draft.effectiveTime,
    );
    _entries = [..._entries, created];
    _hasLoaded = true;
    notifyListeners();
    final notifications = _notificationService;
    if (notifications != null) {
      notifications.requestPermission().then((granted) {
        if (granted) notifications.scheduleMealReminder(created);
      });
    }
  }

  Future<({MealPlan entry, int index})?> deleteEntry(String id) async {
    final idx = _entries.indexWhere((e) => e.id == id);
    if (idx == -1) return null;

    final removed = _entries[idx];
    final next = List<MealPlan>.from(_entries)..removeAt(idx);
    _entries = next;
    notifyListeners();

    final service = _service;
    if (service != null) {
      try {
        await service.deleteMealPlan(id);
        _notificationService?.cancelMealReminder(id);
      } catch (_) {
        final rollback = List<MealPlan>.from(_entries);
        rollback.insert(idx.clamp(0, rollback.length), removed);
        _entries = rollback;
        notifyListeners();
        rethrow;
      }
    }

    return (entry: removed, index: idx);
  }

  Future<void> restoreEntry(int index, MealPlan entry) async {
    final next = List<MealPlan>.from(_entries);
    final target = index.clamp(0, next.length);
    next.insert(target, entry);
    _entries = next;
    notifyListeners();

    final service = _service;
    if (service == null) return;

    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;

    try {
      final created = await service.addMealPlan(
        userId: userId,
        recipeId: entry.recipeId,
        date: entry.date,
        mealType: entry.mealType,
        scheduledTime: entry.effectiveTime,
      );
      _entries = _entries.map((e) => e.id == entry.id ? created : e).toList();
      notifyListeners();
      _notificationService?.scheduleMealReminder(created);
    } catch (_) {
      _entries = _entries.where((e) => e.id != entry.id).toList();
      notifyListeners();
      rethrow;
    }
  }

  void clear() {
    _entries = [];
    _hasLoaded = false;
    _isLoading = false;
    _errorMessage = null;
    _notificationService?.cancelAll();
    notifyListeners();
  }
}
