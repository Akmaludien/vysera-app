import {
  createCard,
  createButton,
  createBadge
} from '@/design_system/index.js';
import {
  profileContextManager,
  spaceContextManager,
  PreviewService,
  ActivityService
} from '@/core/index.js';

export function renderProfileView(container) {
  container.innerHTML = '';

  const wrapper = document.createElement('div');
  wrapper.style.display = 'flex';
  wrapper.style.flexDirection = 'column';
  wrapper.style.gap = '20px';

  const gridContainer = document.createElement('div');
  gridContainer.className = 'vys-profile-grid';
  wrapper.appendChild(gridContainer);
  container.appendChild(wrapper);

  // Subscribe to ProfileContextManager & SpaceContextManager
  const unsubscribeProfile = profileContextManager.subscribe((state) => {
    renderProfile(state.profileSummary);
  });

  const unsubscribeSpaces = spaceContextManager.subscribe(() => {
    profileContextManager.refresh();
  });

  function renderProfile(summary) {
    gridContainer.innerHTML = '';

    if (!summary || !summary.profile) {
      gridContainer.innerHTML = `<p class="text-body-md text-muted">Loading profile...</p>`;
      return;
    }

    const p = summary.profile;
    const prod = summary.productivity || {};

    // 1. HERO IDENTITY CARD
    const heroCard = document.createElement('div');
    heroCard.className = 'vys-profile-hero';
    heroCard.innerHTML = `
      <img src="${p.avatarUrl}" alt="${p.name}" class="vys-profile-avatar">
      <div style="flex:1;display:flex;flex-direction:column;gap:4px;">
        <div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap;">
          <h1 class="text-headline-lg" style="font-size:24px;">${p.name}</h1>
          <span class="vys-badge vys-badge--primary">${p.role}</span>
          <span class="vys-badge vys-badge--muted">${p.appVersion}</span>
        </div>
        <span class="text-body-md text-muted">✉️ ${p.email} • Joined ${p.joinedDate}</span>
        <p class="text-body-md" style="margin-top:6px;">${p.bio}</p>
      </div>
    `;

    const editBtn = createButton({
      label: 'Edit Profile',
      variant: 'outline',
      size: 'sm',
      onClick: () => {
        const newName = prompt('Update Name:', p.name);
        const newBio = prompt('Update Bio:', p.bio);
        if (newName) {
          profileContextManager.updateProfile({ name: newName, bio: newBio || p.bio });
        }
      }
    });
    heroCard.appendChild(editBtn);
    gridContainer.appendChild(heroCard);

    // 2. WORKSPACE IDENTITY CARD
    const wsCard = document.createElement('div');
    wsCard.className = 'vys-profile-card vys-profile-card--span-6';
    wsCard.innerHTML = `
      <div class="text-headline-lg">🎯 Active Workspace Identity</div>
      <div style="display:flex;flex-direction:column;gap:10px;">
        <div style="display:flex;justify-content:space-between;">
          <span class="text-body-md text-muted">Active Space</span>
          <strong>${summary.activeSpace ? summary.activeSpace.icon + ' ' + summary.activeSpace.name : 'All Spaces'}</strong>
        </div>
        <div style="display:flex;justify-content:space-between;">
          <span class="text-body-md text-muted">Total Spaces Count</span>
          <strong>${summary.totalSpacesCount || 0} Spaces</strong>
        </div>
        <div style="display:flex;justify-content:space-between;">
          <span class="text-body-md text-muted">Active Tasks</span>
          <strong>${prod.activeTasks || 0} Tasks</strong>
        </div>
        <div style="display:flex;justify-content:space-between;">
          <span class="text-body-md text-muted">Completion Rate</span>
          <strong>${prod.completionRate || 0}%</strong>
        </div>
      </div>
    `;
    gridContainer.appendChild(wsCard);

    // 3. STORAGE & RESOURCE USAGE CARD
    const storageCard = document.createElement('div');
    storageCard.className = 'vys-profile-card vys-profile-card--span-6';
    storageCard.innerHTML = `
      <div class="text-headline-lg">💾 Storage & Resources</div>
      <div style="display:flex;flex-direction:column;gap:10px;">
        <div style="display:flex;justify-content:space-between;">
          <span class="text-body-md text-muted">Total Workspace Files</span>
          <strong>${prod.totalFiles || 0} Files</strong>
        </div>
        <div style="display:flex;justify-content:space-between;">
          <span class="text-body-md text-muted">Storage Footprint</span>
          <strong>${PreviewService.formatBytes(prod.totalSizeBytes || 0)}</strong>
        </div>
        <div style="display:flex;justify-content:space-between;">
          <span class="text-body-md text-muted">Total Notes</span>
          <strong>${prod.totalNotes || 0} Notes</strong>
        </div>
        <div style="display:flex;justify-content:space-between;">
          <span class="text-body-md text-muted">Storage Provider</span>
          <span class="vys-badge vys-badge--emerald">Local IndexedDB / Storage</span>
        </div>
      </div>
    `;
    gridContainer.appendChild(storageCard);

    // 4. AI ASSISTANT USAGE CARD (PLACEHOLDER)
    const aiCard = document.createElement('div');
    aiCard.className = 'vys-profile-card vys-profile-card--span-6';
    aiCard.innerHTML = `
      <div class="text-headline-lg">🤖 AI Workspace Intelligence Stats</div>
      <div style="display:flex;flex-direction:column;gap:10px;">
        <div style="display:flex;justify-content:space-between;">
          <span class="text-body-md text-muted">Active AI Model</span>
          <span class="vys-badge vys-badge--primary">${summary.aiUsage.activeModel}</span>
        </div>
        <div style="display:flex;justify-content:space-between;">
          <span class="text-body-md text-muted">Prompts Executed</span>
          <strong>${summary.aiUsage.promptsCount} Prompts</strong>
        </div>
        <div style="display:flex;justify-content:space-between;">
          <span class="text-body-md text-muted">AI Tools Executed</span>
          <strong>${summary.aiUsage.toolsExecutedCount} Tools</strong>
        </div>
      </div>
    `;
    gridContainer.appendChild(aiCard);

    // 5. RECENT ACTIVITY LOG CARD
    const actCard = document.createElement('div');
    actCard.className = 'vys-profile-card vys-profile-card--span-6';
    actCard.innerHTML = `<div class="text-headline-lg">⚡ Recent Workspace Activity</div>`;

    const actList = document.createElement('div');
    actList.style.display = 'flex';
    actList.style.flexDirection = 'column';
    actList.style.gap = '8px';

    if (summary.recentActivities && summary.recentActivities.length > 0) {
      summary.recentActivities.forEach((act) => {
        const item = document.createElement('div');
        item.style.padding = '6px 0';
        item.style.borderBottom = '1px solid var(--color-border)';
        item.innerHTML = `
          <strong style="font-size:13px;">${act.title}</strong>
          <span class="text-label-sm text-muted" style="display:block;">${ActivityService.formatRelativeTime(act.timestamp)}</span>
        `;
        actList.appendChild(item);
      });
    } else {
      actList.innerHTML = `<p class="text-body-md text-muted">No recent activity.</p>`;
    }

    actCard.appendChild(actList);
    gridContainer.appendChild(actCard);
  }

  // Initialize Data
  profileContextManager.init();

  return {
    unsubscribe: () => {
      unsubscribeProfile();
      unsubscribeSpaces();
    }
  };
}
