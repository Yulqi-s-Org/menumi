import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/ingredient_matcher.dart';
import '../l10n/app_localizations.dart';
import '../models/pantry_item.dart';
import '../services/pantry_service.dart';

/// State bahan milik pengguna yang disinkronkan ke seluruh tab
/// (Home, Explore, Bahan Saya, Detail Resep, dan statistik Profil).
class PantryProvider extends ChangeNotifier {
  PantryProvider({
    PantryService? service,
    List<PantryItem>? initialItems,
    bool initialLoaded = false,
  }) : _service = service, // ignore: prefer_initializing_formals
        _items = initialItems == null ? [] : List<PantryItem>.from(initialItems),
        _hasLoaded = initialLoaded || initialItems != null;

  final PantryService? _service;

  List<PantryItem> _items;
  bool _hasLoaded;
  bool _isLoading = false;
  String? _errorMessage;

  List<PantryItem> get items => List.unmodifiable(_items);
  int get totalCount => _items.length;
  bool get hasLoaded => _hasLoaded;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Himpunan nama bahan kanonik yang dimiliki pengguna (untuk pencocokan resep).
  Set<String> get ownedIngredientNames =>
      _items.map((e) => IngredientMatcher.canonicalize(e.name)).toSet();

  /// Nama bahan mentah (untuk tampilan & pencocokan fleksibel).
  List<String> get rawOwnedNames => _items.map((e) => e.name).toList();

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
      _items = await service.fetchItems();
      _hasLoaded = true;
    } on PostgrestException catch (e) {
      _errorMessage =
          '${AppLocalizations.current.loadPantryErrorPrefix}: ${e.message}';
    } catch (_) {
      _errorMessage = AppLocalizations.current.networkError;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addItem(PantryItem item) async {
    final service = _service;
    if (service == null) {
      _items = [item, ..._items];
      _hasLoaded = true;
      notifyListeners();
      return;
    }

    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) {
      throw StateError(AppLocalizations.current.sessionExpiredError);
    }

    final created = await service.addItem(
      userId: userId,
      name: item.name,
      quantity: item.quantity,
      unit: item.unit,
      category: item.category,
    );
    _items = [created, ..._items];
    _hasLoaded = true;
    notifyListeners();
  }

  Future<void> updateItem(PantryItem item) async {
    final service = _service;
    if (service == null) {
      final idx = _items.indexWhere((i) => i.id == item.id);
      if (idx != -1) {
        final next = List<PantryItem>.from(_items);
        next[idx] = item;
        _items = next;
        notifyListeners();
      }
      return;
    }

    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) {
      throw StateError(AppLocalizations.current.sessionExpiredError);
    }

    final updated = await service.updateItem(
      item.copyWith(userId: userId),
    );
    _items = _items.map((i) => i.id == updated.id ? updated : i).toList();
    notifyListeners();
  }

  /// Menghapus bahan dan mengembalikan posisinya agar tombol Urungkan tetap bekerja.
  Future<({PantryItem item, int index})?> deleteItem(String id) async {
    final idx = _items.indexWhere((i) => i.id == id);
    if (idx == -1) return null;

    final removed = _items[idx];
    final next = List<PantryItem>.from(_items)..removeAt(idx);
    _items = next;
    notifyListeners();

    final service = _service;
    if (service != null) {
      try {
        await service.deleteItem(id);
      } catch (_) {
        final rollback = List<PantryItem>.from(_items);
        rollback.insert(idx.clamp(0, rollback.length), removed);
        _items = rollback;
        notifyListeners();
        rethrow;
      }
    }

    return (item: removed, index: idx);
  }

  Future<void> restoreItem(int index, PantryItem item) async {
    final next = List<PantryItem>.from(_items);
    final targetIdx = index.clamp(0, next.length);
    next.insert(targetIdx, item);
    _items = next;
    notifyListeners();

    final service = _service;
    if (service == null) return;

    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;

    try {
      final created = await service.addItem(
        userId: userId,
        name: item.name,
        quantity: item.quantity,
        unit: item.unit,
        category: item.category,
      );
      _items = _items.map((i) => i.id == item.id ? created : i).toList();
      notifyListeners();
    } catch (_) {
      _items = _items.where((i) => i.id != item.id).toList();
      notifyListeners();
      rethrow;
    }
  }

  void clear() {
    _items = [];
    _hasLoaded = false;
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }
}
