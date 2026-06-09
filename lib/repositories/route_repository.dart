import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/place_model.dart';
import '../models/road_route_model.dart';
import '../models/route_point_model.dart';

class RouteRepository {
  const RouteRepository(this._client);

  final SupabaseClient _client;

  Stream<List<RoadRouteModel>> watchVisibleRoutes() {
    return _client
        .from('routes')
        .stream(primaryKey: ['id'])
        .eq('is_visible', true)
        .order('created_at', ascending: false)
        .map((rows) {
          return rows
              .map(
                (row) =>
                    RoadRouteModel.fromJson(Map<String, dynamic>.from(row)),
              )
              .toList();
        });
  }

  Future<List<RoadRouteModel>> fetchRoutes({
    String? query,
    String? difficulty,
    bool includeHidden = false,
    bool featuredOnly = false,
  }) async {
    dynamic request = _client.from('routes').select('*, media(*)');

    if (!includeHidden) request = request.eq('is_visible', true);
    if (featuredOnly) request = request.eq('is_featured', true);
    if (difficulty != null && difficulty.isNotEmpty) {
      request = request.eq('difficulty', difficulty);
    }
    if (query != null && query.trim().isNotEmpty) {
      request = request.ilike('title', '%${query.trim()}%');
    }

    final rows = await request.order('created_at', ascending: false);
    return (rows as List)
        .map(
          (row) =>
              RoadRouteModel.fromJson(Map<String, dynamic>.from(row as Map)),
        )
        .toList();
  }

  Future<RoadRouteModel?> fetchRoute(String id) async {
    final row = await _client
        .from('routes')
        .select('*, media(*)')
        .eq('id', id)
        .maybeSingle();

    return row == null
        ? null
        : RoadRouteModel.fromJson(Map<String, dynamic>.from(row));
  }

  Future<List<RoutePointModel>> fetchRoutePoints(String routeId) async {
    final rows = await _client
        .from('route_points')
        .select()
        .eq('route_id', routeId)
        .order('sequence');

    return (rows as List)
        .map(
          (row) =>
              RoutePointModel.fromJson(Map<String, dynamic>.from(row as Map)),
        )
        .toList();
  }

  Future<List<PlaceModel>> fetchRoutePlaces(String routeId) async {
    final rows = await _client
        .from('route_pois')
        .select('places(*, categories(*), media(*))')
        .eq('route_id', routeId)
        .order('sort_order');

    return (rows as List)
        .map((row) => Map<String, dynamic>.from(row as Map))
        .where((row) => row['places'] != null)
        .map(
          (row) => PlaceModel.fromJson(
            Map<String, dynamic>.from(row['places'] as Map),
          ),
        )
        .toList();
  }

  Future<RoadRouteModel> createRoute(Map<String, dynamic> payload) async {
    final row = await _client.from('routes').insert(payload).select().single();
    return RoadRouteModel.fromJson(Map<String, dynamic>.from(row));
  }

  Future<RoadRouteModel> updateRoute(
    String id,
    Map<String, dynamic> payload,
  ) async {
    final row = await _client
        .from('routes')
        .update(payload)
        .eq('id', id)
        .select()
        .single();
    return RoadRouteModel.fromJson(Map<String, dynamic>.from(row));
  }

  Future<void> deleteRoute(String id) async {
    await _client.from('routes').delete().eq('id', id);
  }

  Future<void> replaceRoutePoints({
    required String routeId,
    required List<RoutePointModel> points,
  }) async {
    await _client.from('route_points').delete().eq('route_id', routeId);
    if (points.isEmpty) return;
    await _client
        .from('route_points')
        .insert(points.map((point) => point.toInsertJson()).toList());
  }

  Future<void> replaceRoutePois({
    required String routeId,
    required List<String> placeIds,
  }) async {
    await _client.from('route_pois').delete().eq('route_id', routeId);
    if (placeIds.isEmpty) return;

    await _client.from('route_pois').insert([
      for (var i = 0; i < placeIds.length; i++)
        {'route_id': routeId, 'place_id': placeIds[i], 'sort_order': i},
    ]);
  }

  Future<void> toggleFavorite({
    required String routeId,
    required bool shouldFavorite,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Sign in to save routes');

    if (shouldFavorite) {
      await _client.from('favorites').upsert({
        'user_id': user.id,
        'target_type': 'route',
        'target_id': routeId,
      });
      return;
    }

    await _client
        .from('favorites')
        .delete()
        .eq('user_id', user.id)
        .eq('target_type', 'route')
        .eq('target_id', routeId);
  }
}
