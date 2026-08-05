/**
 * File Preview & Size Formatting Domain Service
 * Pure framework-agnostic helper service.
 */
export class PreviewService {
  /**
   * Converts bytes to human-readable string (e.g. 1024 -> 1.0 KB, 2500000 -> 2.38 MB)
   */
  static formatBytes(bytes, decimals = 2) {
    if (!bytes || bytes === 0) return '0 Bytes';
    const k = 1024;
    const dm = decimals < 0 ? 0 : decimals;
    const sizes = ['Bytes', 'KB', 'MB', 'GB', 'TB'];
    const i = Math.floor(Math.log(bytes) / Math.log(k));
    return parseFloat((bytes / Math.pow(k, i)).toFixed(dm)) + ' ' + sizes[i];
  }

  /**
   * Determines icon and preview type based on FileEntity extension or mimeType
   */
  static getPreviewMeta(fileEntity) {
    const ext = fileEntity.extension.toLowerCase();
    const mime = fileEntity.mimeType.toLowerCase();

    if (mime.startsWith('image/') || ['png', 'jpg', 'jpeg', 'gif', 'svg', 'webp'].includes(ext)) {
      return { type: 'image', icon: '🖼️', canPreviewInline: true, label: 'Image Asset' };
    }

    if (mime === 'application/pdf' || ext === 'pdf') {
      return { type: 'pdf', icon: '📄', canPreviewInline: true, label: 'PDF Document' };
    }

    if (mime.startsWith('text/') || ['txt', 'md', 'json', 'yaml', 'csv', 'js', 'html', 'css'].includes(ext)) {
      return { type: 'text', icon: '📝', canPreviewInline: true, label: 'Text / Code' };
    }

    if (['doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx'].includes(ext)) {
      return { type: 'document', icon: '📊', canPreviewInline: false, label: 'Office Document' };
    }

    if (['zip', 'rar', '7z', 'tar', 'gz'].includes(ext)) {
      return { type: 'archive', icon: '📦', canPreviewInline: false, label: 'Compressed Archive' };
    }

    return { type: 'generic', icon: '📎', canPreviewInline: false, label: 'Binary File' };
  }
}
