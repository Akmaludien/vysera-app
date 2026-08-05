import { Repository } from '../Repository.js';

/**
 * Storage Repository Abstract Interface
 * Framework Agnostic contract for file metadata persistence.
 */
export class StorageRepository extends Repository {
  async getFilesBySpaceId(spaceId) {
    throw new Error('StorageRepository.getFilesBySpaceId() not implemented');
  }

  async getFileById(fileId) {
    throw new Error('StorageRepository.getFileById() not implemented');
  }

  async saveFile(fileEntity) {
    throw new Error('StorageRepository.saveFile() not implemented');
  }

  async deleteFile(fileId) {
    throw new Error('StorageRepository.deleteFile() not implemented');
  }

  async getAttachmentsByTarget(targetId, targetType) {
    throw new Error('StorageRepository.getAttachmentsByTarget() not implemented');
  }

  async addAttachment(attachmentEntity) {
    throw new Error('StorageRepository.addAttachment() not implemented');
  }
}
