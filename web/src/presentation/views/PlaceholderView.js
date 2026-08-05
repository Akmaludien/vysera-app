import { createCard, createButton, createBadge } from '@/design_system/index.js';

const ROUTE_METADATA = {
  spaces: {
    title: 'Spaces Hub',
    icon: '🌌',
    description: 'Kelola ruang kerja berdasarkan konteks (Work, Personal, Study).',
    milestone: 'Milestone 2',
    actions: ['+ New Space', 'Filter Contexts']
  },
  notes: {
    title: 'Notes & Ideas',
    icon: '📝',
    description: 'Catatan terstruktur dan ide cerdas terhubung ke Space.',
    milestone: 'Milestone 3',
    actions: ['+ New Note', 'Search Notes']
  },
  tasks: {
    title: 'Tasks & Action Items',
    icon: '✅',
    description: 'Manajemen tugas dengan status, prioritas, dan tanggal jatuh tempo.',
    milestone: 'Milestone 3',
    actions: ['+ Add Task', 'Kanban View', 'List View']
  },
  calendar: {
    title: 'Calendar & Timeline',
    icon: '📅',
    description: 'Jadwal harian dan pengintegrasian otomatis tugas berbasis waktu.',
    milestone: 'Milestone 4',
    actions: ['Today Agenda', 'Month View']
  },
  ai: {
    title: 'AI Assistant Hub',
    icon: '✨',
    description: 'Daily briefing, pemecahan tugas otomatis, dan pemahaman konteks.',
    milestone: 'Milestone 5',
    actions: ['Ask AI', 'Daily Briefing']
  },
  files: {
    title: 'Files & Assets',
    icon: '📁',
    description: 'Sistem penyimpanan lampiran dan dokumen terasosiasi ke Space.',
    milestone: 'Milestone 2',
    actions: ['Upload File', 'Browse Files']
  },
  settings: {
    title: 'System Settings',
    icon: '⚙️',
    description: 'Konfigurasi tema, preferensi notifikasi, dan ekspor/impor data lokal.',
    milestone: 'Milestone 6',
    actions: ['General', 'Appearance', 'Backup Data']
  },
  profile: {
    title: 'User Profile & Productivity Stats',
    icon: '👤',
    description: 'Profil pengguna dan ringkasan pencapaian produktivitas bento grid.',
    milestone: 'Milestone 6',
    actions: ['Edit Profile', 'View Stats']
  }
};

export function renderPlaceholderView(container, routeId) {
  const meta = ROUTE_METADATA[routeId] || {
    title: routeId.toUpperCase(),
    icon: '📌',
    description: 'Modul ini siap dikembangkan pada milestone berikutnya.',
    milestone: 'Upcoming Milestone',
    actions: []
  };

  container.innerHTML = '';

  const wrapper = document.createElement('div');
  wrapper.style.display = 'flex';
  wrapper.style.flexDirection = 'column';
  wrapper.style.gap = '24px';

  // Hero Card
  const heroCard = createCard({
    isBento: true,
    title: `${meta.icon} ${meta.title}`,
    subtitle: `Scheduled for ${meta.milestone}`,
    content: (() => {
      const box = document.createElement('div');
      box.style.display = 'flex';
      box.style.flexDirection = 'column';
      box.style.gap = '16px';
      box.style.marginTop = '12px';

      const desc = document.createElement('p');
      desc.className = 'text-body-md';
      desc.textContent = meta.description;
      box.appendChild(desc);

      const actionRow = document.createElement('div');
      actionRow.style.display = 'flex';
      actionRow.style.gap = '8px';

      meta.actions.forEach((actText, idx) => {
        actionRow.appendChild(createButton({
          label: actText,
          variant: idx === 0 ? 'primary' : 'outline',
          size: 'sm',
          onClick: () => alert(`Modul ${meta.title} akan aktif secara penuh pada ${meta.milestone}.`)
        }));
      });

      box.appendChild(actionRow);
      return box;
    })(),
    footer: (() => {
      const footerBox = document.createElement('div');
      footerBox.style.display = 'flex';
      footerBox.style.justifyContent = 'space-between';
      footerBox.style.alignItems = 'center';
      footerBox.style.width = '100%';

      const statusBadge = createBadge({
        label: `Status: Live Navigation Placeholder`,
        variant: 'teal'
      });

      const noteSpan = document.createElement('span');
      noteSpan.className = 'text-label-sm text-muted';
      noteSpan.textContent = 'Navigasi aktif • URL Hash Terhubung';

      footerBox.appendChild(statusBadge);
      footerBox.appendChild(noteSpan);
      return footerBox;
    })()
  });

  wrapper.appendChild(heroCard);

  // Content Preview Skeleton Grid
  const grid = document.createElement('div');
  grid.style.display = 'grid';
  grid.style.gridTemplateColumns = 'repeat(auto-fit, minmax(280px, 1fr))';
  grid.style.gap = '16px';

  for (let i = 1; i <= 3; i++) {
    grid.appendChild(createCard({
      title: `${meta.title} Item #${i}`,
      subtitle: 'Sample Data Contract Preview',
      content: `<p class="text-body-md text-muted">Kerangka UI telah terintegrasi dengan Router dan AppShell.</p>`
    }));
  }

  wrapper.appendChild(grid);
  container.appendChild(wrapper);
}
