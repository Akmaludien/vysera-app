import {
  createCard,
  createButton,
  createBadge
} from '@/design_system/index.js';
import {
  spaceContextManager,
  GetProductivitySummaryUseCase,
  GetCalendarTimelineUseCase,
  GetTimelineUseCase,
  GetPendingNotificationsUseCase,
  GetTasksUseCase,
  GetNotesUseCase,
  GetFilesUseCase,
  localStorageProductivityRepository,
  localStorageActivityRepository,
  localStorageNotificationRepository,
  localStorageTaskRepository,
  localStorageNoteRepository,
  localStorageFileRepository,
  ActivityService,
  PreviewService,
  taskContextManager,
  dismissNotificationUseCase
} from '@/core/index.js';

export function renderTodayDashboardView(container) {
  container.innerHTML = '';

  const wrapper = document.createElement('div');
  wrapper.style.display = 'flex';
  wrapper.style.flexDirection = 'column';
  wrapper.style.gap = '20px';

  // Instantiate UseCases
  const getProductivityUseCase = new GetProductivitySummaryUseCase(localStorageProductivityRepository);
  const getCalendarTimelineUseCase = new GetCalendarTimelineUseCase();
  const getTimelineUseCase = new GetTimelineUseCase(localStorageActivityRepository);
  const getPendingNotifsUseCase = new GetPendingNotificationsUseCase(localStorageNotificationRepository);
  const getTasksUseCase = new GetTasksUseCase(localStorageTaskRepository);
  const getNotesUseCase = new GetNotesUseCase(localStorageNoteRepository);
  const getFilesUseCase = new GetFilesUseCase(localStorageFileRepository);

  // Content Container
  const gridContainer = document.createElement('div');
  gridContainer.className = 'vys-bento-grid';
  wrapper.appendChild(gridContainer);
  container.appendChild(wrapper);

  // Subscribe to Active Space Context changes
  const unsubscribeSpaces = spaceContextManager.subscribe(() => {
    loadAndRenderDashboard();
  });

  async function loadAndRenderDashboard() {
    gridContainer.innerHTML = '';

    const activeSpc = spaceContextManager.activeSpace;
    const spaceId = activeSpc ? activeSpc.id : null;

    // Fetch data concurrently from UseCases
    const [prodRes, calRes, actRes, notifRes, tasksRes, notesRes, filesRes] = await Promise.all([
      getProductivityUseCase.execute(spaceId),
      getCalendarTimelineUseCase.execute({ spaceId, viewMode: 'today' }),
      getTimelineUseCase.execute({ spaceId, limit: 5 }),
      getPendingNotifsUseCase.execute(spaceId),
      getTasksUseCase.execute(spaceId),
      getNotesUseCase.execute(spaceId),
      getFilesUseCase.execute(spaceId)
    ]);

    const prod = prodRes.isSuccess ? prodRes.value : {};
    const calItems = calRes.isSuccess ? calRes.value : [];
    const activities = actRes.isSuccess ? actRes.value : [];
    const notifs = notifRes.isSuccess ? notifRes.value : [];
    const tasks = tasksRes.isSuccess ? tasksRes.value : [];
    const notes = notesRes.isSuccess ? notesRes.value : [];
    const files = filesRes.isSuccess ? filesRes.value : [];

    // 1. CARD: AI ASSISTANT DAILY BRIEFING (PLACEHOLDER)
    gridContainer.appendChild(renderAiBriefingCard(activeSpc, prod));

    // 2. CARD: PRODUCTIVITY METRICS SUMMARY
    gridContainer.appendChild(renderProductivityCard(prod));

    // 3. CARD: FOCUS & DUE TODAY TASKS
    gridContainer.appendChild(renderFocusTasksCard(tasks));

    // 4. CARD: UPCOMING CALENDAR EVENTS
    gridContainer.appendChild(renderUpcomingEventsCard(calItems));

    // 5. CARD: PENDING NOTIFICATIONS & REMINDERS
    gridContainer.appendChild(renderNotificationsCard(notifs));

    // 6. CARD: RECENT NOTES
    gridContainer.appendChild(renderRecentNotesCard(notes));

    // 7. CARD: RECENT FILES
    gridContainer.appendChild(renderRecentFilesCard(files));

    // 8. CARD: RECENT ACTIVITY FEED
    gridContainer.appendChild(renderActivityFeedCard(activities));
  }

  // --- CARD BUILDERS ---

  function renderAiBriefingCard(space, prod) {
    const card = document.createElement('div');
    card.className = 'vys-bento-card vys-bento-card--hero';

    const greetingHour = new Date().getHours();
    const timeGreeting = greetingHour < 12 ? 'Selamat Pagi' : greetingHour < 18 ? 'Selamat Siang' : 'Selamat Malam';

    card.innerHTML = `
      <div style="display:flex;justify-content:space-between;align-items:flex-start;flex-wrap:wrap;gap:12px;">
        <div>
          <span class="vys-badge vys-badge--primary">🤖 AI Assistant Hub (Preview Placeholder)</span>
          <h2 class="text-headline-lg" style="margin-top:8px;">${timeGreeting}, Akmal 👋</h2>
          <p class="text-body-md text-muted" style="margin-top:4px;">
            Hari ini di Space <strong>"${space ? space.name : 'All Spaces'}"</strong>, Anda memiliki 
            <strong>${prod.activeTasks || 0} task aktif</strong> (${prod.overdueTasks || 0} overdue) dan 
            <strong>${prod.totalNotes || 0} catatan</strong>.
          </p>
        </div>
      </div>
    `;

    const btnRow = document.createElement('div');
    btnRow.style.marginTop = '8px';

    btnRow.appendChild(
      createButton({
        label: 'Ask AI Assistant',
        icon: '✨',
        variant: 'secondary',
        size: 'sm',
        onClick: () => alert('AI Assistant Hub akan tersedia pada Milestone 7!')
      })
    );

    card.appendChild(btnRow);
    return card;
  }

  function renderProductivityCard(prod) {
    const card = document.createElement('div');
    card.className = 'vys-bento-card vys-bento-card--span-4';

    card.innerHTML = `
      <div class="vys-bento-card__title">📊 Productivity Summary</div>
      <div style="display:flex;flex-direction:column;gap:12px;">
        <div style="display:flex;justify-content:space-between;align-items:center;">
          <span class="text-body-md text-muted">Completion Rate</span>
          <span class="text-headline-sm">${prod.completionRate || 0}%</span>
        </div>
        <div class="vys-progress-bar">
          <div class="vys-progress-bar__fill" style="width: ${prod.completionRate || 0}%;"></div>
        </div>

        <div style="display:grid;grid-template-columns:1fr 1fr;gap:8px;margin-top:8px;">
          <div style="background:var(--color-bg);padding:10px;border-radius:var(--radius-md);text-align:center;">
            <div class="text-headline-sm" style="color:var(--color-primary);">${prod.activeTasks || 0}</div>
            <div class="text-label-sm text-muted">Active Tasks</div>
          </div>
          <div style="background:var(--color-bg);padding:10px;border-radius:var(--radius-md);text-align:center;">
            <div class="text-headline-sm" style="color:var(--color-accent-rose);">${prod.overdueTasks || 0}</div>
            <div class="text-label-sm text-muted">Overdue</div>
          </div>
        </div>
      </div>
    `;

    return card;
  }

  function renderFocusTasksCard(tasks) {
    const card = document.createElement('div');
    card.className = 'vys-bento-card vys-bento-card--span-4';

    const focusTasks = tasks.filter((t) => t.status !== 'completed').slice(0, 3);

    card.innerHTML = `<div class="vys-bento-card__title">🎯 Focus & Due Today</div>`;

    const list = document.createElement('div');
    list.style.display = 'flex';
    list.style.flexDirection = 'column';
    list.style.gap = '8px';

    if (focusTasks.length === 0) {
      list.innerHTML = `<p class="text-body-md text-muted">Semua task selesai! 🎉</p>`;
    } else {
      focusTasks.forEach((task) => {
        const item = document.createElement('div');
        item.style.display = 'flex';
        item.style.alignItems = 'center';
        item.style.gap = '8px';
        item.style.padding = '6px 0';
        item.style.borderBottom = '1px solid var(--color-border)';

        const cb = document.createElement('input');
        cb.type = 'checkbox';
        cb.style.cursor = 'pointer';
        cb.addEventListener('change', async () => {
          await taskContextManager.toggleTaskStatus(task.id);
          loadAndRenderDashboard();
        });

        const label = document.createElement('span');
        label.className = 'text-body-md';
        label.style.flex = '1';
        label.textContent = task.title;

        item.appendChild(cb);
        item.appendChild(label);
        if (task.priority === 'urgent') {
          item.appendChild(createBadge({ label: 'URGENT', variant: 'rose' }));
        }

        list.appendChild(item);
      });
    }

    card.appendChild(list);
    return card;
  }

  function renderUpcomingEventsCard(calItems) {
    const card = document.createElement('div');
    card.className = 'vys-bento-card vys-bento-card--span-4';

    card.innerHTML = `<div class="vys-bento-card__title">📅 Upcoming Events</div>`;

    const list = document.createElement('div');
    list.style.display = 'flex';
    list.style.flexDirection = 'column';
    list.style.gap = '8px';

    const events = calItems.filter((i) => i.sourceType === 'calendar_event').slice(0, 3);

    if (events.length === 0) {
      list.innerHTML = `<p class="text-body-md text-muted">Tidak ada event terdekat hari ini.</p>`;
    } else {
      events.forEach((ev) => {
        const item = document.createElement('div');
        item.style.display = 'flex';
        item.style.flexDirection = 'column';
        item.style.gap = '2px';
        item.style.padding = '6px 0';
        item.style.borderBottom = '1px solid var(--color-border)';

        item.innerHTML = `
          <div style="display:flex;justify-content:space-between;align-items:center;">
            <strong style="font-size:14px;">${ev.title}</strong>
            <span class="vys-badge vys-badge--primary">${ev.timestamp.substring(11, 16)}</span>
          </div>
          <span class="text-label-sm text-muted">${ev.subtitle || 'Calendar Event'}</span>
        `;

        list.appendChild(item);
      });
    }

    card.appendChild(list);
    return card;
  }

  function renderNotificationsCard(notifs) {
    const card = document.createElement('div');
    card.className = 'vys-bento-card vys-bento-card--span-6';

    card.innerHTML = `<div class="vys-bento-card__title">🔔 Pending Notifications & Alerts</div>`;

    const list = document.createElement('div');
    list.style.display = 'flex';
    list.style.flexDirection = 'column';
    list.style.gap = '8px';

    if (notifs.length === 0) {
      list.innerHTML = `<p class="text-body-md text-muted">Tidak ada notifikasi atau pengingat baru.</p>`;
    } else {
      notifs.slice(0, 3).forEach((notif) => {
        const item = document.createElement('div');
        item.style.display = 'flex';
        item.style.alignItems = 'center';
        item.style.justifyContent = 'space-between';
        item.style.padding = '8px 12px';
        item.style.background = 'var(--color-bg)';
        item.style.borderRadius = 'var(--radius-md)';

        item.innerHTML = `
          <div>
            <strong style="font-size:14px;">${notif.title}</strong>
            <p class="text-label-sm text-muted" style="margin-top:2px;">${notif.message}</p>
          </div>
        `;

        const dismissBtn = createButton({
          label: 'Dismiss',
          variant: 'ghost',
          size: 'sm',
          onClick: async () => {
            await dismissNotificationUseCase.execute(notif.id);
            loadAndRenderDashboard();
          }
        });

        item.appendChild(dismissBtn);
        list.appendChild(item);
      });
    }

    card.appendChild(list);
    return card;
  }

  function renderRecentNotesCard(notes) {
    const card = document.createElement('div');
    card.className = 'vys-bento-card vys-bento-card--span-6';

    card.innerHTML = `<div class="vys-bento-card__title">📝 Recent Notes</div>`;

    const list = document.createElement('div');
    list.style.display = 'flex';
    list.style.flexDirection = 'column';
    list.style.gap = '8px';

    if (notes.length === 0) {
      list.innerHTML = `<p class="text-body-md text-muted">Belum ada catatan di Space ini.</p>`;
    } else {
      notes.slice(0, 3).forEach((n) => {
        const item = document.createElement('div');
        item.style.display = 'flex';
        item.style.justifyContent = 'space-between';
        item.style.alignItems = 'center';
        item.style.padding = '8px 12px';
        item.style.background = 'var(--color-bg)';
        item.style.borderRadius = 'var(--radius-md)';
        item.style.cursor = 'pointer';

        item.innerHTML = `
          <div>
            <strong style="font-size:14px;">📝 ${n.title}</strong>
            <span class="text-label-sm text-muted" style="display:block;">${n.content.substring(0, 45)}...</span>
          </div>
        `;

        item.addEventListener('click', () => {
          window.location.hash = '#/notes';
        });

        list.appendChild(item);
      });
    }

    card.appendChild(list);
    return card;
  }

  function renderRecentFilesCard(files) {
    const card = document.createElement('div');
    card.className = 'vys-bento-card vys-bento-card--span-6';

    card.innerHTML = `<div class="vys-bento-card__title">📂 Recent Files</div>`;

    const list = document.createElement('div');
    list.style.display = 'flex';
    list.style.flexDirection = 'column';
    list.style.gap = '8px';

    if (files.length === 0) {
      list.innerHTML = `<p class="text-body-md text-muted">Belum ada berkas di Space ini.</p>`;
    } else {
      files.slice(0, 3).forEach((f) => {
        const meta = PreviewService.getPreviewMeta(f);
        const item = document.createElement('div');
        item.style.display = 'flex';
        item.style.justifyContent = 'space-between';
        item.style.alignItems = 'center';
        item.style.padding = '8px 12px';
        item.style.background = 'var(--color-bg)';
        item.style.borderRadius = 'var(--radius-md)';
        item.style.cursor = 'pointer';

        item.innerHTML = `
          <div>
            <strong style="font-size:14px;">${meta.icon} ${f.name}</strong>
            <span class="text-label-sm text-muted" style="display:block;">${PreviewService.formatBytes(f.sizeBytes)}</span>
          </div>
        `;

        item.addEventListener('click', () => {
          window.location.hash = '#/files';
        });

        list.appendChild(item);
      });
    }

    card.appendChild(list);
    return card;
  }

  function renderActivityFeedCard(activities) {
    const card = document.createElement('div');
    card.className = 'vys-bento-card vys-bento-card--span-6';

    card.innerHTML = `<div class="vys-bento-card__title">⚡ Recent Activity Feed</div>`;

    const list = document.createElement('div');
    list.style.display = 'flex';
    list.style.flexDirection = 'column';
    list.style.gap = '8px';

    if (activities.length === 0) {
      list.innerHTML = `<p class="text-body-md text-muted">Belum ada jejak aktivitas.</p>`;
    } else {
      activities.forEach((act) => {
        const item = document.createElement('div');
        item.style.display = 'flex';
        item.style.justifyContent = 'space-between';
        item.style.alignItems = 'center';
        item.style.padding = '6px 0';
        item.style.borderBottom = '1px solid var(--color-border)';

        item.innerHTML = `
          <div>
            <span style="font-size:13px;font-weight:600;">${act.title}</span>
            <span class="text-label-sm text-muted" style="display:block;">${ActivityService.formatRelativeTime(act.timestamp)}</span>
          </div>
        `;

        list.appendChild(item);
      });
    }

    card.appendChild(list);
    return card;
  }

  // Load initial data
  loadAndRenderDashboard();

  return {
    unsubscribe: () => {
      unsubscribeSpaces();
    }
  };
}
