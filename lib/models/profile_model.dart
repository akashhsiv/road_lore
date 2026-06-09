class ProfileModel {
  const ProfileModel({
    required this.userId,
    this.displayName,
    this.avatarUrl,
    this.bio,
    this.homeRegion,
  });

  final String userId;
  final String? displayName;
  final String? avatarUrl;
  final String? bio;
  final String? homeRegion;

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      userId: json['user_id'].toString(),
      displayName: json['display_name']?.toString(),
      avatarUrl: json['avatar_url']?.toString(),
      bio: json['bio']?.toString(),
      homeRegion: json['home_region']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'display_name': displayName,
      'avatar_url': avatarUrl,
      'bio': bio,
      'home_region': homeRegion,
    };
  }
}
