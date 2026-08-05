import { StorageRepository } from '../domain/repositories/StorageRepository.js';
import { FileEntity } from '../domain/entities/FileEntity.js';
import { AttachmentEntity } from '../domain/entities/AttachmentEntity.js';

export class LocalStorageFileRepository extends StorageRepository {
  static FILES_KEY = 'vysera_files_v1';
  static ATTACHMENTS_KEY = 'vysera_attachments_v1';

  static DEFAULT_FILES = [
    {
      id: 'file_q4_roadmap',
      name: 'Vysera_Q4_Product_Roadmap.pdf',
      sizeBytes: 2516582, // ~2.4 MB
      mimeType: 'application/pdf',
      extension: 'pdf',
      url: 'https://vysera.app/mock/Vysera_Q4_Product_Roadmap.pdf',
      spaceId: 'spc_q4_strategy',
      tags: ['roadmap', 'strategy', 'v1.0'],
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString()
    },
    {
      id: 'file_arch_diagram',
      name: 'Architecture_Clean_Layers.png',
      sizeBytes: 870400, // ~850 KB
      mimeType: 'image/png',
      extension: 'png',
      url: 'https://vysera.app/mock/Architecture_Clean_Layers.png',
      spaceId: 'spc_q4_strategy',
      tags: ['architecture', 'flutter-ready'],
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString()
    },
    {
      id: 'file_habits_sheet',
      name: 'Daily_Habits_Tracker.xlsx',
      sizeBytes: 122880, // ~120 KB
      mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      extension: 'xlsx',
      url: 'https://vysera.app/mock/Daily_Habits_Tracker.xlsx',
      spaceId: 'spc_personal_life',
      tags: ['habits', 'personal'],
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString()
    }
  ];

  async getFilesBySpaceId(spaceId) {
    const files = await this._getAllFiles();
    if (!spaceId) return files;
    return files.filter((f) => f.spaceId === spaceId);
  }

  async getFileById(fileId) {
    const files = await this._getAllFiles();
    return files.find((f) => f.id === fileId) || null;
  }

  async saveFile(fileEntity) {
    const files = await this._getAllFiles();
    const index = files.findIndex((f) => f.id === fileEntity.id);
    if (index !== -1) {
      files[index] = fileEntity;
    } else {
      files.unshift(fileEntity);
    }
    this._saveFilesList(files);
    return fileEntity;
  }

  async deleteFile(fileId) {
    let files = await this._getAllFiles();
    files = files.filter((f) => f.id !== fileId);
    this._saveFilesList(files);
    return true;
  }

  async getAttachmentsByTarget(targetId, targetType) {
    const attachments = await this._getAllAttachments();
    return attachments.filter((a) => a.targetId === targetId && a.targetType === targetType);
  }

  async addAttachment(attachmentEntity) {
    const attachments = await this._getAllAttachments();
    attachments.push(attachmentEntity);
    this._saveAttachmentsList(attachments);
    return attachmentEntity;
  }

  async _getAllFiles() {
    try {
      const raw = localStorage.getItem(LocalStorageFileRepository.FILES_KEY);
      if (!raw) {
        const defaults = LocalStorageFileRepository.DEFAULT_FILES.map((f) => new FileEntity(f));
        this._saveFilesList(defaults);
        return defaults;
      }
      const list = JSON.parse(raw);
      return list.map((item) => new FileEntity(item));
    } catch (err) {
      console.error('Failed to read files from localStorage:', err);
      return [];
    }
  }

  async _getAllAttachments() {
    try {
      const raw = localStorage.getItem(LocalStorageFileRepository.ATTACHMENTS_KEY);
      if (!raw) return [];
      const list = JSON.parse(raw);
      return list.map((item) => new AttachmentEntity(item));
    } catch (err) {
      console.error('Failed to read attachments from localStorage:', err);
      return [];
    }
  }

  _saveFilesList(list) {
    try {
      const serialized = JSON.stringify(list.map((f) => f.toJSON()));
      localStorage.setItem(LocalStorageFileRepository.FILES_KEY, serialized);
    } catch (err) {
      console.error('Failed to write files to localStorage:', err);
    }
  }

  _saveAttachmentsList(list) {
    try {
      const serialized = JSON.stringify(list.map((a) => a.toJSON()));
      localStorage.setItem(LocalStorageFileRepository.ATTACHMENTS_KEY, serialized);
    } catch (err) {
      console.error('Failed to write attachments to localStorage:', err);
    }
  }
}

export const localStorageFileRepository = new LocalStorageFileRepository();
