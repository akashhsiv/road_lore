import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../../../core/constants/app_constants.dart';

class GeocodedLocation {
  const GeocodedLocation({required this.label, required this.coordinate});

  final String label;
  final LatLng coordinate;
}

abstract class GeocodingService {
  Future<GeocodedLocation?> search(String query);
}

class NominatimGeocodingService implements GeocodingService {
  const NominatimGeocodingService();

  @override
  Future<GeocodedLocation?> search(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return null;

    final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
      'q': trimmed,
      'format': 'jsonv2',
      'limit': '1',
    });
    final response = await http.get(
      uri,
      headers: const {'User-Agent': AppConstants.roadLoreUserAgent},
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError('Could not find "$trimmed"');
    }

    final decoded = jsonDecode(response.body) as List<dynamic>;
    if (decoded.isEmpty) return null;

    final item = decoded.first as Map<String, dynamic>;
    final latitude = double.tryParse(item['lat']?.toString() ?? '');
    final longitude = double.tryParse(item['lon']?.toString() ?? '');
    if (latitude == null || longitude == null) return null;

    return GeocodedLocation(
      label: item['display_name']?.toString() ?? trimmed,
      coordinate: LatLng(latitude, longitude),
    );
  }
}
