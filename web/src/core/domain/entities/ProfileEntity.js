import { Entity } from '../Entity.js';

/**
 * Profile Domain Entity
 * Represents user identity, workspace role, and application version metadata.
 * Framework Agnostic - Direct 1:1 Dart Class mapping for Flutter.
 */
export class ProfileEntity extends Entity {
  constructor({
    id = 'user_akmal_profile',
    name = 'Akmal',
    email = 'akmal@vysera.app',
    avatarUrl = 'https://api.dicebear.com/7.x/avataaars/svg?seed=Akmal',
    role = 'Workspace Architect',
    bio = 'Building Vysera Clean Architecture Web & Flutter MVP.',
    joinedDate = '2026-08-01',
    appVersion = 'v1.0.0-MVP',
    createdAt,
    updatedAt
  }) {
    super({ id, createdAt, updatedAt });
    this.name = name ? name.trim() : 'User';
    this.email = email ? email.trim() : '';
    this.avatarUrl = avatarUrl;
    this.role = role ? role.trim() : 'Workspace Member';
    this.bio = bio ? bio.trim() : '';
    this.joinedDate = joinedDate;
    this.appVersion = appVersion;
  }

  toJSON() {
    return {
      ...super.toJSON(),
      name: this.name,
      email: this.email,
      avatarUrl: this.avatarUrl,
      role: this.role,
      bio: this.bio,
      joinedDate: this.joinedDate,
      appVersion: this.appVersion
    };
  }
}
