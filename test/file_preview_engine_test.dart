import 'package:flutter_test/flutter_test.dart';
import 'package:vysera/core/domain/entities/file_entity.dart';
import 'package:vysera/features/files/engine/file_preview_engine.dart';

/// Behavioral verification for the File Preview Engine (Web MVP PreviewService port).
void main() {
  group('FilePreviewEngine.formatBytes', () {
    test('formats bytes to human-readable strings', () {
      expect(FilePreviewEngine.formatBytes(0), '0 Bytes');
      expect(FilePreviewEngine.formatBytes(1024), '1.00 KB');
      expect(FilePreviewEngine.formatBytes(1250000), '1.19 MB');
      expect(FilePreviewEngine.formatBytes(1542000), '1.47 MB');
      expect(FilePreviewEngine.formatBytes(5 * 1024 * 1024 * 1024), '5.00 GB');
    });
  });

  group('FilePreviewEngine.getPreviewType', () {
    FileEntity file({required String extension, String mimeType = 'application/octet-stream'}) {
      final now = DateTime(2025, 1, 15);
      return FileEntity(
        id: 'f1',
        name: 'file.$extension',
        sizeBytes: 1024,
        mimeType: mimeType,
        extension: extension,
        storagePath: '/uploads/file.$extension',
        createdAt: now,
        updatedAt: now,
      );
    }

    test('detects image type from extension or mime', () {
      expect(FilePreviewEngine.getPreviewType(file(extension: 'png')), FilePreviewType.image);
      expect(FilePreviewEngine.getPreviewType(file(extension: 'jpg')), FilePreviewType.image);
      expect(FilePreviewEngine.getPreviewType(file(extension: 'svg', mimeType: 'image/svg+xml')), FilePreviewType.image);
      expect(FilePreviewEngine.getPreviewType(file(extension: 'bin', mimeType: 'image/webp')), FilePreviewType.image);
    });

    test('detects pdf type', () {
      expect(FilePreviewEngine.getPreviewType(file(extension: 'pdf')), FilePreviewType.pdf);
      expect(FilePreviewEngine.getPreviewType(file(extension: 'bin', mimeType: 'application/pdf')), FilePreviewType.pdf);
    });

    test('detects text/code type', () {
      expect(FilePreviewEngine.getPreviewType(file(extension: 'txt', mimeType: 'text/plain')), FilePreviewType.text);
      expect(FilePreviewEngine.getPreviewType(file(extension: 'md')), FilePreviewType.text);
      expect(FilePreviewEngine.getPreviewType(file(extension: 'json')), FilePreviewType.text);
    });

    test('detects office document type', () {
      expect(FilePreviewEngine.getPreviewType(file(extension: 'docx')), FilePreviewType.document);
      expect(FilePreviewEngine.getPreviewType(file(extension: 'xlsx')), FilePreviewType.document);
    });

    test('detects archive type', () {
      expect(FilePreviewEngine.getPreviewType(file(extension: 'zip')), FilePreviewType.archive);
      expect(FilePreviewEngine.getPreviewType(file(extension: 'rar')), FilePreviewType.archive);
    });

    test('falls back to generic', () {
      expect(FilePreviewEngine.getPreviewType(file(extension: 'xyz')), FilePreviewType.generic);
    });
  });

  group('FilePreviewEngine.canPreviewInline / label / emoji', () {
    FileEntity file({required String extension}) {
      final now = DateTime(2025, 1, 15);
      return FileEntity(
        id: 'f1',
        name: 'file.$extension',
        sizeBytes: 1024,
        extension: extension,
        storagePath: '/uploads/file.$extension',
        createdAt: now,
        updatedAt: now,
      );
    }

    test('image/pdf/text are inline-previewable; others are not', () {
      expect(FilePreviewEngine.canPreviewInline(file(extension: 'png')), isTrue);
      expect(FilePreviewEngine.canPreviewInline(file(extension: 'pdf')), isTrue);
      expect(FilePreviewEngine.canPreviewInline(file(extension: 'txt')), isTrue);
      expect(FilePreviewEngine.canPreviewInline(file(extension: 'docx')), isFalse);
      expect(FilePreviewEngine.canPreviewInline(file(extension: 'zip')), isFalse);
      expect(FilePreviewEngine.canPreviewInline(file(extension: 'xyz')), isFalse);
    });

    test('labels match Web MVP', () {
      expect(FilePreviewEngine.previewLabel(file(extension: 'png')), 'Image Asset');
      expect(FilePreviewEngine.previewLabel(file(extension: 'pdf')), 'PDF Document');
      expect(FilePreviewEngine.previewLabel(file(extension: 'md')), 'Text / Code');
      expect(FilePreviewEngine.previewLabel(file(extension: 'docx')), 'Office Document');
      expect(FilePreviewEngine.previewLabel(file(extension: 'zip')), 'Compressed Archive');
      expect(FilePreviewEngine.previewLabel(file(extension: 'xyz')), 'Binary File');
    });

    test('emoji icons match Web MVP', () {
      expect(FilePreviewEngine.previewEmoji(file(extension: 'png')), '🖼️');
      expect(FilePreviewEngine.previewEmoji(file(extension: 'pdf')), '📄');
      expect(FilePreviewEngine.previewEmoji(file(extension: 'md')), '📝');
      expect(FilePreviewEngine.previewEmoji(file(extension: 'docx')), '📊');
      expect(FilePreviewEngine.previewEmoji(file(extension: 'zip')), '📦');
      expect(FilePreviewEngine.previewEmoji(file(extension: 'xyz')), '📎');
    });
  });
}
