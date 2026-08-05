import { createButton } from './Button.js';

/**
 * Creates a reusable Empty State UI component with icon, title, description, and optional CTA button.
 */
export function createEmptyState({
  icon = '📦',
  title = 'No Data Found',
  description = 'There are no items in this view yet.',
  ctaLabel = null,
  onCta = null
}) {
  const container = document.createElement('div');
  container.className = 'vys-empty-state';

  container.innerHTML = `
    <div class="vys-empty-state__icon">${icon}</div>
    <h3 class="vys-empty-state__title">${title}</h3>
    <p class="vys-empty-state__desc">${description}</p>
    <div class="vys-empty-state__cta"></div>
  `;

  if (ctaLabel && onCta) {
    const ctaWrapper = container.querySelector('.vys-empty-state__cta');
    const ctaBtn = createButton({
      label: ctaLabel,
      variant: 'primary',
      size: 'md',
      onClick: onCta
    });
    ctaWrapper.appendChild(ctaBtn);
  }

  return container;
}
