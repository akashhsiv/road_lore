class MediaModel {
  const MediaModel({
    required this.id,
    required this.ownerTable,
    required this.ownerId,
    required this.storagePath,
    required this.publicUrl,
    this.kind = 'image',
    this.caption,
    this.sortOrder = 0,
  });

  final String id;
  final String ownerTable;
  final String ownerId;
  final String storagePath;
  final String publicUrl;
  final String kind;
  final String? caption;
  final int sortOrder;

  factory MediaModel.fromJson(Map<String, dynamic> json) {
    return MediaModel(
      id: json['id'].toString(),
      ownerTable: json['owner_table']?.toString() ?? '',
      ownerId: json['owner_id']?.toString() ?? '',
      storagePath: json['storage_path']?.toString() ?? '',
      publicUrl: json['public_url']?.toString() ?? '',
      kind: json['kind']?.toString() ?? 'image',
      caption: json['caption']?.toString(),
      sortOrder: json['sort_order'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner_table': ownerTable,
      'owner_id': ownerId,
      'storage_path': storagePath,
      'public_url': publicUrl,
      'kind': kind,
      'caption': caption,
      'sort_order': sortOrder,
    };
  }
}
