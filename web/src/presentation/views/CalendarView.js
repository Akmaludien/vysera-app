import {
  createCard,
  createButton,
  createBadge,
  createCalendarModal,
  showToast,
  createEmptyState
} from '@/design_system/index.js';
import {
  calendarContextManager,
  spaceContextManager,
  ActivityService
} from '@/core/index.js';

export function renderCalendarView(container) {
  container.innerHTML = '';

  const calendarModal = createCalendarModal();
  document.body.appendChild(calendarModal.element);

  const wrapper = document.createElement('div');
  wrapper.style.display = 'flex';
  wrapper.style.flexDirection = 'column';
  wrapper.style.gap = '20px';

  // --- TOP CONTROL BAR ---
  const controlCard = createCard({
    content: (() => {
      const box = document.createElement('div');
      box.style.display = 'flex';
      box.style.flexDirection = 'column';
      box.style.gap = '16px';

      // Header Row
      const headerRow = document.createElement('div');
      headerRow.style.display = 'flex';
      headerRow.style.justifyContent = 'space-between';
      headerRow.style.alignItems = 'center';
      headerRow.style.flexWrap = 'wrap';

      const activeSpc = spaceContextManager.activeSpace;
      headerRow.innerHTML = `
        <div>
          <span class="text-label-sm text-muted">Active Space Context:</span>
          <h2 class="text-headline-lg">${activeSpc ? activeSpc.icon + ' ' + activeSpc.name : 'All Spaces'}</h2>
        </div>
      `;

      const actionsGroup = document.createElement('div');
      actionsGroup.style.display = 'flex';
      actionsGroup.style.gap = '8px';

      const newBtn = createButton({
        label: 'New Event',
        icon: '📅',
        variant: 'primary',
        size: 'sm',
        onClick: () => calendarModal.open(null)
      });

      actionsGroup.appendChild(newBtn);
      headerRow.appendChild(actionsGroup);
      box.appendChild(headerRow);

      // View Mode Selector Chips Row
      const viewRow = document.createElement('div');
      viewRow.style.display = 'flex';
      viewRow.style.justifyContent = 'space-between';
      viewRow.style.alignItems = 'center';
      viewRow.style.flexWrap = 'wrap';
      viewRow.style.gap = '12px';

      const selectorChips = document.createElement('div');
      selectorChips.className = 'vys-type-selector';

      const modes = [
        { id: 'agenda', label: '📅 Agenda (All Unified)' },
        { id: 'today', label: '⚡ Today' },
        { id: 'day', label: '📆 Day View' },
        { id: 'week', label: '📊 Week View' },
        { id: 'month', label: '🗓️ Month View' }
      ];

      modes.forEach((m) => {
        const btn = document.createElement('button');
        btn.className = `vys-type-chip${m.id === calendarContextManager.viewMode ? ' vys-type-chip--active' : ''}`;
        btn.textContent = m.label;
        btn.addEventListener('click', () => {
          calendarContextManager.setViewMode(m.id);
          selectorChips.querySelectorAll('.vys-type-chip').forEach((c) => c.classList.remove('vys-type-chip--active'));
          btn.classList.add('vys-type-chip--active');
          showToast({ type: 'info', message: `Calendar view switched to ${m.label}` });
        });
        selectorChips.appendChild(btn);
      });

      viewRow.appendChild(selectorChips);
      box.appendChild(viewRow);

      return box;
    })()
  });
  wrapper.appendChild(controlCard);

  // Content Container for Unified Chronological Timeline
  const contentArea = document.createElement('div');
  wrapper.appendChild(contentArea);
  container.appendChild(wrapper);

  // Subscribe to CalendarContextManager
  const unsubscribeCalendar = calendarContextManager.subscribe((state) => {
    renderTimeline(state.timelineItems);
  });

  const unsubscribeSpaces = spaceContextManager.subscribe(() => {
    calendarContextManager.refresh();
  });

  function renderTimeline(items) {
    contentArea.innerHTML = '';

    if (items.length === 0) {
      contentArea.appendChild(
        createEmptyState({
          icon: '📅',
          title: 'No Timeline Events Found',
          description: `No events, task due dates, or activity logs found for view mode "${calendarContextManager.viewMode.toUpperCase()}".`,
          ctaLabel: 'Schedule Event',
          onCta: () => calendarModal.open(null)
        })
      );
      return;
    }

    const list = document.createElement('div');
    list.className = 'vys-timeline-list';

    items.forEach((item) => {
      const el = document.createElement('div');
      el.className = 'vys-timeline-item';
      el.style.borderLeftColor = item.color || 'var(--color-primary)';

      const timeFormatted = item.timestamp
        ? `${item.timestamp.replace('T', ' ').substring(0, 16)} (${ActivityService.formatRelativeTime(item.timestamp)})`
        : 'Scheduled';

      const typeBadgeMap = {
        calendar_event: { label: 'Event', variant: 'primary' },
        task_due: { label: 'Task Due', variant: 'rose' },
        activity: { label: 'Activity', variant: 'emerald' },
        notification: { label: 'Reminder', variant: 'amber' }
      };

      const badgeInfo = typeBadgeMap[item.sourceType] || { label: item.sourceType, variant: 'muted' };

      el.innerHTML = `
        <div class="vys-timeline-item__icon">${item.icon}</div>
        <div class="vys-timeline-item__content">
          <div style="display:flex;align-items:center;gap:8px;">
            <span class="vys-timeline-item__title">${item.title}</span>
            <span class="vys-badge vys-badge--${badgeInfo.variant}">${badgeInfo.label}</span>
          </div>
          <span class="vys-timeline-item__time">⏰ ${timeFormatted}</span>
          ${item.subtitle ? `<p class="text-body-md text-muted" style="margin-top:4px;font-size:14px;">${item.subtitle}</p>` : ''}
        </div>
      `;

      if (item.targetRoute) {
        el.style.cursor = 'pointer';
        el.addEventListener('click', () => {
          window.location.hash = item.targetRoute;
        });
      }

      list.appendChild(el);
    });

    contentArea.appendChild(list);
  }

  // Initialize
  calendarContextManager.init();

  return {
    unsubscribe: () => {
      unsubscribeCalendar();
      unsubscribeSpaces();
    }
  };
}
