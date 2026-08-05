import { renderAppShell } from '@/presentation/layouts/AppShell.js';
import { renderDesignSystemCatalog } from '@/presentation/views/DesignSystemCatalogView.js';
import { renderSpacesListView } from '@/presentation/views/SpacesListView.js';
import { renderSpaceDetailView } from '@/presentation/views/SpaceDetailView.js';
import { renderFilesView } from '@/presentation/views/FilesView.js';
import { renderNotesView } from '@/presentation/views/NotesView.js';
import { renderTasksView } from '@/presentation/views/TasksView.js';
import { renderCalendarView } from '@/presentation/views/CalendarView.js';
import { renderTodayDashboardView } from '@/presentation/views/TodayDashboardView.js';
import { renderAiAssistantHubView } from '@/presentation/views/AiAssistantHubView.js';
import { renderSettingsView } from '@/presentation/views/SettingsView.js';
import { renderProfileView } from '@/presentation/views/ProfileView.js';
import { renderPlaceholderView } from '@/presentation/views/PlaceholderView.js';
import { themeManager } from '@/design_system/theme_manager.js';
import { initGlobalErrorBoundary } from '@/design_system/index.js';
import { spaceContextManager, initGlobalSearchProviders, settingsContextManager } from '@/core/index.js';

document.addEventListener('DOMContentLoaded', async () => {
  const root = document.getElementById('app-root');
  if (!root) return;

  // Initialize Global Error Boundary for Uncaught Exceptions & DX Logging
  initGlobalErrorBoundary();

  // Initialize Global Space Context Manager, Settings Manager & Search Providers
  await spaceContextManager.init();
  await settingsContextManager.init();
  initGlobalSearchProviders();

  // Subscribe Theme Manager to SettingsContextManager
  settingsContextManager.subscribe((state) => {
    if (state.settings) {
      const theme = state.settings.theme;
      if (theme === 'system') {
        const prefersDark = window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches;
        themeManager.setTheme(prefersDark ? 'dark' : 'light');
      } else {
        themeManager.setTheme(theme);
      }
    }
  });

  renderAppShell({
    container: root,
    renderContent: (contentArea, activeRoute) => {
      // Parse query params if route is space-detail
      if (activeRoute.startsWith('space-detail')) {
        const urlParams = new URLSearchParams(window.location.hash.split('?')[1] || '');
        const spaceId = urlParams.get('id');
        renderSpaceDetailView(contentArea, spaceId);
        return;
      }

      switch (activeRoute) {
        case 'spaces':
          renderSpacesListView(contentArea, (id) => {
            window.location.hash = `#/space-detail?id=${id}`;
          });
          break;

        case 'calendar':
          renderCalendarView(contentArea);
          break;

        case 'tasks':
          renderTasksView(contentArea);
          break;

        case 'notes':
          renderNotesView(contentArea);
          break;

        case 'files':
          renderFilesView(contentArea);
          break;

        case 'ai-assistant':
        case 'ai':
          renderAiAssistantHubView(contentArea);
          break;

        case 'settings':
          renderSettingsView(contentArea);
          break;

        case 'profile':
          renderProfileView(contentArea);
          break;

        case 'today':
          renderTodayDashboardView(contentArea);
          break;

        case 'design-system':
          renderDesignSystemCatalog(contentArea);
          break;

        default:
          renderTodayDashboardView(contentArea);
          break;
      }
    }
  });
});
