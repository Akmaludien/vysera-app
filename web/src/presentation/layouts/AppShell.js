import { createSidebar, createTopAppBar, createQuickCaptureModal } from '@/design_system/index.js';
import { Router } from '@/presentation/router.js';

/**
 * Master App Shell Layout with Integrated Client-side Routing
 */
export function renderAppShell({ container, renderContent = null }) {
  container.innerHTML = '';

  const layout = document.createElement('div');
  layout.className = 'vys-app-layout';

  // Quick Capture Modal System
  const captureModal = createQuickCaptureModal();
  document.body.appendChild(captureModal.element);

  // Initialize Router instance
  const router = new Router({
    defaultRoute: 'today',
    onRouteChanged: (route) => handleRouteUpdate(route)
  });

  const currentRoute = router.getCurrentRoute();

  // Sidebar Component
  const sidebar = createSidebar({
    activeId: currentRoute,
    onNavigate: (tabId) => {
      router.navigate(tabId);
    }
  });

  // Main Right Wrapper
  const mainWrapper = document.createElement('div');
  mainWrapper.className = 'vys-app-main';

  // Top AppBar Component
  const topBar = createTopAppBar({
    title: formatTitle(currentRoute),
    onOpenCapture: () => captureModal.open()
  });

  // Main Content Container
  const contentArea = document.createElement('main');
  contentArea.className = 'vys-app-content';

  mainWrapper.appendChild(topBar);
  mainWrapper.appendChild(contentArea);

  layout.appendChild(sidebar);
  layout.appendChild(mainWrapper);

  container.appendChild(layout);

  function formatTitle(route) {
    return route.charAt(0).toUpperCase() + route.slice(1);
  }

  function handleRouteUpdate(route) {
    // 1. Update Sidebar Active State
    sidebar.querySelectorAll('.vys-sidebar__item').forEach((el) => {
      el.classList.toggle('vys-sidebar__item--active', el.dataset.id === route);
    });

    // 2. Update TopAppBar Title
    const titleEl = topBar.querySelector('.vys-topbar__title');
    if (titleEl) {
      titleEl.textContent = formatTitle(route);
    }

    // 3. Render View Content
    if (renderContent && typeof renderContent === 'function') {
      renderContent(contentArea, route);
    }
  }

  // Start Router
  router.start();

  return {
    router,
    openCaptureModal: captureModal.open
  };
}
