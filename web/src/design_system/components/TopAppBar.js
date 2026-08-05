import { createButton } from './Button.js';
import { themeManager } from '../theme_manager.js';
import { spaceContextManager } from '../../core/index.js';

export function createTopAppBar({ title = 'Today', onOpenCapture = null } = {}) {
  const header = document.createElement('header');
  header.className = 'vys-topbar';

  const leftGroup = document.createElement('div');
  leftGroup.className = 'vys-topbar__left';

  // Title
  const titleEl = document.createElement('h1');
  titleEl.className = 'vys-topbar__title';
  titleEl.textContent = title;
  leftGroup.appendChild(titleEl);

  // Active Space Switcher Badge & Dropdown
  const spaceSwitcher = document.createElement('div');
  spaceSwitcher.className = 'vys-space-switcher';

  const currentIcon = document.createElement('span');
  const currentName = document.createElement('span');
  const arrow = document.createElement('span');
  arrow.textContent = '▾';

  spaceSwitcher.appendChild(currentIcon);
  spaceSwitcher.appendChild(currentName);
  spaceSwitcher.appendChild(arrow);

  // Dropdown Container
  const dropdown = document.createElement('div');
  dropdown.className = 'vys-space-dropdown';
  spaceSwitcher.appendChild(dropdown);

  spaceSwitcher.addEventListener('click', (e) => {
    e.stopPropagation();
    dropdown.classList.toggle('vys-space-dropdown--open');
  });

  window.addEventListener('click', () => {
    dropdown.classList.remove('vys-space-dropdown--open');
  });

  // Subscribe to SpaceContextManager updates
  spaceContextManager.subscribe(({ activeSpace, spaces }) => {
    if (activeSpace) {
      currentIcon.textContent = activeSpace.icon;
      currentName.textContent = activeSpace.name;
      spaceSwitcher.style.display = 'inline-flex';
    } else {
      currentIcon.textContent = '🌌';
      currentName.textContent = 'No Space Active';
    }

    dropdown.innerHTML = '<span class="text-label-sm text-muted" style="padding: 4px 8px;">Switch Active Context</span>';
    spaces.forEach((s) => {
      const item = document.createElement('div');
      item.className = `vys-space-dropdown__item${activeSpace && activeSpace.id === s.id ? ' vys-space-dropdown__item--active' : ''}`;
      item.innerHTML = `
        <span>${s.icon} ${s.name}</span>
        ${activeSpace && activeSpace.id === s.id ? '✓' : ''}
      `;
      item.addEventListener('click', (e) => {
        e.stopPropagation();
        spaceContextManager.setActiveSpace(s.id);
        dropdown.classList.remove('vys-space-dropdown--open');
      });
      dropdown.appendChild(item);
    });
  });

  leftGroup.appendChild(spaceSwitcher);
  header.appendChild(leftGroup);

  // Actions Group
  const actions = document.createElement('div');
  actions.className = 'vys-topbar__actions';

  // Quick Search Trigger
  const searchBtn = document.createElement('button');
  searchBtn.className = 'vys-topbar__search-trigger';
  searchBtn.innerHTML = `
    <span>🔍 Quick Search...</span>
    <span class="vys-topbar__shortcut">Ctrl + K</span>
  `;
  if (onOpenCapture) {
    searchBtn.addEventListener('click', onOpenCapture);
  }
  actions.appendChild(searchBtn);

  // Quick Capture Button
  const captureBtn = createButton({
    label: 'Capture',
    icon: '⚡',
    variant: 'primary',
    size: 'sm',
    onClick: onOpenCapture
  });
  actions.appendChild(captureBtn);

  // Theme Toggle Button
  const themeBtn = createButton({
    icon: themeManager.getTheme() === 'light' ? '🌙' : '☀️',
    iconOnly: true,
    variant: 'ghost',
    size: 'sm',
    onClick: () => {
      const nextTheme = themeManager.toggleTheme();
      themeBtn.querySelector('.vys-btn__icon').textContent = nextTheme === 'light' ? '🌙' : '☀️';
    }
  });
  actions.appendChild(themeBtn);

  header.appendChild(actions);

  return header;
}
