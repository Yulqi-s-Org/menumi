import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/pantry_item.dart';

/// Akses Supabase untuk tabel `pantry_items`.
class PantryService {
  PantryService(this._client);

  final SupabaseClient _client;
  static const _table = 'pantry_items';

  Future<List<PantryItem>> fetchItems() async {
    final rows = await _client
        .from(_table)
        .select()
        .order('created_at', ascending: false);

    return (rows as List<dynamic>)
        .map((row) => PantryItem.fromMap(row as Map<String, dynamic>))
        .toList();
  }

  Future<PantryItem> addItem({
    required String userId,
    required String name,
    required double? quantity,
    required String? unit,
    required String category,
  }) async {
    final payload = {
      'user_id': userId,
      'name': PantryItem.normalizeName(name),
      'quantity': quantity,
      'unit': unit,
      'category': category.trim().isEmpty ? 'Lainnya' : category.trim(),
    };
    final row = await _client.from(_table).insert(payload).select().single();
    return PantryItem.fromMap(row);
  }

  Future<PantryItem> updateItem(PantryItem item) async {
    final row = await _client
        .from(_table)
        .update(item.toWriteMap())
        .eq('id', item.id)
        .select()
        .single();
    return PantryItem.fromMap(row);
  }

  Future<void> deleteItem(String id) async {
    await _client.from(_table).delete().eq('id', id);
  }
}
