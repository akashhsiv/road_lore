import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/providers/repository_providers.dart';
import '../../../core/utils/geo_utils.dart';
import '../../../models/place_model.dart';
import '../../../models/road_route_model.dart';
import '../../../models/route_point_model.dart';

final routeSearchProvider = StateProvider<String>((ref) => '');
final selectedDifficultyProvider = StateProvider<String?>((ref) => null);

final realtimeRoutesProvider = StreamProvider<List<RoadRouteModel>>((ref) {
  return ref.watch(routeRepositoryProvider).watchVisibleRoutes();
});

final routesProvider = FutureProvider.autoDispose<List<RoadRouteModel>>((ref) {
  final query = ref.watch(routeSearchProvider);
  final difficulty = ref.watch(selectedDifficultyProvider);
  return ref
      .watch(routeRepositoryProvider)
      .fetchRoutes(query: query, difficulty: difficulty);
});

final featuredRoutesProvider = FutureProvider<List<RoadRouteModel>>((ref) {
  return ref.watch(routeRepositoryProvider).fetchRoutes(featuredOnly: true);
});

final routeDetailProvider = FutureProvider.autoDispose
    .family<RoadRouteModel?, String>((ref, id) {
      return ref.watch(routeRepositoryProvider).fetchRoute(id);
    });

final routePointsProvider = FutureProvider.autoDispose
    .family<List<RoutePointModel>, String>((ref, id) {
      return ref.watch(routeRepositoryProvider).fetchRoutePoints(id);
    });

final routePlacesProvider = FutureProvider.autoDispose
    .family<List<PlaceModel>, String>((ref, id) {
      return ref.watch(routeRepositoryProvider).fetchRoutePlaces(id);
    });

final alongRoutePlacesProvider = FutureProvider.autoDispose
    .family<List<AlongRoutePlace>, String>((ref, id) async {
      final points = await ref.watch(routePointsProvider(id).future);
      final places = await ref.watch(placeRepositoryProvider).fetchPlaces();
      final polyline = points
          .map((point) => LatLng(point.latitude, point.longitude))
          .toList();

      return placesAlongPolyline(
        places: places,
        polyline: polyline,
        thresholdKm: 8,
      ).take(12).toList();
    });
