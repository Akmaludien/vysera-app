/**
 * Sidebar Navigation Component
 */
export function createSidebar({ activeId = 'today', onNavigate = null } = {}) {
  const sidebar = document.createElement('aside');
  sidebar.className = 'vys-sidebar';

  // Brand Header
  const brand = document.createElement('div');
  brand.className = 'vys-sidebar__brand';
  brand.innerHTML = `
    <div class="vys-sidebar__logo">V</div>
    <span class="vys-sidebar__title">Vysera</span>
  `;
  sidebar.appendChild(brand);

  // Nav Items
  const nav = document.createElement('nav');
  nav.className = 'vys-sidebar__nav';

  const items = [
    { id: 'today', label: 'Today', icon: '☀️' },
    { id: 'spaces', label: 'Spaces', icon: '🌌' },
    { id: 'notes', label: 'Notes', icon: '📝' },
    { id: 'tasks', label: 'Tasks', icon: '✅' },
    { id: 'calendar', label: 'Calendar', icon: '📅' },
    { id: 'ai', label: 'AI Assistant', icon: '✨' },
    { id: 'files', label: 'Files', icon: '📁' },
    { id: 'settings', label: 'Settings', icon: '⚙️' },
    { id: 'profile', label: 'Profile', icon: '👤' }
  ];

  items.forEach((item) => {
    const link = document.createElement('a');
    link.className = `vys-sidebar__item${item.id === activeId ? ' vys-sidebar__item--active' : ''}`;
    link.dataset.id = item.id;
    link.innerHTML = `
      <span class="vys-sidebar__icon">${item.icon}</span>
      <span>${item.label}</span>
    `;

    link.addEventListener('click', (e) => {
      e.preventDefault();
      sidebar.querySelectorAll('.vys-sidebar__item').forEach((el) => el.classList.remove('vys-sidebar__item--active'));
      link.classList.add('vys-sidebar__item--active');

      if (onNavigate && typeof onNavigate === 'function') {
        onNavigate(item.id);
      }
    });

    nav.appendChild(link);
  });

  sidebar.appendChild(nav);

  return sidebar;
}
