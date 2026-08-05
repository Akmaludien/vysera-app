import { createButton } from './Button.js';
import { createInput } from './Input.js';
import { showToast } from './Toast.js';
import { spaceContextManager } from '../../core/index.js';

export function createSpaceModal() {
  const backdrop = document.createElement('div');
  backdrop.className = 'vys-modal-backdrop';

  const modal = document.createElement('div');
  modal.className = 'vys-space-modal';

  let currentSpace = null; // null for Create, SpaceEntity for Edit

  // Header
  const header = document.createElement('div');
  header.className = 'vys-capture-modal__header';
  const titleEl = document.createElement('h2');
  titleEl.className = 'vys-capture-modal__title';
  titleEl.textContent = '🌌 Create New Space';
  header.appendChild(titleEl);
  modal.appendChild(header);

  // Form Fields Container
  const form = document.createElement('div');
  form.style.display = 'flex';
  form.style.flexDirection = 'column';
  form.style.gap = '14px';

  // Space Name Input
  const nameInput = createInput({
    label: 'Space Name',
    placeholder: 'e.g. Q4 Strategy, Personal Health, ML Research...',
    id: 'space-name-input'
  });
  form.appendChild(nameInput);

  // Description Input
  const descInput = createInput({
    label: 'Description (Optional)',
    placeholder: 'Context overview and objectives...',
    id: 'space-desc-input'
  });
  form.appendChild(descInput);

  // Icon Selector
  const iconGroup = document.createElement('div');
  iconGroup.className = 'vys-field';
  iconGroup.innerHTML = `<label class="vys-field__label">Icon</label>`;
  const iconPicker = document.createElement('div');
  iconPicker.className = 'vys-icon-picker';
  const icons = ['🚀', '🎯', '🌿', '🎓', '⚡', '💻', '🎨', '📚'];
  let selectedIcon = '🚀';

  icons.forEach((icon) => {
    const btn = document.createElement('button');
    btn.className = `vys-icon-chip${icon === selectedIcon ? ' vys-icon-chip--selected' : ''}`;
    btn.textContent = icon;
    btn.addEventListener('click', () => {
      selectedIcon = icon;
      iconPicker.querySelectorAll('.vys-icon-chip').forEach((b) => b.classList.remove('vys-icon-chip--selected'));
      btn.classList.add('vys-icon-chip--selected');
    });
    iconPicker.appendChild(btn);
  });
  iconGroup.appendChild(iconPicker);
  form.appendChild(iconGroup);

  // Color Swatch Selector
  const colorGroup = document.createElement('div');
  colorGroup.className = 'vys-field';
  colorGroup.innerHTML = `<label class="vys-field__label">Color Theme</label>`;
  const colorPicker = document.createElement('div');
  colorPicker.className = 'vys-color-picker';
  const colors = ['#4F46E5', '#0D9488', '#D97706', '#E11D48', '#059669', '#7C3AED'];
  let selectedColor = '#4F46E5';

  colors.forEach((hex) => {
    const swatch = document.createElement('div');
    swatch.className = `vys-color-swatch${hex === selectedColor ? ' vys-color-swatch--selected' : ''}`;
    swatch.style.backgroundColor = hex;
    swatch.addEventListener('click', () => {
      selectedColor = hex;
      colorPicker.querySelectorAll('.vys-color-swatch').forEach((s) => s.classList.remove('vys-color-swatch--selected'));
      swatch.classList.add('vys-color-swatch--selected');
    });
    colorPicker.appendChild(swatch);
  });
  colorGroup.appendChild(colorPicker);
  form.appendChild(colorGroup);

  // Category Selector
  const categoryGroup = document.createElement('div');
  categoryGroup.className = 'vys-field';
  categoryGroup.innerHTML = `<label class="vys-field__label">Category</label>`;
  const catPicker = document.createElement('div');
  catPicker.className = 'vys-type-selector';
  const categories = [
    { id: 'work', label: '💼 Work' },
    { id: 'personal', label: '🌿 Personal' },
    { id: 'study', label: '🎓 Study' }
  ];
  let selectedCategory = 'work';

  categories.forEach((cat) => {
    const chip = document.createElement('button');
    chip.className = `vys-type-chip${cat.id === selectedCategory ? ' vys-type-chip--active' : ''}`;
    chip.textContent = cat.label;
    chip.addEventListener('click', () => {
      selectedCategory = cat.id;
      catPicker.querySelectorAll('.vys-type-chip').forEach((c) => c.classList.remove('vys-type-chip--active'));
      chip.classList.add('vys-type-chip--active');
    });
    catPicker.appendChild(chip);
  });
  categoryGroup.appendChild(catPicker);
  form.appendChild(categoryGroup);

  modal.appendChild(form);

  // Actions
  const actionsRow = document.createElement('div');
  actionsRow.style.display = 'flex';
  actionsRow.style.justifyContent = 'flex-end';
  actionsRow.style.gap = '8px';
  actionsRow.style.marginTop = '12px';

  const cancelBtn = createButton({
    label: 'Cancel',
    variant: 'ghost',
    size: 'sm',
    onClick: close
  });

  const saveBtn = createButton({
    label: 'Save Space',
    variant: 'primary',
    size: 'sm',
    onClick: handleSave
  });

  actionsRow.appendChild(cancelBtn);
  actionsRow.appendChild(saveBtn);
  modal.appendChild(actionsRow);

  backdrop.appendChild(modal);

  backdrop.addEventListener('click', (e) => {
    if (e.target === backdrop) close();
  });

  async function handleSave() {
    const nameEl = nameInput.querySelector('input');
    const descEl = descInput.querySelector('input');
    const name = nameEl.value.trim();
    const description = descEl.value.trim();

    if (!name) {
      showToast({ type: 'warning', message: 'Space name is required.' });
      return;
    }

    if (currentSpace) {
      // Edit mode
      const updated = {
        ...currentSpace.toJSON(),
        name,
        description,
        icon: selectedIcon,
        color: selectedColor,
        category: selectedCategory
      };
      await spaceContextManager.updateSpace(updated);
      showToast({ type: 'success', message: `Space "${name}" updated` });
    } else {
      // Create mode
      await spaceContextManager.createSpace({
        name,
        description,
        icon: selectedIcon,
        color: selectedColor,
        category: selectedCategory
      });
      showToast({ type: 'success', message: `New Space "${name}" created` });
    }

    close();
  }

  function open(spaceToEdit = null) {
    currentSpace = spaceToEdit;
    const nameEl = nameInput.querySelector('input');
    const descEl = descInput.querySelector('input');

    if (spaceToEdit) {
      titleEl.textContent = `✏️ Edit Space: ${spaceToEdit.name}`;
      nameEl.value = spaceToEdit.name;
      descEl.value = spaceToEdit.description;
      selectedIcon = spaceToEdit.icon;
      selectedColor = spaceToEdit.color;
      selectedCategory = spaceToEdit.category;
    } else {
      titleEl.textContent = '🌌 Create New Space';
      nameEl.value = '';
      descEl.value = '';
      selectedIcon = '🚀';
      selectedColor = '#4F46E5';
      selectedCategory = 'work';
    }

    backdrop.classList.add('vys-modal-backdrop--open');
    nameEl.focus();
  }

  function close() {
    backdrop.classList.remove('vys-modal-backdrop--open');
  }

  return { element: backdrop, open, close };
}
