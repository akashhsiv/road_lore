import '../core/utils/json_helpers.dart';
import 'media_model.dart';

class RoadRouteModel {
  const RoadRouteModel({
    required this.id,
    required this.title,
    required this.slug,
    required this.summary,
    required this.description,
    this.region,
    this.difficulty = 'easy',
    this.routeType = 'scenic',
    this.distanceKm = 0,
    this.estimatedMinutes = 0,
    this.startLatitude,
    this.startLongitude,
    this.endLatitude,
    this.endLongitude,
    this.thumbnailUrl,
    this.sourceFileUrl,
    this.tags = const [],
    this.media = const [],
    this.isScenic = true,
    this.isFeatured = false,
    this.isVisible = true,
    this.createdBy,
    this.createdAt,
  });

  final String id;
  final String title;
  final String slug;
  final String summary;
  final String description;
  final String? region;
  final String difficulty;
  final String routeType;
  final double distanceKm;
  final int estimatedMinutes;
  final double? startLatitude;
  final double? startLongitude;
  final double? endLatitude;
  final double? endLongitude;
  final String? thumbnailUrl;
  final String? sourceFileUrl;
  final List<String> tags;
  final List<MediaModel> media;
  final bool isScenic;
  final bool isFeatured;
  final bool isVisible;
  final String? createdBy;
  final DateTime? createdAt;

  String get imageUrl {
    if (thumbnailUrl != null && thumbnailUrl!.isNotEmpty) return thumbnailUrl!;
    if (media.isNotEmpty) return media.first.publicUrl;
    return '';
  }

  String get estimatedTimeLabel {
    if (estimatedMinutes <= 0) return 'Flexible';
    final hours = estimatedMinutes ~/ 60;
    final minutes = estimatedMinutes % 60;
    if (hours == 0) return '${minutes}m';
    if (minutes == 0) return '${hours}h';
    return '${hours}h ${minutes}m';
  }

  factory RoadRouteModel.fromJson(Map<String, dynamic> json) {
    final mediaJson = json['media'];

    return RoadRouteModel(
      id: json['id'].toString(),
      title: json['title']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      summary: json['summary']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      region: json['region']?.toString(),
      difficulty: json['difficulty']?.toString() ?? 'easy',
      routeType: json['route_type']?.toString() ?? 'scenic',
      distanceKm: doubleFromJson(json['distance_km']),
      estimatedMinutes: intFromJson(json['estimated_minutes']),
      startLatitude: json['start_latitude'] == null
          ? null
          : doubleFromJson(json['start_latitude']),
      startLongitude: json['start_longitude'] == null
          ? null
          : doubleFromJson(json['start_longitude']),
      endLatitude: json['end_latitude'] == null
          ? null
          : doubleFromJson(json['end_latitude']),
      endLongitude: json['end_longitude'] == null
          ? null
          : doubleFromJson(json['end_longitude']),
      thumbnailUrl: json['thumbnail_url']?.toString(),
      sourceFileUrl: json['source_file_url']?.toString(),
      tags: stringListFromJson(json['tags']),
      media: mediaJson is List
          ? mediaJson
                .whereType<Map<String, dynamic>>()
                .map(MediaModel.fromJson)
                .toList()
          : const [],
      isScenic: boolFromJson(json['is_scenic'], true),
      isFeatured: boolFromJson(json['is_featured']),
      isVisible: boolFromJson(json['is_visible'], true),
      createdBy: json['created_by']?.toString(),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toUpsertJson() {
    return {
      'title': title,
      'slug': slug,
      'summary': summary,
      'description': description,
      'region': region,
      'difficulty': difficulty,
      'route_type': routeType,
      'distance_km': distanceKm,
      'estimated_minutes': estimatedMinutes,
      'start_latitude': startLatitude,
      'start_longitude': startLongitude,
      'end_latitude': endLatitude,
      'end_longitude': endLongitude,
      'thumbnail_url': thumbnailUrl,
      'source_file_url': sourceFileUrl,
      'tags': tags,
      'is_scenic': isScenic,
      'is_featured': isFeatured,
      'is_visible': isVisible,
    };
  }
}
