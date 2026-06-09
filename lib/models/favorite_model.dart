class FavoriteModel {
  const FavoriteModel({
    required this.id,
    required this.userId,
    required this.targetType,
    required this.targetId,
  });

  final String id;
  final String userId;
  final String targetType;
  final String targetId;

  factory FavoriteModel.fromJson(Map<String, dynamic> json) {
    return FavoriteModel(
      id: json['id'].toString(),
      userId: json['user_id'].toString(),
      targetType: json['target_type'].toString(),
      targetId: json['target_id'].toString(),
    );
  }
}
