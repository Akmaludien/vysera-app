import {
  createCard,
  createButton,
  createBadge,
  createInput,
  createFileDetailModal,
  showToast,
  showConfirmModal,
  createEmptyState
} from '@/design_system/index.js';
import {
  GetFilesUseCase,
  DeleteFileUseCase,
  localStorageFileRepository,
  spaceContextManager,
  PreviewService
} from '@/core/index.js';

export function renderFilesView(container) {
  container.innerHTML = '';

  const getFilesUseCase = new GetFilesUseCase(localStorageFileRepository);
  const deleteFileUseCase = new DeleteFileUseCase(localStorageFileRepository);

  const fileDetailModal = createFileDetailModal({
    onDelete: async (fileId) => {
      showConfirmModal({
        title: 'Delete File',
        message: 'Are you sure you want to delete this file attachment?',
        confirmLabel: 'Delete File',
        onConfirm: async () => {
          await deleteFileUseCase.execute(fileId);
          showToast({ type: 'success', message: 'File deleted successfully' });
          await loadAndRender();
        }
      });
    }
  });
  document.body.appendChild(fileDetailModal.element);

  const wrapper = document.createElement('div');
  wrapper.style.display = 'flex';
  wrapper.style.flexDirection = 'column';
  wrapper.style.gap = '24px';

  // --- TOP CONTROL BAR (Search, Filters, Sort, View Toggle) ---
  const controlCard = createCard({
    content: (() => {
      const box = document.createElement('div');
      box.style.display = 'flex';
      box.style.flexDirection = 'column';
      box.style.gap = '16px';

      // Active Context Banner
      const contextBanner = document.createElement('div');
      contextBanner.style.display = 'flex';
      contextBanner.style.justifyContent = 'space-between';
      contextBanner.style.alignItems = 'center';
      contextBanner.style.flexWrap = 'wrap';
      contextBanner.style.gap = '12px';

      const contextInfo = document.createElement('div');
      const activeSpc = spaceContextManager.activeSpace;
      contextInfo.innerHTML = `
        <span class="text-label-sm text-muted">Active Space Context:</span>
        <h2 class="text-headline-lg" style="margin-top: 2px;">${activeSpc ? activeSpc.icon + ' ' + activeSpc.name : 'All Spaces'}</h2>
      `;
      contextBanner.appendChild(contextInfo);

      const countBadge = createBadge({
        label: 'Files Module M2.2 UI',
        variant: 'teal'
      });
      contextBanner.appendChild(countBadge);
      box.appendChild(contextBanner);

      // Search & Filters Row
      const filterRow = document.createElement('div');
      filterRow.style.display = 'flex';
      filterRow.style.gap = '12px';
      filterRow.style.flexWrap = 'wrap';
      filterRow.style.alignItems = 'center';

      const searchInput = createInput({
        placeholder: 'Search files by name or tag...',
        iconLeading: '🔍',
        onChange: (val) => {
          searchQuery = val.toLowerCase().trim();
          renderFilesList();
        }
      });
      searchInput.style.flex = '1';
      searchInput.style.minWidth = '220px';

      // Category Chips
      const catSelector = document.createElement('div');
      catSelector.className = 'vys-type-selector';
      const categories = [
        { id: 'all', label: 'All Files' },
        { id: 'image', label: '🖼️ Images' },
        { id: 'document', label: '📄 Documents' },
        { id: 'archive', label: '📦 Archives' }
      ];

      categories.forEach((cat) => {
        const btn = document.createElement('button');
        btn.className = `vys-type-chip${cat.id === selectedCategory ? ' vys-type-chip--active' : ''}`;
        btn.textContent = cat.label;
        btn.addEventListener('click', () => {
          selectedCategory = cat.id;
          catSelector.querySelectorAll('.vys-type-chip').forEach((c) => c.classList.remove('vys-type-chip--active'));
          btn.classList.add('vys-type-chip--active');
          renderFilesList();
        });
        catSelector.appendChild(btn);
      });

      filterRow.appendChild(searchInput);
      filterRow.appendChild(catSelector);
      box.appendChild(filterRow);

      return box;
    })()
  });

  wrapper.appendChild(controlCard);

  // Grid Container
  const grid = document.createElement('div');
  grid.style.display = 'grid';
  grid.style.gridTemplateColumns = 'repeat(auto-fill, minmax(280px, 1fr))';
  grid.style.gap = '20px';

  wrapper.appendChild(grid);
  container.appendChild(wrapper);

  // State
  let rawFiles = [];
  let searchQuery = '';
  let selectedCategory = 'all';
  let sortBy = 'newest';

  // Subscribe to SpaceContextManager updates
  const unsubscribe = spaceContextManager.subscribe(async () => {
    await loadAndRender();
  });

  async function loadAndRender() {
    const activeSpace = spaceContextManager.activeSpace;
    const spaceId = activeSpace ? activeSpace.id : null;
    const res = await getFilesUseCase.execute(spaceId);

    if (res.isSuccess) {
      rawFiles = res.value;
      renderFilesList();
    } else {
      showToast({ type: 'error', message: 'Failed to load space files' });
    }
  }

  function renderFilesList() {
    grid.innerHTML = '';
    let list = [...rawFiles];

    // 1. Filter by Search Query
    if (searchQuery) {
      list = list.filter(
        (f) =>
          f.name.toLowerCase().includes(searchQuery) ||
          f.tags.some((t) => t.toLowerCase().includes(searchQuery))
      );
    }

    // 2. Filter by Category
    if (selectedCategory !== 'all') {
      list = list.filter((f) => {
        const meta = PreviewService.getPreviewMeta(f);
        if (selectedCategory === 'image') return meta.type === 'image';
        if (selectedCategory === 'document') return meta.type === 'pdf' || meta.type === 'document' || meta.type === 'text';
        if (selectedCategory === 'archive') return meta.type === 'archive';
        return true;
      });
    }

    // 3. Sort List
    if (sortBy === 'newest') {
      list.sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt));
    } else if (sortBy === 'size') {
      list.sort((a, b) => b.sizeBytes - a.sizeBytes);
    } else if (sortBy === 'name') {
      list.sort((a, b) => a.name.localeCompare(b.name));
    }

    if (list.length === 0) {
      grid.appendChild(
        createEmptyState({
          icon: '📁',
          title: 'No Files in Active Space',
          description: `No file attachments match filter category "${selectedCategory.toUpperCase()}" in active space.`
        })
      );
      return;
    }

    list.forEach((file) => {
      const meta = PreviewService.getPreviewMeta(file);
      const formattedSize = PreviewService.formatBytes(file.sizeBytes);

      const card = createCard({
        title: `${meta.icon} ${file.name}`,
        subtitle: `${meta.label} • ${formattedSize}`,
        interactive: true,
        onClick: () => fileDetailModal.open(file),
        content: (() => {
          const body = document.createElement('div');
          body.style.display = 'flex';
          body.style.flexDirection = 'column';
          body.style.gap = '8px';

          const tagsRow = document.createElement('div');
          tagsRow.style.display = 'flex';
          tagsRow.style.gap = '4px';
          tagsRow.style.flexWrap = 'wrap';

          if (file.tags && file.tags.length > 0) {
            file.tags.forEach((t) => {
              tagsRow.appendChild(createBadge({ label: `#${t}`, variant: 'primary' }));
            });
          }

          body.appendChild(tagsRow);
          return body;
        })(),
        footer: (() => {
          const footerBox = document.createElement('div');
          footerBox.style.display = 'flex';
          footerBox.style.justifyContent = 'space-between';
          footerBox.style.alignItems = 'center';
          footerBox.style.width = '100%';

          const extBadge = createBadge({
            label: `.${file.extension.toUpperCase()}`,
            variant: 'teal'
          });

          const inspectBtn = createButton({
            label: 'View Details →',
            variant: 'ghost',
            size: 'sm',
            onClick: (e) => {
              e.stopPropagation();
              fileDetailModal.open(file);
            }
          });

          footerBox.appendChild(extBadge);
          footerBox.appendChild(inspectBtn);
          return footerBox;
        })()
      });

      grid.appendChild(card);
    });
  }

  loadAndRender();
  return { unsubscribe };
}
