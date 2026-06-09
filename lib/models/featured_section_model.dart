class FeaturedSectionModel {
  const FeaturedSectionModel({
    required this.id,
    required this.title,
    required this.sectionKey,
    required this.contentType,
    this.isVisible = true,
    this.sortOrder = 0,
  });

  final String id;
  final String title;
  final String sectionKey;
  final String contentType;
  final bool isVisible;
  final int sortOrder;

  factory FeaturedSectionModel.fromJson(Map<String, dynamic> json) {
    return FeaturedSectionModel(
      id: json['id'].toString(),
      title: json['title']?.toString() ?? '',
      sectionKey: json['section_key']?.toString() ?? '',
      contentType: json['content_type']?.toString() ?? 'mixed',
      isVisible: json['is_visible'] as bool? ?? true,
      sortOrder: json['sort_order'] as int? ?? 0,
    );
  }
}
