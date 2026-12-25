import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants.dart';
import '../core/ingredient_matcher.dart';
import '../data/dummy_ingredients_data.dart';
import '../models/pantry_item.dart';
import '../services/pantry_service.dart';

/// State bahan milik pengguna yang disinkronkan ke seluruh tab
/// (Bahan Saya, Explore, Detail Resep, dan statistik Profil).
///
/// Secara default berjalan dalam mode dummy (`AppConstants.useDummyData == true`),
/// dan siap beralih ke Supabase live bila flag diubah ke `false`.
class PantryProvider extends ChangeNotifier {
  PantryProvider({PantryService? service, bool? useDummyData})
      // ignore: prefer_initializing_formals
      : _service = service,
        _useDummyData = useDummyData ?? AppConstants.useDummyData {
    if (_useDummyData) {
      _items = List<DummyIngredientItem>.from(
        DummyIngredientsData.initialItems(),
      );
    }
  }

  final PantryService? _service;
  final bool _useDummyData;

  List<DummyIngredientItem> _items = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<DummyIngredientItem> get items => List.unmodifiable(_items);
  int get totalCount => _items.length;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Himpunan nama bahan kanonik yang dimiliki pengguna (untuk pencocokan resep).
  Set<String> get ownedIngredientNames =>
      _items.map((e) => IngredientMatcher.canonicalize(e.name)).toSet();

  /// Nama bahan mentah (untuk tampilan & pencocokan fleksibel).
  List<String> get rawOwnedNames => _items.map((e) => e.name).toList();

  Future<void> load() async {
    if (_useDummyData || _service == null) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final rows = await _service.fetchItems();
      _items = rows
          .map(
            (item) => DummyIngredientItem(
              id: item.id,
              name: item.name,
              quantity: item.quantity ?? 1,
              unit: item.unit ?? 'buah',
              category: item.category,
            ),
          )
          .toList();
    } on PostgrestException catch (e) {
      _errorMessage = 'Gagal memuat bahan: ${e.message}';
    } catch (_) {
      _errorMessage = 'Tidak dapat terhubung. Periksa koneksi internet kamu.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addItem(DummyIngredientItem item) async {
    if (_useDummyData || _service == null) {
      _items = [item, ..._items];
      notifyListeners();
      return;
    }

    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;

    final created = await _service.addItem(
      userId: userId,
      name: item.name,
      quantity: item.quantity,
      unit: item.unit,
      category: item.category,
    );
    _items = [
      DummyIngredientItem(
        id: created.id,
        name: created.name,
        quantity: created.quantity ?? item.quantity,
        unit: created.unit ?? item.unit,
        category: created.category,
      ),
      ..._items,
    ];
    notifyListeners();
  }

  Future<void> updateItem(DummyIngredientItem item) async {
    if (_useDummyData || _service == null) {
      final idx = _items.indexWhere((i) => i.id == item.id);
      if (idx != -1) {
        final next = List<DummyIngredientItem>.from(_items);
        next[idx] = item;
        _items = next;
        notifyListeners();
      }
      return;
    }

    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;

    final updated = await _service.updateItem(
      PantryItem(
        id: item.id,
        userId: userId,
        name: item.name,
        quantity: item.quantity,
        unit: item.unit,
        category: item.category,
      ),
    );
    _items = _items
        .map(
          (i) => i.id == updated.id
              ? DummyIngredientItem(
                  id: updated.id,
                  name: updated.name,
                  quantity: updated.quantity ?? item.quantity,
                  unit: updated.unit ?? item.unit,
                  category: updated.category,
                )
              : i,
        )
        .toList();
    notifyListeners();
  }

  /// Menghapus bahan dan mengembalikan posisinya agar tombol Urungkan tetap bekerja.
  Future<({DummyIngredientItem item, int index})?> deleteItem(String id) async {
    final idx = _items.indexWhere((i) => i.id == id);
    if (idx == -1) return null;

    final removed = _items[idx];
    final next = List<DummyIngredientItem>.from(_items)..removeAt(idx);
    _items = next;
    notifyListeners();

    if (!_useDummyData && _service != null) {
      try {
        await _service.deleteItem(id);
      } catch (_) {
        // Kembalikan item jika hapus di server gagal
        final rollback = List<DummyIngredientItem>.from(_items);
        rollback.insert(idx.clamp(0, rollback.length), removed);
        _items = rollback;
        notifyListeners();
        rethrow;
      }
    }

    return (item: removed, index: idx);
  }

  Future<void> restoreItem(int index, DummyIngredientItem item) async {
    final next = List<DummyIngredientItem>.from(_items);
    final targetIdx = index.clamp(0, next.length);
    next.insert(targetIdx, item);
    _items = next;
    notifyListeners();

    if (!_useDummyData && _service != null) {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) return;
      await _service.addItem(
        userId: userId,
        name: item.name,
        quantity: item.quantity,
        unit: item.unit,
        category: item.category,
      );
    }
  }
}
