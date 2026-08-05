import { ConversationRepository } from '../domain/repositories/ConversationRepository.js';
import { ConversationEntity } from '../domain/entities/ConversationEntity.js';

export class LocalStorageConversationRepository extends ConversationRepository {
  static STORAGE_KEY = 'vysera_ai_conversations_v1';

  async getConversationsBySpaceId(spaceId) {
    const list = await this._getAll();
    if (!spaceId) return list;
    return list.filter((c) => c.spaceId === spaceId);
  }

  async getConversationById(id) {
    const list = await this._getAll();
    return list.find((c) => c.id === id) || null;
  }

  async saveConversation(conversationEntity) {
    const list = await this._getAll();
    const index = list.findIndex((c) => c.id === conversationEntity.id);
    if (index !== -1) {
      list[index] = conversationEntity;
    } else {
      list.unshift(conversationEntity);
    }
    this._saveList(list);
    return conversationEntity;
  }

  async deleteConversation(id) {
    let list = await this._getAll();
    list = list.filter((c) => c.id !== id);
    this._saveList(list);
    return true;
  }

  async _getAll() {
    try {
      const raw = localStorage.getItem(LocalStorageConversationRepository.STORAGE_KEY);
      if (!raw) return [];
      const list = JSON.parse(raw);
      return list.map((item) => new ConversationEntity(item));
    } catch (err) {
      console.error('Failed to read conversations from localStorage:', err);
      return [];
    }
  }

  _saveList(list) {
    try {
      const serialized = JSON.stringify(list.map((c) => c.toJSON()));
      localStorage.setItem(LocalStorageConversationRepository.STORAGE_KEY, serialized);
    } catch (err) {
      console.error('Failed to write conversations to localStorage:', err);
    }
  }
}

export const localStorageConversationRepository = new LocalStorageConversationRepository();
