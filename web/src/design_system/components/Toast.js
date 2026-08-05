/**
 * Vysera Toast Notification Singleton System
 */
class ToastManager {
  constructor() {
    this.container = null;
  }

  _ensureContainer() {
    if (!this.container) {
      this.container = document.createElement('div');
      this.container.className = 'vys-toast-container';
      this.container.setAttribute('aria-live', 'polite');
      document.body.appendChild(this.container);
    }
  }

  show({ type = 'info', message = '', duration = 3000 }) {
    if (typeof document === 'undefined') return;
    this._ensureContainer();

    const toast = document.createElement('div');
    toast.className = `vys-toast vys-toast--${type}`;

    const iconMap = {
      success: '✅',
      info: 'ℹ️',
      warning: '⚠️',
      error: '❌'
    };

    toast.innerHTML = `
      <span class="vys-toast__icon">${iconMap[type] || 'ℹ️'}</span>
      <span class="vys-toast__message">${message}</span>
      <button class="vys-toast__close" aria-label="Close Toast">✕</button>
    `;

    const closeBtn = toast.querySelector('.vys-toast__close');
    closeBtn.addEventListener('click', () => {
      this._removeToast(toast);
    });

    this.container.appendChild(toast);

    if (duration > 0) {
      setTimeout(() => {
        this._removeToast(toast);
      }, duration);
    }
  }

  _removeToast(toast) {
    if (!toast || !toast.parentNode) return;
    toast.style.opacity = '0';
    toast.style.transform = 'translateY(10px)';
    setTimeout(() => {
      if (toast.parentNode) {
        toast.parentNode.removeChild(toast);
      }
    }, 200);
  }
}

export const toast = new ToastManager();
export const showToast = (opts) => toast.show(opts);
