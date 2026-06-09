import '../core/utils/json_helpers.dart';

class RoutePointModel {
  const RoutePointModel({
    required this.id,
    required this.routeId,
    required this.latitude,
    required this.longitude,
    required this.sequence,
    this.elevationMeters,
    this.note,
  });

  final String id;
  final String routeId;
  final double latitude;
  final double longitude;
  final int sequence;
  final double? elevationMeters;
  final String? note;

  factory RoutePointModel.fromJson(Map<String, dynamic> json) {
    return RoutePointModel(
      id: json['id'].toString(),
      routeId: json['route_id'].toString(),
      latitude: doubleFromJson(json['latitude']),
      longitude: doubleFromJson(json['longitude']),
      sequence: intFromJson(json['sequence']),
      elevationMeters: json['elevation_meters'] == null
          ? null
          : doubleFromJson(json['elevation_meters']),
      note: json['note']?.toString(),
    );
  }

  Map<String, dynamic> toInsertJson() {
    return {
      'route_id': routeId,
      'latitude': latitude,
      'longitude': longitude,
      'sequence': sequence,
      'elevation_meters': elevationMeters,
      'note': note,
    };
  }
}
