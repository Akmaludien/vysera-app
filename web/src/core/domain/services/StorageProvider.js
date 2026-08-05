/**
 * StorageProvider Abstract Interface
 * Framework Agnostic service contract for storing and retrieving file binary/data payloads.
 * In Web MVP, this uses local mock/indexedDB data URLs. In Flutter, this delegates to PathProvider / S3.
 */
export class StorageProvider {
  async storeFileBlob(fileId, dataPayload) {
    throw new Error('StorageProvider.storeFileBlob() not implemented');
  }

  async getFileBlobUrl(fileId) {
    throw new Error('StorageProvider.getFileBlobUrl() not implemented');
  }

  async deleteFileBlob(fileId) {
    throw new Error('StorageProvider.deleteFileBlob() not implemented');
  }
}
