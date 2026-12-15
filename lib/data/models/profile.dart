import 'app_role.dart';

class Profile {
  const Profile({
    required this.id,
    required this.fullName,
    required this.role,
    required this.isActive,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'] as String,
      fullName: (json['full_name'] as String?)?.trim() ?? '',
      role: AppRole.tryParse(json['role'] as String?),
      isActive: json['is_active'] == true,
    );
  }

  final String id;
  final String fullName;
  final AppRole? role;
  final bool isActive;
}
