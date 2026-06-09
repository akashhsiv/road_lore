import 'package:latlong2/latlong.dart';

import '../core/constants/app_constants.dart';
import '../models/route_point_model.dart';

abstract class MapService {
  String get tileUrlTemplate;
  String get attribution;
  String get userAgentPackageName;
  LatLng get defaultCenter;
  double get defaultZoom;

  List<LatLng> toPolyline(List<RoutePointModel> points);
}

class OpenStreetMapService implements MapService {
  const OpenStreetMapService();

  @override
  String get tileUrlTemplate => AppConstants.osmTileUrl;

  @override
  String get attribution => AppConstants.osmAttribution;

  @override
  String get userAgentPackageName => AppConstants.roadLoreUserAgent;

  @override
  LatLng get defaultCenter =>
      const LatLng(AppConstants.defaultLatitude, AppConstants.defaultLongitude);

  @override
  double get defaultZoom => AppConstants.defaultZoom;

  @override
  List<LatLng> toPolyline(List<RoutePointModel> points) {
    final ordered = [...points]
      ..sort((a, b) => a.sequence.compareTo(b.sequence));
    return ordered
        .map((point) => LatLng(point.latitude, point.longitude))
        .toList();
  }
}
