import '../core/utils/json_helpers.dart';
import 'category_model.dart';
import 'media_model.dart';

class PlaceModel {
  const PlaceModel({
    required this.id,
    required this.title,
    required this.slug,
    required this.description,
    required this.latitude,
    required this.longitude,
    this.categoryId,
    this.category,
    this.heroImageUrl,
    this.safetyNote,
    this.region,
    this.tags = const [],
    this.media = const [],
    this.isFeatured = false,
    this.isVisible = true,
    this.createdBy,
    this.createdAt,
  });

  final String id;
  final String title;
  final String slug;
  final String description;
  final double latitude;
  final double longitude;
  final String? categoryId;
  final CategoryModel? category;
  final String? heroImageUrl;
  final String? safetyNote;
  final String? region;
  final List<String> tags;
  final List<MediaModel> media;
  final bool isFeatured;
  final bool isVisible;
  final String? createdBy;
  final DateTime? createdAt;

  String get imageUrl {
    if (heroImageUrl != null && heroImageUrl!.isNotEmpty) return heroImageUrl!;
    if (media.isNotEmpty) return media.first.publicUrl;
    return '';
  }

  factory PlaceModel.fromJson(Map<String, dynamic> json) {
    final categoryJson = json['categories'] ?? json['category'];
    final mediaJson = json['media'];

    return PlaceModel(
      id: json['id'].toString(),
      title: json['title']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      latitude: doubleFromJson(json['latitude']),
      longitude: doubleFromJson(json['longitude']),
      categoryId: json['category_id']?.toString(),
      category: categoryJson is Map<String, dynamic>
          ? CategoryModel.fromJson(categoryJson)
          : null,
      heroImageUrl: json['hero_image_url']?.toString(),
      safetyNote: json['safety_note']?.toString(),
      region: json['region']?.toString(),
      tags: stringListFromJson(json['tags']),
      media: mediaJson is List
          ? mediaJson
                .whereType<Map<String, dynamic>>()
                .map(MediaModel.fromJson)
                .toList()
          : const [],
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
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'category_id': categoryId,
      'hero_image_url': heroImageUrl,
      'safety_note': safetyNote,
      'region': region,
      'tags': tags,
      'is_featured': isFeatured,
      'is_visible': isVisible,
    };
  }
}
