import 'package:flutter/material.dart';
import '../../../core/domain/entities/file_entity.dart';

/// Preview category of a file — used for filtering, icon selection, and
/// deciding whether an inline placeholder preview can be rendered.
enum FilePreviewType { image, pdf, text, document, archive, generic }

/// File Preview Engine — Dart port of the Web MVP `PreviewService`.
///
/// Pure framework-agnostic helper service that maps a [FileEntity] to its
/// preview category and formats byte sizes. The Flutter icon/color mapping is
/// kept in a separate UI helper ([FilePreviewEngine.fileIcon]) so this engine
/// stays unit-testable without a widget tree.
class FilePreviewEngine {
  const FilePreviewEngine();

  /// Converts bytes to a human-readable string (e.g. 1024 → 1.0 KB).
  static String formatBytes(int bytes, {int decimals = 2}) {
    if (bytes <= 0) return '0 Bytes';
    const sizes = ['Bytes', 'KB', 'MB', 'GB', 'TB'];
    final k = 1024;
    var i = 0;
    var value = bytes.toDouble();
    while (value >= k && i < sizes.length - 1) {
      value /= k;
      i++;
    }
    final dm = decimals < 0 ? 0 : decimals;
    return '${value.toStringAsFixed(dm)} ${sizes[i]}';
  }

  /// Determines the preview category based on extension or mimeType.
  static FilePreviewType getPreviewType(FileEntity file) {
    final ext = file.extension.toLowerCase();
    final mime = file.mimeType.toLowerCase();

    if (mime.startsWith('image/') || const ['png', 'jpg', 'jpeg', 'gif', 'svg', 'webp'].contains(ext)) {
      return FilePreviewType.image;
    }
    if (mime == 'application/pdf' || ext == 'pdf') {
      return FilePreviewType.pdf;
    }
    if (mime.startsWith('text/') || const ['txt', 'md', 'json', 'yaml', 'csv', 'js', 'html', 'css'].contains(ext)) {
      return FilePreviewType.text;
    }
    if (const ['doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx'].contains(ext)) {
      return FilePreviewType.document;
    }
    if (const ['zip', 'rar', '7z', 'tar', 'gz'].contains(ext)) {
      return FilePreviewType.archive;
    }
    return FilePreviewType.generic;
  }

  /// Whether the file can be rendered inline as a placeholder preview.
  static bool canPreviewInline(FileEntity file) {
    switch (getPreviewType(file)) {
      case FilePreviewType.image:
      case FilePreviewType.pdf:
      case FilePreviewType.text:
        return true;
      case FilePreviewType.document:
      case FilePreviewType.archive:
      case FilePreviewType.generic:
        return false;
    }
  }

  /// Human-readable label for the preview category (matches Web MVP).
  static String previewLabel(FileEntity file) {
    switch (getPreviewType(file)) {
      case FilePreviewType.image:
        return 'Image Asset';
      case FilePreviewType.pdf:
        return 'PDF Document';
      case FilePreviewType.text:
        return 'Text / Code';
      case FilePreviewType.document:
        return 'Office Document';
      case FilePreviewType.archive:
        return 'Compressed Archive';
      case FilePreviewType.generic:
        return 'Binary File';
    }
  }

  /// Emoji icon for the preview category (matches Web MVP).
  static String previewEmoji(FileEntity file) {
    switch (getPreviewType(file)) {
      case FilePreviewType.image:
        return '🖼️';
      case FilePreviewType.pdf:
        return '📄';
      case FilePreviewType.text:
        return '📝';
      case FilePreviewType.document:
        return '📊';
      case FilePreviewType.archive:
        return '📦';
      case FilePreviewType.generic:
        return '📎';
    }
  }

  /// Material icon for the preview category (UI helper).
  static IconData fileIcon(FileEntity file) {
    switch (getPreviewType(file)) {
      case FilePreviewType.image:
        return Icons.image_outlined;
      case FilePreviewType.pdf:
        return Icons.picture_as_pdf_outlined;
      case FilePreviewType.text:
        return Icons.description_outlined;
      case FilePreviewType.document:
        return Icons.table_chart_outlined;
      case FilePreviewType.archive:
        return Icons.folder_zip_outlined;
      case FilePreviewType.generic:
        return Icons.insert_drive_file_outlined;
    }
  }

  /// Accent color for the preview category (UI helper).
  static Color fileColor(FileEntity file) {
    switch (getPreviewType(file)) {
      case FilePreviewType.image:
        return Colors.pink;
      case FilePreviewType.pdf:
        return Colors.redAccent;
      case FilePreviewType.text:
        return Colors.indigo;
      case FilePreviewType.document:
        return Colors.teal;
      case FilePreviewType.archive:
        return Colors.orange;
      case FilePreviewType.generic:
        return Colors.blueGrey;
    }
  }
}
