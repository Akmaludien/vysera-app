import {
  createCard,
  createButton,
  createBadge,
  createSpaceModal,
  showToast,
  showConfirmModal,
  createEmptyState
} from '@/design_system/index.js';
import { spaceContextManager } from '@/core/index.js';

export function renderSpacesListView(container, onNavigateToDetail = null) {
  container.innerHTML = '';

  const spaceModal = createSpaceModal();
  document.body.appendChild(spaceModal.element);

  const wrapper = document.createElement('div');
  wrapper.style.display = 'flex';
  wrapper.style.flexDirection = 'column';
  wrapper.style.gap = '24px';

  // --- HEADER ROW & FILTER CHIPS ---
  const topRow = document.createElement('div');
  topRow.style.display = 'flex';
  topRow.style.justifyContent = 'space-between';
  topRow.style.alignItems = 'center';
  topRow.style.flexWrap = 'wrap';
  topRow.style.gap = '16px';

  const filterGroup = document.createElement('div');
  filterGroup.className = 'vys-type-selector';

  let currentCategory = 'all';
  const categories = [
    { id: 'all', label: 'All Spaces' },
    { id: 'work', label: '💼 Work' },
    { id: 'personal', label: '🌿 Personal' },
    { id: 'study', label: '🎓 Study' }
  ];

  categories.forEach((cat) => {
    const btn = document.createElement('button');
    btn.className = `vys-type-chip${cat.id === currentCategory ? ' vys-type-chip--active' : ''}`;
    btn.textContent = cat.label;
    btn.addEventListener('click', () => {
      currentCategory = cat.id;
      filterGroup.querySelectorAll('.vys-type-chip').forEach((c) => c.classList.remove('vys-type-chip--active'));
      btn.classList.add('vys-type-chip--active');
      renderGrid();
    });
    filterGroup.appendChild(btn);
  });

  const createBtn = createButton({
    label: 'New Space',
    icon: '✨',
    variant: 'primary',
    onClick: () => spaceModal.open(null)
  });

  topRow.appendChild(filterGroup);
  topRow.appendChild(createBtn);
  wrapper.appendChild(topRow);

  // --- SPACES GRID CONTAINER ---
  const grid = document.createElement('div');
  grid.style.display = 'grid';
  grid.style.gridTemplateColumns = 'repeat(auto-fill, minmax(320px, 1fr))';
  grid.style.gap = '20px';

  wrapper.appendChild(grid);
  container.appendChild(wrapper);

  // Subscribe to SpaceContextManager updates for real-time reactive rendering
  const unsubscribe = spaceContextManager.subscribe(() => {
    renderGrid();
  });

  function renderGrid() {
    grid.innerHTML = '';
    const spaces = spaceContextManager.spaces;
    const activeSpace = spaceContextManager.activeSpace;

    const filtered = currentCategory === 'all' ? spaces : spaces.filter((s) => s.category === currentCategory);

    if (filtered.length === 0) {
      grid.appendChild(
        createEmptyState({
          icon: '🌌',
          title: 'No Spaces Found',
          description: 'No spaces exist in this category yet.',
          ctaLabel: 'Create New Space',
          onCta: () => spaceModal.open(null)
        })
      );
      return;
    }

    filtered.forEach((space) => {
      const isActive = activeSpace && activeSpace.id === space.id;

      const card = createCard({
        isBento: space.isFeatured || isActive,
        title: `${space.icon} ${space.name}`,
        subtitle: `Category: ${space.category.toUpperCase()}`,
        content: (() => {
          const body = document.createElement('div');
          body.style.display = 'flex';
          body.style.flexDirection = 'column';
          body.style.gap = '12px';

          const desc = document.createElement('p');
          desc.className = 'text-body-md';
          desc.textContent = space.description || 'Tidak ada deskripsi.';
          body.appendChild(desc);

          const badgeRow = document.createElement('div');
          badgeRow.style.display = 'flex';
          badgeRow.style.gap = '8px';

          if (isActive) {
            badgeRow.appendChild(createBadge({ label: 'ACTIVE CONTEXT', variant: 'primary' }));
          }
          if (space.isFeatured) {
            badgeRow.appendChild(createBadge({ label: 'FEATURED', variant: 'amber' }));
          }
          badgeRow.appendChild(createBadge({ label: space.category, variant: 'teal' }));

          body.appendChild(badgeRow);
          return body;
        })(),
        footer: (() => {
          const footerBox = document.createElement('div');
          footerBox.style.display = 'flex';
          footerBox.style.justifyContent = 'space-between';
          footerBox.style.alignItems = 'center';
          footerBox.style.width = '100%';

          const leftActions = document.createElement('div');
          leftActions.style.display = 'flex';
          leftActions.style.gap = '6px';

          if (!isActive) {
            leftActions.appendChild(
              createButton({
                label: 'Set Active',
                variant: 'secondary',
                size: 'sm',
                onClick: async (e) => {
                  e.stopPropagation();
                  await spaceContextManager.setActiveSpace(space.id);
                  showToast({ type: 'success', message: `Active context switched to "${space.name}"` });
                }
              })
            );
          }

          leftActions.appendChild(
            createButton({
              label: 'Edit',
              variant: 'outline',
              size: 'sm',
              onClick: (e) => {
                e.stopPropagation();
                spaceModal.open(space);
              }
            })
          );

          const rightActions = document.createElement('div');
          rightActions.style.display = 'flex';
          rightActions.style.gap = '6px';

          const deleteBtn = createButton({
            label: 'Delete',
            variant: 'ghost',
            size: 'sm',
            onClick: (e) => {
              e.stopPropagation();
              showConfirmModal({
                title: 'Delete Space',
                message: `Are you sure you want to delete Space "${space.name}"? All associated views will update.`,
                confirmLabel: 'Delete Space',
                onConfirm: async () => {
                  await spaceContextManager.deleteSpace(space.id);
                  showToast({ type: 'success', message: `Space "${space.name}" deleted` });
                }
              });
            }
          });

          const openBtn = createButton({
            label: 'Open Detail →',
            variant: 'ghost',
            size: 'sm',
            onClick: (e) => {
              e.stopPropagation();
              if (onNavigateToDetail) {
                onNavigateToDetail(space.id);
              } else {
                window.location.hash = `#/space-detail?id=${space.id}`;
              }
            }
          });

          rightActions.appendChild(deleteBtn);
          rightActions.appendChild(openBtn);

          footerBox.appendChild(leftActions);
          footerBox.appendChild(rightActions);
          return footerBox;
        })()
      });

      grid.appendChild(card);
    });
  }

  renderGrid();
  return { unsubscribe };
}
