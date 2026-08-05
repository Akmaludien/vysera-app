import { StorageProvider } from '../domain/services/StorageProvider.js';

export class MockStorageProvider extends StorageProvider {
  constructor() {
    super();
    this.memoryStore = new Map();
  }

  async storeFileBlob(fileId, dataPayload) {
    this.memoryStore.set(fileId, dataPayload);
    return `mock-blob://${fileId}`;
  }

  async getFileBlobUrl(fileId) {
    if (this.memoryStore.has(fileId)) {
      return this.memoryStore.get(fileId);
    }
    return `https://vysera.app/mock/${fileId}`;
  }

  async deleteFileBlob(fileId) {
    this.memoryStore.delete(fileId);
    return true;
  }
}

export const mockStorageProvider = new MockStorageProvider();
