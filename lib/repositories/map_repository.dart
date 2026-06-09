import 'package:latlong2/latlong.dart';

import '../models/place_model.dart';
import '../models/route_point_model.dart';
import '../services/map_service.dart';

class MapRepository {
  const MapRepository(this._service);

  final MapService _service;

  String get tileUrlTemplate => _service.tileUrlTemplate;
  String get attribution => _service.attribution;
  String get userAgentPackageName => _service.userAgentPackageName;
  LatLng get defaultCenter => _service.defaultCenter;
  double get defaultZoom => _service.defaultZoom;

  LatLng markerForPlace(PlaceModel place) {
    return LatLng(place.latitude, place.longitude);
  }

  List<LatLng> routePolyline(List<RoutePointModel> points) {
    return _service.toPolyline(points);
  }
}
