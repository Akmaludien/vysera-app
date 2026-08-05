import { Entity } from '../Entity.js';

/**
 * Settings Domain Entity
 * Represents global user preferences and application configuration in Vysera.
 * Framework Agnostic - Direct 1:1 Dart Class mapping for Flutter (shared_preferences / hive).
 */
export class SettingsEntity extends Entity {
  constructor({
    id = 'global_user_settings',
    theme = 'light', // 'light' | 'dark' | 'system'
    language = 'id', // 'id' | 'en'
    notificationsEnabled = true,
    soundEnabled = true,
    aiAutoSuggestions = true,
    defaultSpaceId = null,
    autoSaveInterval = 30, // seconds
    createdAt,
    updatedAt
  }) {
    super({ id, createdAt, updatedAt });
    this.theme = ['light', 'dark', 'system'].includes(theme) ? theme : 'light';
    this.language = ['id', 'en'].includes(language) ? language : 'id';
    this.notificationsEnabled = Boolean(notificationsEnabled);
    this.soundEnabled = Boolean(soundEnabled);
    this.aiAutoSuggestions = Boolean(aiAutoSuggestions);
    this.defaultSpaceId = defaultSpaceId;
    this.autoSaveInterval = Number(autoSaveInterval) || 30;
  }

  toJSON() {
    return {
      ...super.toJSON(),
      theme: this.theme,
      language: this.language,
      notificationsEnabled: this.notificationsEnabled,
      soundEnabled: this.soundEnabled,
      aiAutoSuggestions: this.aiAutoSuggestions,
      defaultSpaceId: this.defaultSpaceId,
      autoSaveInterval: this.autoSaveInterval
    };
  }
}
