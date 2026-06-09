import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

abstract class DirectionsService {
  bool get isConfigured;
  Future<List<LatLng>> buildDrivingRoute(List<LatLng> waypoints);
}

class OpenRouteServiceDirections implements DirectionsService {
  const OpenRouteServiceDirections({
    this.apiKey = const String.fromEnvironment('OPENROUTESERVICE_API_KEY'),
  });

  final String apiKey;

  @override
  bool get isConfigured => apiKey.isNotEmpty;

  @override
  Future<List<LatLng>> buildDrivingRoute(List<LatLng> waypoints) async {
    if (waypoints.length < 2) return waypoints;
    if (apiKey.isEmpty) return waypoints;

    final uri = Uri.parse(
      'https://api.openrouteservice.org/v2/directions/driving-car/geojson',
    );
    final response = await http.post(
      uri,
      headers: {'Authorization': apiKey, 'Content-Type': 'application/json'},
      body: jsonEncode({
        'coordinates': [
          for (final point in waypoints) [point.longitude, point.latitude],
        ],
      }),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError('OpenRouteService failed: ${response.body}');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final features = decoded['features'] as List<dynamic>? ?? const [];
    if (features.isEmpty) return waypoints;

    final geometry = features.first['geometry'] as Map<String, dynamic>;
    final coordinates = geometry['coordinates'] as List<dynamic>? ?? const [];
    return coordinates.map((item) {
      final coordinate = item as List<dynamic>;
      return LatLng(
        (coordinate[1] as num).toDouble(),
        (coordinate[0] as num).toDouble(),
      );
    }).toList();
  }
}
