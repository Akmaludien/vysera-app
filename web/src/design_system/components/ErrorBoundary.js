/**
 * Global Error Boundary & Developer Experience (DX) Utilities
 */

export class GlobalLogger {
  static info(message, ...args) {
    if (typeof console !== 'undefined') {
      console.log(`[VYSERA INFO] ${new Date().toISOString()} - ${message}`, ...args);
    }
  }

  static warn(message, ...args) {
    if (typeof console !== 'undefined') {
      console.warn(`[VYSERA WARN] ${new Date().toISOString()} - ${message}`, ...args);
    }
  }

  static error(message, ...args) {
    if (typeof console !== 'undefined') {
      console.error(`[VYSERA ERROR] ${new Date().toISOString()} - ${message}`, ...args);
    }
  }
}

export class PerformanceTimer {
  static start(label) {
    if (typeof performance !== 'undefined') {
      performance.mark(`${label}-start`);
    }
  }

  static end(label) {
    if (typeof performance !== 'undefined') {
      performance.mark(`${label}-end`);
      try {
        performance.measure(label, `${label}-start`, `${label}-end`);
        const measure = performance.getEntriesByName(label).pop();
        GlobalLogger.info(`PerformanceTimer: "${label}" took ${measure.duration.toFixed(2)}ms`);
      } catch {
        // Fallback ignore if marks missing
      }
    }
  }
}

export function initGlobalErrorBoundary() {
  if (typeof window === 'undefined') return;

  window.addEventListener('error', (event) => {
    GlobalLogger.error('Uncaught Exception Detected:', event.error || event.message);
    showErrorScreen('An unexpected system error occurred.', event.error ? event.error.message : event.message);
  });

  window.addEventListener('unhandledrejection', (event) => {
    GlobalLogger.error('Unhandled Promise Rejection:', event.reason);
  });
}

function showErrorScreen(title, details) {
  const root = document.getElementById('app-root');
  if (!root) return;

  const card = document.createElement('div');
  card.style.padding = '40px';
  card.style.textAlign = 'center';
  card.style.backgroundColor = 'var(--color-surface-elevated)';
  card.style.border = '1px solid var(--color-accent-rose)';
  card.style.borderRadius = '24px';
  card.style.margin = '40px auto';
  card.style.maxWidth = '500px';
  card.style.boxShadow = 'var(--shadow-xl)';

  card.innerHTML = `
    <div style="font-size:48px;margin-bottom:16px;">⚠️</div>
    <h2 class="text-headline-lg" style="color:var(--color-accent-rose);margin-bottom:8px;">${title}</h2>
    <p class="text-body-md text-muted" style="margin-bottom:16px;">${details || 'System has captured an error gracefully.'}</p>
    <button class="vys-btn vys-btn--primary vys-btn--md" onclick="window.location.reload()">Reload Application</button>
  `;

  root.appendChild(card);
}
