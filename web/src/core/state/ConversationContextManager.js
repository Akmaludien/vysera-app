import {
  localStorageConversationRepository,
  AskWorkspaceAssistantUseCase,
  spaceContextManager
} from '../index.js';

export class ConversationContextManager {
  constructor() {
    this.repo = localStorageConversationRepository;
    this.askUseCase = new AskWorkspaceAssistantUseCase(this.repo);

    this.conversations = [];
    this.activeConversation = null;
    this.isProcessing = false;
    this.listeners = new Set();
  }

  async init() {
    spaceContextManager.subscribe(() => {
      this.refresh();
    });
    await this.refresh();
  }

  async refresh() {
    const activeSpace = spaceContextManager.activeSpace;
    const spaceId = activeSpace ? activeSpace.id : null;

    this.conversations = await this.repo.getConversationsBySpaceId(spaceId);
    if (this.conversations.length > 0) {
      if (!this.activeConversation || !this.conversations.some((c) => c.id === this.activeConversation.id)) {
        this.activeConversation = this.conversations[0];
      }
    } else {
      this.activeConversation = null;
    }
    this.notify();
  }

  async sendMessage(userMessage, toolIntent = null) {
    if (!userMessage || userMessage.trim().length === 0) return;

    this.isProcessing = true;
    this.notify();

    const activeSpace = spaceContextManager.activeSpace;
    const spaceId = activeSpace ? activeSpace.id : null;
    const convId = this.activeConversation ? this.activeConversation.id : null;

    const res = await this.askUseCase.execute({
      userMessage,
      conversationId: convId,
      spaceId,
      toolIntent
    });

    this.isProcessing = false;

    if (res.isSuccess) {
      this.activeConversation = res.value.conversation;
      await this.refresh();
    } else {
      this.notify();
    }

    return res;
  }

  subscribe(listener) {
    this.listeners.add(listener);
    listener({
      activeConversation: this.activeConversation,
      conversations: this.conversations,
      isProcessing: this.isProcessing
    });
    return () => this.listeners.delete(listener);
  }

  notify() {
    const state = {
      activeConversation: this.activeConversation,
      conversations: this.conversations,
      isProcessing: this.isProcessing
    };
    this.listeners.forEach((fn) => fn(state));
  }
}

export const conversationContextManager = new ConversationContextManager();
