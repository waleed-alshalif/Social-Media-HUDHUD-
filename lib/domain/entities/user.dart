// lib/domain/entities/user.dart

class UserEntity {
  final String username;
  final String name;
  final String avatar;

  UserEntity({
    required this.username,
    required this.name,
    required this.avatar,
  });

  factory UserEntity.fromJson(Map<String, dynamic> json) {
    return UserEntity(
      username: json['username'],
      name: json['name'] ?? '',
      avatar: json['avatar'] ?? '',
    );
  }
}
