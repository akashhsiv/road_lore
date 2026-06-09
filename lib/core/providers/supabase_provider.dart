import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/location_service.dart';
import '../../services/map_service.dart';
import '../../services/storage_service.dart';
import '../../services/supabase_service.dart';
import '../../features/map/services/directions_service.dart';
import '../../features/map/services/geocoding_service.dart';
import '../../features/routes/services/route_file_parser.dart';

final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

final supabaseServiceProvider = Provider<SupabaseService>((ref) {
  return SupabaseService(ref.watch(supabaseClientProvider));
});

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService(ref.watch(supabaseClientProvider));
});

final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService();
});

final mapServiceProvider = Provider<MapService>((ref) {
  return const OpenStreetMapService();
});

final directionsServiceProvider = Provider<DirectionsService>((ref) {
  return const OpenRouteServiceDirections();
});

final geocodingServiceProvider = Provider<GeocodingService>((ref) {
  return const NominatimGeocodingService();
});

final routeFileParserProvider = Provider<RouteFileParser>((ref) {
  return const RouteFileParser();
});
