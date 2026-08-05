/**
 * Vysera Theme Manager
 * Manages active theme state (light / dark) with persistence and system preference sync.
 * Target: Zero framework dependencies, pure JS ESM.
 */
export class ThemeManager {
  static THEME_KEY = 'vysera_theme_mode';

  constructor() {
    this.currentTheme = this.getStoredTheme() || this.getSystemPreference();
    this.listeners = new Set();
    this.init();
  }

  init() {
    this.applyTheme(this.currentTheme);

    // Watch for OS preference changes
    if (typeof window !== 'undefined' && window.matchMedia) {
      window.matchMedia('(prefers-color-scheme: dark)').addEventListener('change', (e) => {
        if (!this.getStoredTheme()) {
          this.setTheme(e.matches ? 'dark' : 'light', false);
        }
      });
    }
  }

  getStoredTheme() {
    try {
      if (typeof localStorage !== 'undefined') {
        return localStorage.getItem(ThemeManager.THEME_KEY);
      }
      return null;
    } catch {
      return null;
    }
  }

  getSystemPreference() {
    if (typeof window !== 'undefined' && window.matchMedia) {
      return window.matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light';
    }
    return 'light';
  }

  setTheme(theme, save = true) {
    if (theme !== 'light' && theme !== 'dark') return;
    this.currentTheme = theme;
    this.applyTheme(theme);

    if (save) {
      try {
        if (typeof localStorage !== 'undefined') {
          localStorage.setItem(ThemeManager.THEME_KEY, theme);
        }
      } catch (err) {
        console.warn('Failed to persist theme:', err);
      }
    }

    this.notify();
  }

  applyTheme(theme) {
    if (typeof document !== 'undefined' && document.documentElement) {
      document.documentElement.setAttribute('data-theme', theme);
    }
  }

  toggleTheme() {
    const nextTheme = this.currentTheme === 'light' ? 'dark' : 'light';
    this.setTheme(nextTheme);
    return nextTheme;
  }

  subscribe(listener) {
    this.listeners.add(listener);
    listener(this.currentTheme);
    return () => this.listeners.delete(listener);
  }

  notify() {
    this.listeners.forEach((fn) => fn(this.currentTheme));
  }
}

export const themeManager = new ThemeManager();
