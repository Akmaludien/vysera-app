/**
 * Badge & Pill Chip Component Primitive
 */
export function createBadge({ label = '', variant = 'primary', icon = null } = {}) {
  const badge = document.createElement('span');
  badge.className = `vys-badge vys-badge--${variant}`;

  if (icon) {
    const iconEl = document.createElement('span');
    iconEl.innerHTML = icon;
    badge.appendChild(iconEl);
  }

  const labelEl = document.createElement('span');
  labelEl.textContent = label;
  badge.appendChild(labelEl);

  return badge;
}
