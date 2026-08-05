import { UseCase } from '../UseCase.js';
import { FileEntity } from '../entities/FileEntity.js';

export class SaveFileUseCase extends UseCase {
  constructor(storageRepository) {
    super();
    this.storageRepository = storageRepository;
  }

  async execute({ name, sizeBytes, mimeType, extension, url, spaceId, tags }) {
    return this.runSafe(async () => {
      if (!spaceId) throw new Error('Cannot save file without an Active Space ID context.');
      const file = new FileEntity({ name, sizeBytes, mimeType, extension, url, spaceId, tags });
      return await this.storageRepository.saveFile(file);
    });
  }
}

export class DeleteFileUseCase extends UseCase {
  constructor(storageRepository) {
    super();
    this.storageRepository = storageRepository;
  }

  async execute(fileId) {
    return this.runSafe(async () => {
      return await this.storageRepository.deleteFile(fileId);
    });
  }
}
