import { Entity } from '../Entity.js';

/**
 * Conversation Domain Entity
 * Represents an AI Workspace Intelligence conversation thread.
 * Framework Agnostic - Direct 1:1 Dart Class mapping for Flutter.
 */
export class ConversationEntity extends Entity {
  constructor({
    id = `conv_${Date.now()}_${Math.random().toString(36).substr(2, 4)}`,
    spaceId = null,
    title = 'Workspace Intelligence Session',
    messages = [],
    createdAt,
    updatedAt
  }) {
    super({ id, createdAt, updatedAt });
    this.spaceId = spaceId;
    this.title = title ? title.trim() : 'Workspace Intelligence Session';
    this.messages = Array.isArray(messages) ? messages : [];
  }

  addMessage({ role, content, toolCalls = [] }) {
    const msg = {
      id: `msg_${Date.now()}_${Math.random().toString(36).substr(2, 3)}`,
      role, // 'user' | 'assistant' | 'system'
      content,
      toolCalls: Array.isArray(toolCalls) ? toolCalls : [],
      timestamp: new Date().toISOString()
    };
    this.messages.push(msg);
    this.updatedAt = new Date().toISOString();
    return msg;
  }

  toJSON() {
    return {
      ...super.toJSON(),
      spaceId: this.spaceId,
      title: this.title,
      messages: this.messages
    };
  }
}
