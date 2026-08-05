import { Repository } from '../Repository.js';

/**
 * Conversation Repository Abstract Interface
 */
export class ConversationRepository extends Repository {
  async getConversationsBySpaceId(spaceId) {
    throw new Error('ConversationRepository.getConversationsBySpaceId() not implemented');
  }

  async getConversationById(id) {
    throw new Error('ConversationRepository.getConversationById() not implemented');
  }

  async saveConversation(conversationEntity) {
    throw new Error('ConversationRepository.saveConversation() not implemented');
  }

  async deleteConversation(id) {
    throw new Error('ConversationRepository.deleteConversation() not implemented');
  }
}
