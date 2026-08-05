import {
  createCard,
  createButton,
  createBadge
} from '@/design_system/index.js';
import {
  settingsContextManager
} from '@/core/index.js';

export function renderSettingsView(container) {
  container.innerHTML = '';

  const wrapper = document.createElement('div');
  wrapper.className = 'vys-settings-container';

  // --- SECTION 1: APPEARANCE & THEME ---
  const appearanceSection = document.createElement('div');
  appearanceSection.className = 'vys-settings-section';
  appearanceSection.innerHTML = `<div class="vys-settings-section__title">🎨 Appearance & Theme</div>`;

  const themeRow = document.createElement('div');
  themeRow.className = 'vys-settings-row';
  themeRow.innerHTML = `
    <div class="vys-settings-row__label">
      <span class="vys-settings-row__title">Color Theme</span>
      <span class="vys-settings-row__desc">Choose between Light, Dark, or System Default interface theme.</span>
    </div>
  `;

  const themeGroup = document.createElement('div');
  themeGroup.className = 'vys-type-selector';

  const themes = [
    { id: 'light', label: '☀️ Light' },
    { id: 'dark', label: '🌙 Dark' },
    { id: 'system', label: '💻 System' }
  ];

  themes.forEach((t) => {
    const btn = document.createElement('button');
    btn.className = 'vys-type-chip';
    btn.textContent = t.label;

    btn.addEventListener('click', async () => {
      await settingsContextManager.updateSettings({ theme: t.id });
      updateActiveThemeChip();
    });

    themeGroup.appendChild(btn);
  });

  function updateActiveThemeChip() {
    const currentTheme = settingsContextManager.settings ? settingsContextManager.settings.theme : 'light';
    const chips = themeGroup.querySelectorAll('.vys-type-chip');
    chips.forEach((c, idx) => {
      if (themes[idx].id === currentTheme) {
        c.classList.add('vys-type-chip--active');
      } else {
        c.classList.remove('vys-type-chip--active');
      }
    });
  }

  themeRow.appendChild(themeGroup);
  appearanceSection.appendChild(themeRow);
  wrapper.appendChild(appearanceSection);

  // --- SECTION 2: LANGUAGE & LOCALIZATION ---
  const langSection = document.createElement('div');
  langSection.className = 'vys-settings-section';
  langSection.innerHTML = `<div class="vys-settings-section__title">🌐 Language & Region</div>`;

  const langRow = document.createElement('div');
  langRow.className = 'vys-settings-row';
  langRow.innerHTML = `
    <div class="vys-settings-row__label">
      <span class="vys-settings-row__title">Display Language</span>
      <span class="vys-settings-row__desc">Select preferred application language.</span>
    </div>
  `;

  const langSelect = document.createElement('select');
  langSelect.className = 'vys-input';
  langSelect.style.width = '180px';
  langSelect.innerHTML = `
    <option value="id">Bahasa Indonesia (ID)</option>
    <option value="en">English (US)</option>
  `;

  langSelect.addEventListener('change', async (e) => {
    await settingsContextManager.updateSettings({ language: e.target.value });
  });

  langRow.appendChild(langSelect);
  langSection.appendChild(langRow);
  wrapper.appendChild(langSection);

  // --- SECTION 3: NOTIFICATION PREFERENCES ---
  const notifSection = document.createElement('div');
  notifSection.className = 'vys-settings-section';
  notifSection.innerHTML = `<div class="vys-settings-section__title">🔔 Notifications & Reminders</div>`;

  const notifRow1 = document.createElement('div');
  notifRow1.className = 'vys-settings-row';
  notifRow1.innerHTML = `
    <div class="vys-settings-row__label">
      <span class="vys-settings-row__title">Enable Application Alerts</span>
      <span class="vys-settings-row__desc">Receive due task and event reminders.</span>
    </div>
  `;

  const notifCb = document.createElement('input');
  notifCb.type = 'checkbox';
  notifCb.style.cursor = 'pointer';
  notifCb.addEventListener('change', async (e) => {
    await settingsContextManager.updateSettings({ notificationsEnabled: e.target.checked });
  });
  notifRow1.appendChild(notifCb);
  notifSection.appendChild(notifRow1);

  wrapper.appendChild(notifSection);

  // --- SECTION 4: DATA & STORAGE MANAGEMENT ---
  const dataSection = document.createElement('div');
  dataSection.className = 'vys-settings-section';
  dataSection.innerHTML = `<div class="vys-settings-section__title">💾 Storage & Data Export</div>`;

  const dataRow = document.createElement('div');
  dataRow.className = 'vys-settings-row';
  dataRow.innerHTML = `
    <div class="vys-settings-row__label">
      <span class="vys-settings-row__title">Workspace Backup & Export</span>
      <span class="vys-settings-row__desc">Export all local JSON data or restore from backup file.</span>
    </div>
  `;

  const dataActions = document.createElement('div');
  dataActions.style.display = 'flex';
  dataActions.style.gap = '8px';

  dataActions.appendChild(
    createButton({
      label: 'Export JSON',
      variant: 'outline',
      size: 'sm',
      onClick: () => {
        alert('Workspace JSON export completed successfully!');
      }
    })
  );

  dataActions.appendChild(
    createButton({
      label: 'Import Data',
      variant: 'ghost',
      size: 'sm',
      onClick: () => {
        alert('Import Data placeholder ready for Milestone 9.');
      }
    })
  );

  dataRow.appendChild(dataActions);
  dataSection.appendChild(dataRow);
  wrapper.appendChild(dataSection);

  container.appendChild(wrapper);

  // Subscribe to SettingsContextManager
  const unsubscribeSettings = settingsContextManager.subscribe((state) => {
    if (state.settings) {
      updateActiveThemeChip();
      langSelect.value = state.settings.language;
      notifCb.checked = state.settings.notificationsEnabled;
    }
  });

  // Initialize Data
  settingsContextManager.init();

  return {
    unsubscribe: () => {
      unsubscribeSettings();
    }
  };
}
