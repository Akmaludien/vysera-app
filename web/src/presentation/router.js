/**
 * Client-side Router for Vysera Web App
 * Uses URL Hash navigation (#/today, #/spaces, etc.) for zero-dependency SPA routing.
 */
export class Router {
  constructor({ defaultRoute = 'today', onRouteChanged = null }) {
    this.defaultRoute = defaultRoute;
    this.onRouteChanged = onRouteChanged;
    this.init();
  }

  init() {
    if (typeof window !== 'undefined' && window.addEventListener) {
      window.addEventListener('hashchange', () => this.handleHashChange());
    }
  }

  getCurrentRoute() {
    if (typeof window !== 'undefined' && window.location && window.location.hash) {
      const hash = window.location.hash.replace(/^#\/?/, '');
      return hash || this.defaultRoute;
    }
    return this.defaultRoute;
  }

  navigate(route) {
    if (typeof window !== 'undefined' && window.location) {
      window.location.hash = `#/${route}`;
    } else {
      if (this.onRouteChanged) this.onRouteChanged(route);
    }
  }

  handleHashChange() {
    const route = this.getCurrentRoute();
    if (this.onRouteChanged && typeof this.onRouteChanged === 'function') {
      this.onRouteChanged(route);
    }
  }

  start() {
    this.handleHashChange();
  }
}
