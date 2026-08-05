import 'package:isar/isar.dart';
import '../../../../domain/entities/profile_entity.dart';
import '../fast_hash.dart';

part 'profile_model.g.dart';

@collection
class ProfileModel {
  Id get isarId => fastHash(id);

  @Index(unique: true, replace: true)
  final String id;
  final String name;
  final String email;
  final String avatarUrl;
  final String role;
  final String bio;
  final String joinedDate;
  final String appVersion;
  final DateTime createdAt;
  final DateTime updatedAt;

  ProfileModel({
    required this.id,
    this.name = 'Akmal',
    this.email = 'akmal@vysera.app',
    this.avatarUrl = '',
    this.role = 'Workspace Architect',
    this.bio = '',
    this.joinedDate = '2026-08-01',
    this.appVersion = 'v1.0.0-MVP',
    required this.createdAt,
    required this.updatedAt,
  });

  factory ProfileModel.fromEntity(ProfileEntity entity) {
    return ProfileModel(
      id: entity.id,
      name: entity.name,
      email: entity.email,
      avatarUrl: entity.avatarUrl,
      role: entity.role,
      bio: entity.bio,
      joinedDate: entity.joinedDate,
      appVersion: entity.appVersion,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  ProfileEntity toEntity() {
    return ProfileEntity(
      id: id,
      name: name,
      email: email,
      avatarUrl: avatarUrl,
      role: role,
      bio: bio,
      joinedDate: joinedDate,
      appVersion: appVersion,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
