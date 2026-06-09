import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/auth_repository.dart';
import '../../repositories/content_repository.dart';
import '../../repositories/map_repository.dart';
import '../../repositories/place_repository.dart';
import '../../repositories/route_repository.dart';
import 'supabase_provider.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(supabaseClientProvider));
});

final placeRepositoryProvider = Provider<PlaceRepository>((ref) {
  return PlaceRepository(ref.watch(supabaseClientProvider));
});

final routeRepositoryProvider = Provider<RouteRepository>((ref) {
  return RouteRepository(ref.watch(supabaseClientProvider));
});

final mapRepositoryProvider = Provider<MapRepository>((ref) {
  return MapRepository(ref.watch(mapServiceProvider));
});

final contentRepositoryProvider = Provider<ContentRepository>((ref) {
  return ContentRepository(ref.watch(supabaseClientProvider));
});
