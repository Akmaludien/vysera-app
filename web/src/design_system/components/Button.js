/**
 * Button Component Primitive
 * Generates an HTMLButtonElement styled according to DS v1.0.
 */
export function createButton({
  label = '',
  icon = '',
  variant = 'primary', // 'primary' | 'secondary' | 'outline' | 'ghost'
  size = 'md',        // 'sm' | 'md' | 'lg'
  iconOnly = false,
  onClick = null,
  attributes = {}
} = {}) {
  const btn = document.createElement('button');
  btn.className = `vys-btn vys-btn--${variant} vys-btn--${size}${iconOnly ? ' vys-btn--icon-only' : ''}`;

  if (icon) {
    const iconSpan = document.createElement('span');
    iconSpan.className = 'vys-btn__icon';
    iconSpan.innerHTML = icon;
    btn.appendChild(iconSpan);
  }

  if (label && !iconOnly) {
    const labelSpan = document.createElement('span');
    labelSpan.className = 'vys-btn__label';
    labelSpan.textContent = label;
    btn.appendChild(labelSpan);
  }

  if (onClick && typeof onClick === 'function') {
    btn.addEventListener('click', onClick);
  }

  Object.entries(attributes).forEach(([key, val]) => {
    btn.setAttribute(key, val);
  });

  return btn;
}
