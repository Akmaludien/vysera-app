import 'base_entity.dart';

class ProfileEntity extends BaseEntity {
  final String name;
  final String email;
  final String avatarUrl;
  final String role;
  final String bio;
  final String joinedDate;
  final String appVersion;

  const ProfileEntity({
    required super.id,
    this.name = 'Akmal',
    this.email = 'akmal@vysera.app',
    this.avatarUrl = 'https://api.dicebear.com/7.x/avataaars/svg?seed=Akmal',
    this.role = 'Workspace Architect',
    this.bio = 'Building Vysera Clean Architecture Web & Flutter MVP.',
    this.joinedDate = '2026-08-01',
    this.appVersion = 'v1.0.0-MVP',
    required super.createdAt,
    required super.updatedAt,
  });

  ProfileEntity copyWith({
    String? name,
    String? email,
    String? avatarUrl,
    String? role,
    String? bio,
    String? joinedDate,
    String? appVersion,
    DateTime? updatedAt,
  }) {
    return ProfileEntity(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      role: role ?? this.role,
      bio: bio ?? this.bio,
      joinedDate: joinedDate ?? this.joinedDate,
      appVersion: appVersion ?? this.appVersion,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'avatarUrl': avatarUrl,
        'role': role,
        'bio': bio,
        'joinedDate': joinedDate,
        'appVersion': appVersion,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory ProfileEntity.fromJson(Map<String, dynamic> json) => ProfileEntity(
        id: json['id'] as String? ?? 'user_akmal_profile',
        name: json['name'] as String? ?? 'Akmal',
        email: json['email'] as String? ?? 'akmal@vysera.app',
        avatarUrl: json['avatarUrl'] as String? ?? '',
        role: json['role'] as String? ?? 'Workspace Architect',
        bio: json['bio'] as String? ?? '',
        joinedDate: json['joinedDate'] as String? ?? '2026-08-01',
        appVersion: json['appVersion'] as String? ?? 'v1.0.0-MVP',
        createdAt: DateTime.parse(json['createdAt'] as String? ?? DateTime.now().toIso8601String()),
        updatedAt: DateTime.parse(json['updatedAt'] as String? ?? DateTime.now().toIso8601String()),
      );
}
