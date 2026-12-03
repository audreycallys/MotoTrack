class ProfileModel {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? profileImageUrl;
  final String role;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ProfileModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.profileImageUrl,
    required this.role,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      profileImageUrl: json['profileImageUrl'] as String?,
      role: json['role'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  String get firstName {
    final trimmedName = name.trim();

    if (trimmedName.isEmpty) {
      return 'Customer';
    }

    return trimmedName.split(RegExp(r'\s+')).first;
  }

  bool get hasProfileImage {
    return profileImageUrl != null && profileImageUrl!.trim().isNotEmpty;
  }

  bool get isAdmin => role == 'admin';

  bool get isCustomer => role == 'customer';
}
