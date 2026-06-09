class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    this.iconName = 'place',
    this.colorHex = '#1C6B58',
    this.isVisible = true,
  });

  final String id;
  final String name;
  final String slug;
  final String iconName;
  final String colorHex;
  final bool isVisible;

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'].toString(),
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      iconName: json['icon_name']?.toString() ?? 'place',
      colorHex: json['color_hex']?.toString() ?? '#1C6B58',
      isVisible: json['is_visible'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'icon_name': iconName,
      'color_hex': colorHex,
      'is_visible': isVisible,
    };
  }
}
