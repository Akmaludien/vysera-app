import { createButton } from './Button.js';
import { createBadge } from './Badge.js';
import { PreviewService, mockStorageProvider } from '../../core/index.js';

export function createFileDetailModal({ onDelete = null } = {}) {
  const backdrop = document.createElement('div');
  backdrop.className = 'vys-modal-backdrop';

  const modal = document.createElement('div');
  modal.className = 'vys-file-modal';

  let currentFile = null;

  // Header
  const header = document.createElement('div');
  header.className = 'vys-capture-modal__header';
  const titleEl = document.createElement('h2');
  titleEl.className = 'vys-capture-modal__title';
  titleEl.textContent = '📄 File Details';
  header.appendChild(titleEl);
  modal.appendChild(header);

  // Preview Box
  const previewBox = document.createElement('div');
  previewBox.className = 'vys-file-preview-box';
  modal.appendChild(previewBox);

  // Metadata Grid
  const metaGrid = document.createElement('div');
  metaGrid.className = 'vys-file-meta-grid';
  modal.appendChild(metaGrid);

  // Tags Container
  const tagsRow = document.createElement('div');
  tagsRow.style.display = 'flex';
  tagsRow.style.gap = '6px';
  tagsRow.style.flexWrap = 'wrap';
  modal.appendChild(tagsRow);

  // Actions
  const actionsRow = document.createElement('div');
  actionsRow.style.display = 'flex';
  actionsRow.style.justifyContent = 'space-between';
  actionsRow.style.alignItems = 'center';
  actionsRow.style.marginTop = '8px';

  const deleteBtn = createButton({
    label: 'Delete File',
    variant: 'ghost',
    size: 'sm',
    onClick: handleDelete
  });

  const closeBtn = createButton({
    label: 'Close',
    variant: 'primary',
    size: 'sm',
    onClick: close
  });

  actionsRow.appendChild(deleteBtn);
  actionsRow.appendChild(closeBtn);
  modal.appendChild(actionsRow);

  backdrop.appendChild(modal);

  backdrop.addEventListener('click', (e) => {
    if (e.target === backdrop) close();
  });

  async function handleDelete() {
    if (!currentFile) return;
    if (confirm(`Hapus berkas "${currentFile.name}"?`)) {
      if (onDelete) await onDelete(currentFile.id);
      close();
    }
  }

  async function open(fileEntity) {
    currentFile = fileEntity;
    const meta = PreviewService.getPreviewMeta(fileEntity);
    const formattedSize = PreviewService.formatBytes(fileEntity.sizeBytes);
    const mockUrl = await mockStorageProvider.getFileBlobUrl(fileEntity.id);

    titleEl.textContent = `${meta.icon} ${fileEntity.name}`;

    previewBox.innerHTML = `
      <div class="vys-file-preview-icon">${meta.icon}</div>
      <div class="text-label-sm"><strong>${meta.label}</strong> • ${formattedSize}</div>
      <a href="${mockUrl}" target="_blank" class="text-label-sm" style="color: var(--color-primary);">[Mock Blob Link]</a>
    `;

    metaGrid.innerHTML = `
      <div class="text-label-sm">
        <span class="text-muted">MIME Type:</span><br>
        <strong>${fileEntity.mimeType}</strong>
      </div>
      <div class="text-label-sm">
        <span class="text-muted">Extension:</span><br>
        <strong>.${fileEntity.extension.toUpperCase()}</strong>
      </div>
      <div class="text-label-sm">
        <span class="text-muted">File Size:</span><br>
        <strong>${formattedSize} (${fileEntity.sizeBytes.toLocaleString()} bytes)</strong>
      </div>
      <div class="text-label-sm">
        <span class="text-muted">Space Context:</span><br>
        <strong>${fileEntity.spaceId || 'Global'}</strong>
      </div>
    `;

    tagsRow.innerHTML = '';
    if (fileEntity.tags && fileEntity.tags.length > 0) {
      fileEntity.tags.forEach((tag) => {
        tagsRow.appendChild(createBadge({ label: `#${tag}`, variant: 'teal' }));
      });
    }

    backdrop.classList.add('vys-modal-backdrop--open');
  }

  function close() {
    backdrop.classList.remove('vys-modal-backdrop--open');
  }

  return { element: backdrop, open, close };
}
