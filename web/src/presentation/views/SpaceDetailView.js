import { createCard, createButton, createBadge, createSpaceModal } from '@/design_system/index.js';
import { spaceContextManager } from '@/core/index.js';

export function renderSpaceDetailView(container, spaceId) {
  container.innerHTML = '';

  const spaceModal = createSpaceModal();
  document.body.appendChild(spaceModal.element);

  const wrapper = document.createElement('div');
  wrapper.style.display = 'flex';
  wrapper.style.flexDirection = 'column';
  wrapper.style.gap = '24px';

  let currentSpace = spaceContextManager.spaces.find((s) => s.id === spaceId) || spaceContextManager.activeSpace;

  if (!currentSpace) {
    wrapper.appendChild(createCard({
      title: 'Space Not Found',
      subtitle: 'Specified Space ID does not exist',
      content: `<p class="text-body-md text-muted">Silakan kembali ke daftar Spaces.</p>`,
      footer: createButton({
        label: '← Back to Spaces',
        variant: 'primary',
        onClick: () => { window.location.hash = '#/spaces'; }
      })
    }));
    container.appendChild(wrapper);
    return;
  }

  // --- HEADER HERO CARD ---
  const isActive = spaceContextManager.activeSpace && spaceContextManager.activeSpace.id === currentSpace.id;

  const heroCard = createCard({
    isBento: true,
    title: `${currentSpace.icon} ${currentSpace.name}`,
    subtitle: `Category: ${currentSpace.category.toUpperCase()}`,
    content: (() => {
      const box = document.createElement('div');
      box.style.display = 'flex';
      box.style.flexDirection = 'column';
      box.style.gap = '12px';
      box.style.marginTop = '8px';

      const desc = document.createElement('p');
      desc.className = 'text-body-md';
      desc.textContent = currentSpace.description || 'Ruang kerja ini belum memiliki deskripsi.';
      box.appendChild(desc);

      const badgeRow = document.createElement('div');
      badgeRow.style.display = 'flex';
      badgeRow.style.gap = '8px';

      if (isActive) {
        badgeRow.appendChild(createBadge({ label: 'ACTIVE CONTEXT', variant: 'primary' }));
      }
      badgeRow.appendChild(createBadge({ label: currentSpace.category, variant: 'teal' }));
      box.appendChild(badgeRow);

      return box;
    })(),
    footer: (() => {
      const footerBox = document.createElement('div');
      footerBox.style.display = 'flex';
      footerBox.style.justifyContent = 'space-between';
      footerBox.style.alignItems = 'center';
      footerBox.style.width = '100%';

      const leftGroup = document.createElement('div');
      leftGroup.style.display = 'flex';
      leftGroup.style.gap = '8px';

      leftGroup.appendChild(createButton({
        label: '← Back to Spaces',
        variant: 'outline',
        size: 'sm',
        onClick: () => { window.location.hash = '#/spaces'; }
      }));

      if (!isActive) {
        leftGroup.appendChild(createButton({
          label: 'Set Active Context',
          variant: 'secondary',
          size: 'sm',
          onClick: () => {
            spaceContextManager.setActiveSpace(currentSpace.id);
            renderSpaceDetailView(container, currentSpace.id);
          }
        }));
      }

      const rightGroup = document.createElement('div');
      rightGroup.style.display = 'flex';
      rightGroup.style.gap = '8px';

      rightGroup.appendChild(createButton({
        label: 'Edit Space',
        variant: 'outline',
        size: 'sm',
        onClick: () => spaceModal.open(currentSpace)
      }));

      rightGroup.appendChild(createButton({
        label: 'Delete Space',
        variant: 'ghost',
        size: 'sm',
        onClick: () => {
          if (confirm(`Hapus Space "${currentSpace.name}"?`)) {
            spaceContextManager.deleteSpace(currentSpace.id);
            window.location.hash = '#/spaces';
          }
        }
      }));

      footerBox.appendChild(leftGroup);
      footerBox.appendChild(rightGroup);
      return footerBox;
    })()
  });

  wrapper.appendChild(heroCard);

  // --- SPACE TABS & SECTIONS ---
  const tabsContainer = document.createElement('div');
  tabsContainer.style.display = 'flex';
  tabsContainer.style.gap = '8px';
  tabsContainer.style.borderBottom = '1px solid var(--color-border)';
  tabsContainer.style.paddingBottom = '8px';

  let activeTab = 'overview';
  const tabs = [
    { id: 'overview', label: '📊 Overview' },
    { id: 'tasks', label: '✅ Tasks in Space' },
    { id: 'notes', label: '📝 Notes in Space' },
    { id: 'activity', label: '⚡ Activity Log' }
  ];

  const tabContentBox = document.createElement('div');

  tabs.forEach((tabObj) => {
    const btn = document.createElement('button');
    btn.className = `vys-type-chip${tabObj.id === activeTab ? ' vys-type-chip--active' : ''}`;
    btn.textContent = tabObj.label;

    btn.addEventListener('click', () => {
      activeTab = tabObj.id;
      tabsContainer.querySelectorAll('.vys-type-chip').forEach((c) => c.classList.remove('vys-type-chip--active'));
      btn.classList.add('vys-type-chip--active');
      renderTabContent();
    });

    tabsContainer.appendChild(btn);
  });

  wrapper.appendChild(tabsContainer);
  wrapper.appendChild(tabContentBox);

  function renderTabContent() {
    tabContentBox.innerHTML = '';

    if (activeTab === 'overview') {
      const bento = document.createElement('div');
      bento.style.display = 'grid';
      bento.style.gridTemplateColumns = 'repeat(auto-fit, minmax(280px, 1fr))';
      bento.style.gap = '16px';

      bento.appendChild(createCard({
        title: 'Tasks Overview',
        subtitle: 'Tasks linked to this Space',
        content: `<p class="text-body-md text-muted">0 Active Tasks • Module M3.1</p>`
      }));

      bento.appendChild(createCard({
        title: 'Notes Overview',
        subtitle: 'Documents & Drafts',
        content: `<p class="text-body-md text-muted">0 Notes • Module M3.2</p>`
      }));

      bento.appendChild(createCard({
        title: 'Space Context Settings',
        subtitle: 'ID & Timestamps',
        content: `
          <div class="text-label-sm">
            <strong>ID:</strong> ${currentSpace.id}<br>
            <strong>Created:</strong> ${new Date(currentSpace.createdAt).toLocaleDateString()}
          </div>
        `
      }));

      tabContentBox.appendChild(bento);
    } else {
      tabContentBox.appendChild(createCard({
        title: `${tabs.find((t) => t.id === activeTab).label}`,
        subtitle: `Sub-tab template for ${currentSpace.name}`,
        content: `<p class="text-body-md text-muted">Konten modul ini akan terhubung penuh saat Milestone terkait diimplementasikan.</p>`
      }));
    }
  }

  renderTabContent();
  container.appendChild(wrapper);
}
