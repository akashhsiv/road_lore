import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/category_model.dart';
import '../models/place_model.dart';

class PlaceRepository {
  const PlaceRepository(this._client);

  final SupabaseClient _client;

  Stream<List<PlaceModel>> watchVisiblePlaces() {
    return _client
        .from('places')
        .stream(primaryKey: ['id'])
        .eq('is_visible', true)
        .order('created_at', ascending: false)
        .map((rows) {
          return rows
              .map((row) => PlaceModel.fromJson(Map<String, dynamic>.from(row)))
              .toList();
        });
  }

  Future<List<PlaceModel>> fetchPlaces({
    String? query,
    String? categoryId,
    bool includeHidden = false,
    bool featuredOnly = false,
  }) async {
    dynamic request = _client
        .from('places')
        .select('*, categories(*), media(*)');

    if (!includeHidden) request = request.eq('is_visible', true);
    if (featuredOnly) request = request.eq('is_featured', true);
    if (categoryId != null && categoryId.isNotEmpty) {
      request = request.eq('category_id', categoryId);
    }
    if (query != null && query.trim().isNotEmpty) {
      request = request.ilike('title', '%${query.trim()}%');
    }

    final rows = await request.order('created_at', ascending: false);
    return (rows as List)
        .map(
          (row) => PlaceModel.fromJson(Map<String, dynamic>.from(row as Map)),
        )
        .toList();
  }

  Future<PlaceModel?> fetchPlace(String id) async {
    final row = await _client
        .from('places')
        .select('*, categories(*), media(*)')
        .eq('id', id)
        .maybeSingle();

    return row == null
        ? null
        : PlaceModel.fromJson(Map<String, dynamic>.from(row));
  }

  Future<List<CategoryModel>> fetchCategories() async {
    final rows = await _client
        .from('categories')
        .select()
        .eq('is_visible', true)
        .order('name');

    return (rows as List)
        .map(
          (row) =>
              CategoryModel.fromJson(Map<String, dynamic>.from(row as Map)),
        )
        .toList();
  }

  Future<PlaceModel> createPlace(Map<String, dynamic> payload) async {
    final row = await _client.from('places').insert(payload).select().single();
    return PlaceModel.fromJson(Map<String, dynamic>.from(row));
  }

  Future<PlaceModel> updatePlace(
    String id,
    Map<String, dynamic> payload,
  ) async {
    final row = await _client
        .from('places')
        .update(payload)
        .eq('id', id)
        .select()
        .single();
    return PlaceModel.fromJson(Map<String, dynamic>.from(row));
  }

  Future<void> deletePlace(String id) async {
    await _client.from('places').delete().eq('id', id);
  }

  Future<void> toggleFavorite({
    required String placeId,
    required bool shouldFavorite,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Sign in to save places');

    if (shouldFavorite) {
      await _client.from('favorites').upsert({
        'user_id': user.id,
        'target_type': 'place',
        'target_id': placeId,
      });
      return;
    }

    await _client
        .from('favorites')
        .delete()
        .eq('user_id', user.id)
        .eq('target_type', 'place')
        .eq('target_id', placeId);
  }
}
