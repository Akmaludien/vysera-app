import { createButton } from './Button.js';
import { createBadge } from './Badge.js';
import { showToast } from './Toast.js';
import { localStorageCaptureRepository, CreateCaptureUseCase, GetCapturesUseCase } from '../../core/index.js';

export function createQuickCaptureModal() {
  const createUseCase = new CreateCaptureUseCase(localStorageCaptureRepository);
  const getUseCase = new GetCapturesUseCase(localStorageCaptureRepository);

  const backdrop = document.createElement('div');
  backdrop.className = 'vys-modal-backdrop';

  const modal = document.createElement('div');
  modal.className = 'vys-capture-modal';

  // Header
  const header = document.createElement('div');
  header.className = 'vys-capture-modal__header';
  header.innerHTML = `
    <h2 class="vys-capture-modal__title">⚡ Quick Capture</h2>
    <span class="text-label-sm text-muted">Esc to close</span>
  `;
  modal.appendChild(header);

  // Textarea
  const textarea = document.createElement('textarea');
  textarea.className = 'vys-capture-modal__textarea';
  textarea.placeholder = 'What is on your mind? Capture a thought, task, or note...';
  modal.appendChild(textarea);

  // Type Selector Options
  let selectedType = 'note';
  const optionsRow = document.createElement('div');
  optionsRow.className = 'vys-capture-modal__options';

  const typeSelector = document.createElement('div');
  typeSelector.className = 'vys-type-selector';

  const types = [
    { id: 'note', label: '📝 Note' },
    { id: 'task', label: '✅ Task' },
    { id: 'idea', label: '💡 Idea' }
  ];

  types.forEach((typeObj) => {
    const chip = document.createElement('button');
    chip.className = `vys-type-chip${typeObj.id === selectedType ? ' vys-type-chip--active' : ''}`;
    chip.textContent = typeObj.label;

    chip.addEventListener('click', () => {
      selectedType = typeObj.id;
      typeSelector.querySelectorAll('.vys-type-chip').forEach((c) => c.classList.remove('vys-type-chip--active'));
      chip.classList.add('vys-type-chip--active');
    });

    typeSelector.appendChild(chip);
  });
  optionsRow.appendChild(typeSelector);

  // Actions
  const actionsGroup = document.createElement('div');
  actionsGroup.style.display = 'flex';
  actionsGroup.style.gap = '8px';

  const cancelBtn = createButton({
    label: 'Cancel',
    variant: 'ghost',
    size: 'sm',
    onClick: close
  });

  const saveBtn = createButton({
    label: 'Save Capture',
    variant: 'primary',
    size: 'sm',
    onClick: handleSave
  });

  actionsGroup.appendChild(cancelBtn);
  actionsGroup.appendChild(saveBtn);
  optionsRow.appendChild(actionsGroup);
  modal.appendChild(optionsRow);

  // History List Container
  const historyContainer = document.createElement('div');
  historyContainer.className = 'vys-capture-modal__history';
  modal.appendChild(historyContainer);

  backdrop.appendChild(modal);

  // Keyboard Event Listener (Ctrl + K to open, Esc to close)
  window.addEventListener('keydown', (e) => {
    if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 'k') {
      e.preventDefault();
      toggle();
    } else if (e.key === 'Escape' && backdrop.classList.contains('vys-modal-backdrop--open')) {
      close();
    }
  });

  backdrop.addEventListener('click', (e) => {
    if (e.target === backdrop) close();
  });

  async function handleSave() {
    const content = textarea.value.trim();
    if (!content) {
      showToast({ type: 'warning', message: 'Capture content cannot be empty.' });
      return;
    }

    const res = await createUseCase.execute({ content, type: selectedType });
    if (res.isSuccess) {
      textarea.value = '';
      showToast({ type: 'success', message: `Quick ${selectedType} captured successfully!` });
      await renderHistory();
      close();
    } else {
      showToast({ type: 'error', message: 'Failed to save capture.' });
    }
  }

  async function renderHistory() {
    const res = await getUseCase.execute();
    if (res.isSuccess) {
      const items = res.value.slice(0, 5); // Show latest 5 captures
      historyContainer.innerHTML = `
        <span class="text-label-sm text-muted">Recent Captures (${items.length}):</span>
      `;
      const list = document.createElement('div');
      list.style.display = 'flex';
      list.style.flexDirection = 'column';
      list.style.gap = '6px';
      list.style.marginTop = '6px';

      items.forEach((item) => {
        const row = document.createElement('div');
        row.style.display = 'flex';
        row.style.justifyContent = 'space-between';
        row.style.alignItems = 'center';
        row.style.fontSize = '12px';
        row.style.padding = '4px 0';
        row.style.borderBottom = '1px solid var(--color-border)';

        row.innerHTML = `
          <span style="color: var(--color-on-surface); font-weight: 500;">${item.content}</span>
        `;
        row.appendChild(createBadge({ label: item.type.toUpperCase(), variant: 'muted' }));
        list.appendChild(row);
      });

      historyContainer.appendChild(list);
    }
  }

  function open() {
    backdrop.classList.add('vys-modal-backdrop--open');
    textarea.focus();
    renderHistory();
  }

  function close() {
    backdrop.classList.remove('vys-modal-backdrop--open');
  }

  function toggle() {
    if (backdrop.classList.contains('vys-modal-backdrop--open')) {
      close();
    } else {
      open();
    }
  }

  return { element: backdrop, open, close, toggle };
}
