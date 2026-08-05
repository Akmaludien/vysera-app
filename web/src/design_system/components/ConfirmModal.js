import { createButton } from './Button.js';

/**
 * Global Confirmation Dialog Manager
 */
export function showConfirmModal({
  title = 'Confirm Action',
  message = 'Are you sure you want to proceed?',
  confirmLabel = 'Delete',
  confirmVariant = 'rose',
  icon = '⚠️',
  onConfirm
}) {
  if (typeof document === 'undefined') return;

  const overlay = document.createElement('div');
  overlay.className = 'vys-confirm-overlay';
  overlay.setAttribute('role', 'dialog');
  overlay.setAttribute('aria-modal', 'true');

  const card = document.createElement('div');
  card.className = 'vys-confirm-card';
  card.innerHTML = `
    <div class="vys-confirm-header">
      <span class="vys-confirm-icon">${icon}</span>
      <h2 class="vys-confirm-title">${title}</h2>
    </div>
    <p class="vys-confirm-message">${message}</p>
    <div class="vys-confirm-actions"></div>
  `;

  const actions = card.querySelector('.vys-confirm-actions');

  const cancelBtn = createButton({
    label: 'Cancel',
    variant: 'ghost',
    size: 'sm',
    onClick: () => closeModal()
  });

  const confirmBtn = createButton({
    label: confirmLabel,
    variant: confirmVariant,
    size: 'sm',
    onClick: async () => {
      closeModal();
      if (onConfirm) {
        await onConfirm();
      }
    }
  });

  actions.appendChild(cancelBtn);
  actions.appendChild(confirmBtn);
  overlay.appendChild(card);
  document.body.appendChild(overlay);

  // Focus confirm button & listen for Escape
  confirmBtn.focus();

  function onKeyDown(e) {
    if (e.key === 'Escape') {
      closeModal();
    }
  }

  window.addEventListener('keydown', onKeyDown);

  function closeModal() {
    window.removeEventListener('keydown', onKeyDown);
    if (overlay.parentNode) {
      overlay.parentNode.removeChild(overlay);
    }
  }
}
