class AppUserModel {
  const AppUserModel({
    required this.id,
    this.email,
    this.role = 'user',
    this.isAnonymous = false,
  });

  final String id;
  final String? email;
  final String role;
  final bool isAnonymous;

  bool get isAdmin => role == 'admin';
  bool get isGuest => isAnonymous;

  factory AppUserModel.fromJson(Map<String, dynamic> json) {
    return AppUserModel(
      id: json['id'].toString(),
      email: json['email']?.toString(),
      role: json['role']?.toString() ?? 'user',
      isAnonymous: json['is_anonymous'] as bool? ?? false,
    );
  }
}
