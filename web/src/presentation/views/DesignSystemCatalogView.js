import { themeManager, createButton, createCard, createInput, createBadge } from '@/design_system/index.js';
import { Result } from '@/core/index.js';

export function renderDesignSystemCatalog(container) {
  container.innerHTML = '';

  const wrapper = document.createElement('div');
  wrapper.style.maxWidth = '1200px';
  wrapper.style.margin = '0 auto';
  wrapper.style.padding = '32px 16px';
  wrapper.style.display = 'flex';
  wrapper.style.flexDirection = 'column';
  wrapper.style.gap = '32px';

  // --- HEADER & THEME TOGGLE ---
  const headerCard = createCard({
    title: 'Vysera Design System v1.0 Catalog',
    subtitle: 'Milestone 0: Foundation & Clean Architecture Verification',
    isBento: true,
    isGlass: true,
    content: (() => {
      const div = document.createElement('div');
      div.style.display = 'flex';
      div.style.justifyContent = 'space-between';
      div.style.alignItems = 'center';
      div.style.marginTop = '12px';

      const desc = document.createElement('p');
      desc.className = 'text-body-md';
      desc.style.maxWidth = '700px';
      desc.textContent = 'Semua token visual, variabel CSS, komponen dasar, barrel export, dan modul Clean Architecture telah dikunci dan terverifikasi sesuai spesifikasi Design System v1.0.';

      const themeBtn = createButton({
        label: `Theme: ${themeManager.getTheme().toUpperCase()}`,
        variant: 'secondary',
        icon: '🌙',
        onClick: () => {
          const next = themeManager.toggleTheme();
          themeBtn.querySelector('.vys-btn__label').textContent = `Theme: ${next.toUpperCase()}`;
        }
      });

      div.appendChild(desc);
      div.appendChild(themeBtn);
      return div;
    })()
  });
  wrapper.appendChild(headerCard);

  // --- SECTION 1: COLOR SWATCHES ---
  const colorSection = document.createElement('section');
  colorSection.innerHTML = `<h2 class="text-headline-lg" style="margin-bottom: 16px;">1. Color Palette (Tokens)</h2>`;
  
  const colorGrid = document.createElement('div');
  colorGrid.style.display = 'grid';
  colorGrid.style.gridTemplateColumns = 'repeat(auto-fit, minmax(180px, 1fr))';
  colorGrid.style.gap = '16px';

  const swatches = [
    { name: 'Primary', token: '--color-primary', hex: '#4F46E5' },
    { name: 'Primary Dim', token: '--color-primary-dim', hex: '#3525CD' },
    { name: 'Background', token: '--color-bg', hex: '#FAF8FF' },
    { name: 'Surface', token: '--color-surface', hex: '#FAF8FF' },
    { name: 'On Surface', token: '--color-on-surface', hex: '#131B2E' },
    { name: 'Muted Text', token: '--color-muted', hex: '#64748B' },
    { name: 'Border', token: '--color-border', hex: '#E2E8F0' },
    { name: 'Teal Accent', token: '--color-accent-teal', hex: '#0D9488' }
  ];

  swatches.forEach(swatch => {
    const card = document.createElement('div');
    card.style.background = 'var(--color-surface-elevated)';
    card.style.border = '1px solid var(--color-border)';
    card.style.borderRadius = 'var(--radius-xl)';
    card.style.padding = '12px';

    const colorBox = document.createElement('div');
    colorBox.style.height = '64px';
    colorBox.style.borderRadius = 'var(--radius-lg)';
    colorBox.style.backgroundColor = `var(${swatch.token})`;
    colorBox.style.marginBottom = '8px';
    colorBox.style.border = '1px solid var(--color-border)';

    const label = document.createElement('div');
    label.className = 'text-label-sm';
    label.innerHTML = `<strong>${swatch.name}</strong><br><span class="text-muted">${swatch.hex}</span>`;

    card.appendChild(colorBox);
    card.appendChild(label);
    colorGrid.appendChild(card);
  });
  colorSection.appendChild(colorGrid);
  wrapper.appendChild(colorSection);

  // --- SECTION 2: TYPOGRAPHY SCALE ---
  const typeSection = document.createElement('section');
  typeSection.innerHTML = `<h2 class="text-headline-lg" style="margin-bottom: 16px;">2. Typography Scale</h2>`;
  
  const typeCard = createCard({
    content: (() => {
      const box = document.createElement('div');
      box.style.display = 'flex';
      box.style.flexDirection = 'column';
      box.style.gap = '16px';

      box.innerHTML = `
        <div>
          <span class="text-label-sm text-muted">Display (32px / lh 40px)</span>
          <div class="text-display">Today & Spaces Dashboard</div>
        </div>
        <div>
          <span class="text-label-sm text-muted">Display Mobile (28px / lh 36px)</span>
          <div class="text-display-mobile">Good morning, Akmal</div>
        </div>
        <div>
          <span class="text-label-sm text-muted">Headline LG (20px / lh 28px / 600)</span>
          <div class="text-headline-lg">Today's Tasks & Recent Moments</div>
        </div>
        <div>
          <span class="text-label-sm text-muted">Body MD (16px / lh 24px / 400)</span>
          <div class="text-body-md">Vysera connects your productivity spaces, tasks, notes, and AI assistant into a seamless flow.</div>
        </div>
        <div>
          <span class="text-label-sm text-muted">Label SM (13px / lh 16px / 500)</span>
          <div class="text-label-sm">CAPTION & METADATA LABELS</div>
        </div>
      `;
      return box;
    })()
  });
  typeSection.appendChild(typeCard);
  wrapper.appendChild(typeSection);

  // --- SECTION 3: SHARED COMPONENTS ---
  const compSection = document.createElement('section');
  compSection.innerHTML = `<h2 class="text-headline-lg" style="margin-bottom: 16px;">3. Shared Component Primitives</h2>`;
  
  const compGrid = document.createElement('div');
  compGrid.style.display = 'grid';
  compGrid.style.gridTemplateColumns = 'repeat(auto-fit, minmax(320px, 1fr))';
  compGrid.style.gap = '20px';

  // Buttons Card
  const btnShowcase = createCard({
    title: 'Button Primitives (Pill Style)',
    content: (() => {
      const box = document.createElement('div');
      box.style.display = 'flex';
      box.style.flexWrap = 'wrap';
      box.style.gap = '10px';

      box.appendChild(createButton({ label: 'Primary Button', variant: 'primary' }));
      box.appendChild(createButton({ label: 'Secondary', variant: 'secondary' }));
      box.appendChild(createButton({ label: 'Outline', variant: 'outline' }));
      box.appendChild(createButton({ label: 'Ghost', variant: 'ghost' }));
      box.appendChild(createButton({ label: 'Small', variant: 'primary', size: 'sm' }));
      box.appendChild(createButton({ icon: '✨', iconOnly: true, variant: 'primary' }));

      return box;
    })()
  });

  // Inputs & Badges Card
  const formShowcase = createCard({
    title: 'Inputs & Badges Showcase',
    content: (() => {
      const box = document.createElement('div');
      box.style.display = 'flex';
      box.style.flexDirection = 'column';
      box.style.gap = '16px';

      const searchInput = createInput({
        placeholder: 'Search spaces, notes, or tasks (Ctrl + K)...',
        iconLeading: '🔍'
      });

      const badgeRow = document.createElement('div');
      badgeRow.style.display = 'flex';
      badgeRow.style.gap = '8px';
      badgeRow.style.flexWrap = 'wrap';

      badgeRow.appendChild(createBadge({ label: 'P0 Critical', variant: 'rose' }));
      badgeRow.appendChild(createBadge({ label: 'In Progress', variant: 'amber' }));
      badgeRow.appendChild(createBadge({ label: 'Completed', variant: 'emerald' }));
      badgeRow.appendChild(createBadge({ label: 'Work Space', variant: 'teal' }));
      badgeRow.appendChild(createBadge({ label: 'Default', variant: 'primary' }));

      box.appendChild(searchInput);
      box.appendChild(badgeRow);
      return box;
    })()
  });

  compGrid.appendChild(btnShowcase);
  compGrid.appendChild(formShowcase);
  compSection.appendChild(compGrid);
  wrapper.appendChild(compSection);

  // --- SECTION 4: CLEAN ARCHITECTURE VERIFICATION ---
  const archSection = document.createElement('section');
  archSection.innerHTML = `<h2 class="text-headline-lg" style="margin-bottom: 16px;">4. Clean Architecture Domain Contracts Check</h2>`;
  
  const testResult = Result.ok({
    status: 'Clean Architecture Contracts Loaded via Barrel Export',
    importAlias: '@/core/index.js & '@/design_system/index.js',
    timestamp: new Date().toISOString()
  });

  const archCard = createCard({
    isBento: true,
    title: 'Framework-Agnostic Core Status',
    subtitle: 'Result<T, E> & Domain Base Classes active',
    content: (() => {
      const pre = document.createElement('pre');
      pre.style.background = 'var(--color-bg)';
      pre.style.padding = '16px';
      pre.style.borderRadius = 'var(--radius-lg)';
      pre.style.border = '1px solid var(--color-border)';
      pre.style.fontSize = '14px';
      pre.style.overflowX = 'auto';
      pre.textContent = JSON.stringify(testResult.value, null, 2);
      return pre;
    })()
  });

  archSection.appendChild(archCard);
  wrapper.appendChild(archSection);

  container.appendChild(wrapper);
}
