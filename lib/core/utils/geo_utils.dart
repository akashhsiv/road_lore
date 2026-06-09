import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

import '../../models/place_model.dart';

class AlongRoutePlace {
  const AlongRoutePlace({required this.place, required this.distanceKm});

  final PlaceModel place;
  final double distanceKm;
}

double haversineDistanceKm(LatLng a, LatLng b) {
  const earthRadiusKm = 6371.0088;
  final dLat = _degreesToRadians(b.latitude - a.latitude);
  final dLon = _degreesToRadians(b.longitude - a.longitude);
  final lat1 = _degreesToRadians(a.latitude);
  final lat2 = _degreesToRadians(b.latitude);
  final h =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(lat1) * math.cos(lat2) * math.sin(dLon / 2) * math.sin(dLon / 2);
  return earthRadiusKm * 2 * math.atan2(math.sqrt(h), math.sqrt(1 - h));
}

double polylineDistanceKm(List<LatLng> points) {
  if (points.length < 2) return 0;
  var total = 0.0;
  for (var i = 1; i < points.length; i++) {
    total += haversineDistanceKm(points[i - 1], points[i]);
  }
  return total;
}

List<AlongRoutePlace> placesAlongPolyline({
  required List<PlaceModel> places,
  required List<LatLng> polyline,
  double thresholdKm = 8,
}) {
  if (polyline.length < 2 || places.isEmpty) return const [];

  final matches = <AlongRoutePlace>[];
  for (final place in places) {
    final point = LatLng(place.latitude, place.longitude);
    final distance = distanceFromPolylineKm(point, polyline);
    if (distance <= thresholdKm) {
      matches.add(AlongRoutePlace(place: place, distanceKm: distance));
    }
  }

  matches.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
  return matches;
}

double distanceFromPolylineKm(LatLng point, List<LatLng> polyline) {
  if (polyline.isEmpty) return double.infinity;
  if (polyline.length == 1) return haversineDistanceKm(point, polyline.first);

  var best = double.infinity;
  for (var i = 1; i < polyline.length; i++) {
    best = math.min(
      best,
      _distanceToSegmentKm(point, polyline[i - 1], polyline[i]),
    );
  }
  return best;
}

double _distanceToSegmentKm(LatLng point, LatLng start, LatLng end) {
  final originLat = _degreesToRadians(point.latitude);
  final cosLat = math.cos(originLat);

  Point2d project(LatLng coordinate) {
    const kmPerDegree = 111.320;
    return Point2d(
      coordinate.longitude * kmPerDegree * cosLat,
      coordinate.latitude * kmPerDegree,
    );
  }

  final p = project(point);
  final a = project(start);
  final b = project(end);
  final dx = b.x - a.x;
  final dy = b.y - a.y;
  final segmentLengthSquared = dx * dx + dy * dy;

  if (segmentLengthSquared == 0) {
    return haversineDistanceKm(point, start);
  }

  final t = (((p.x - a.x) * dx) + ((p.y - a.y) * dy)) / segmentLengthSquared;
  final clamped = t.clamp(0.0, 1.0);
  final closest = Point2d(a.x + clamped * dx, a.y + clamped * dy);
  final x = p.x - closest.x;
  final y = p.y - closest.y;
  return math.sqrt(x * x + y * y);
}

double _degreesToRadians(double degrees) => degrees * math.pi / 180;

class Point2d {
  const Point2d(this.x, this.y);

  final double x;
  final double y;
}
