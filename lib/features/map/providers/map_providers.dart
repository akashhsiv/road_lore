import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/providers/repository_providers.dart';
import '../../../core/providers/supabase_provider.dart';
import '../../../models/route_point_model.dart';
import '../services/geocoding_service.dart';

final currentLocationProvider = FutureProvider<LatLng?>((ref) {
  return ref.watch(locationServiceProvider).currentLocation();
});

final mapRoutePointsProvider = FutureProvider.autoDispose
    .family<List<RoutePointModel>, String>((ref, id) {
      return ref.watch(routeRepositoryProvider).fetchRoutePoints(id);
    });

final selectedMapRouteIdProvider = StateProvider<String?>((ref) => null);

final routePlannerProvider =
    StateNotifierProvider<RoutePlannerController, AsyncValue<RoutePlan?>>((
      ref,
    ) {
      return RoutePlannerController(ref);
    });

class RoutePlan {
  const RoutePlan({
    required this.from,
    required this.to,
    required this.polyline,
    required this.isApproximate,
  });

  final GeocodedLocation from;
  final GeocodedLocation to;
  final List<LatLng> polyline;
  final bool isApproximate;
}

class RoutePlannerController extends StateNotifier<AsyncValue<RoutePlan?>> {
  RoutePlannerController(this._ref) : super(const AsyncData(null));

  final Ref _ref;

  Future<void> planRoute({
    required String fromQuery,
    required String toQuery,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final geocoder = _ref.read(geocodingServiceProvider);
      final directions = _ref.read(directionsServiceProvider);
      final from = await geocoder.search(fromQuery);
      final to = await geocoder.search(toQuery);

      if (from == null) {
        throw StateError('Could not find the starting location.');
      }
      if (to == null) {
        throw StateError('Could not find the destination.');
      }

      final fallback = [from.coordinate, to.coordinate];
      List<LatLng> polyline;
      try {
        polyline = await directions.buildDrivingRoute(fallback);
      } catch (_) {
        polyline = fallback;
      }

      return RoutePlan(
        from: from,
        to: to,
        polyline: polyline,
        isApproximate: !directions.isConfigured || polyline.length <= 2,
      );
    });
  }

  void clear() {
    state = const AsyncData(null);
  }
}
