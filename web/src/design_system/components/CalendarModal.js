import { createButton } from './Button.js';
import { createInput } from './Input.js';
import { calendarContextManager, taskContextManager, noteContextManager } from '../../core/index.js';

export function createCalendarModal() {
  const backdrop = document.createElement('div');
  backdrop.className = 'vys-modal-backdrop';

  const modal = document.createElement('div');
  modal.className = 'vys-calendar-modal';

  let currentEvent = null; // null for Create, CalendarEventEntity for Edit

  // Header
  const header = document.createElement('div');
  header.className = 'vys-capture-modal__header';
  const titleEl = document.createElement('h2');
  titleEl.className = 'vys-capture-modal__title';
  titleEl.textContent = '📅 Create Calendar Event / Timeblock';
  header.appendChild(titleEl);
  modal.appendChild(header);

  // Form Container
  const form = document.createElement('div');
  form.style.display = 'flex';
  form.style.flexDirection = 'column';
  form.style.gap = '12px';

  const titleInput = createInput({
    label: 'Event Title',
    placeholder: 'e.g. Architecture Review Sync, Focus Timeblock...',
    id: 'event-title-input'
  });
  form.appendChild(titleInput);

  const descInput = createInput({
    label: 'Description / Location',
    placeholder: 'Agenda, meeting link, or physical location...',
    id: 'event-desc-input'
  });
  form.appendChild(descInput);

  // Start Time & End Time Row
  const timeRow = document.createElement('div');
  timeRow.style.display = 'grid';
  timeRow.style.gridTemplateColumns = '1fr 1fr';
  timeRow.style.gap = '12px';

  const startGroup = document.createElement('div');
  startGroup.className = 'vys-field';
  startGroup.innerHTML = `<label class="vys-field__label">Start Date & Time</label>`;
  const startInput = document.createElement('input');
  startInput.type = 'datetime-local';
  startInput.className = 'vys-input';
  startGroup.appendChild(startInput);
  timeRow.appendChild(startGroup);

  const endGroup = document.createElement('div');
  endGroup.className = 'vys-field';
  endGroup.innerHTML = `<label class="vys-field__label">End Date & Time</label>`;
  const endInput = document.createElement('input');
  endInput.type = 'datetime-local';
  endInput.className = 'vys-input';
  endGroup.appendChild(endInput);
  timeRow.appendChild(endGroup);

  form.appendChild(timeRow);

  // Associated Task & Note Row
  const assocRow = document.createElement('div');
  assocRow.style.display = 'grid';
  assocRow.style.gridTemplateColumns = '1fr 1fr';
  assocRow.style.gap = '12px';

  const taskGroup = document.createElement('div');
  taskGroup.className = 'vys-field';
  taskGroup.innerHTML = `<label class="vys-field__label">Associated Task</label>`;
  const taskSelect = document.createElement('select');
  taskSelect.className = 'vys-input';
  taskGroup.appendChild(taskSelect);
  assocRow.appendChild(taskGroup);

  const noteGroup = document.createElement('div');
  noteGroup.className = 'vys-field';
  noteGroup.innerHTML = `<label class="vys-field__label">Associated Note</label>`;
  const noteSelect = document.createElement('select');
  noteSelect.className = 'vys-input';
  noteGroup.appendChild(noteSelect);
  assocRow.appendChild(noteGroup);

  form.appendChild(assocRow);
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
    label: 'Save Event',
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

  function populateDropdowns(selectedTaskId = null, selectedNoteId = null) {
    taskSelect.innerHTML = `<option value="">None (No task link)</option>`;
    taskContextManager.tasks.forEach((t) => {
      const opt = document.createElement('option');
      opt.value = t.id;
      opt.textContent = `✅ ${t.title}`;
      if (selectedTaskId === t.id) opt.selected = true;
      taskSelect.appendChild(opt);
    });

    noteSelect.innerHTML = `<option value="">None (No note link)</option>`;
    noteContextManager.notes.forEach((n) => {
      const opt = document.createElement('option');
      opt.value = n.id;
      opt.textContent = `📝 ${n.title}`;
      if (selectedNoteId === n.id) opt.selected = true;
      noteSelect.appendChild(opt);
    });
  }

  async function handleSave() {
    const title = titleInput.querySelector('input').value.trim();
    const description = descInput.querySelector('input').value.trim();
    const startTime = startInput.value ? new Date(startInput.value).toISOString() : new Date().toISOString();
    const endTime = endInput.value ? new Date(endInput.value).toISOString() : new Date(Date.now() + 3600000).toISOString();
    const associatedTaskId = taskSelect.value || null;
    const associatedNoteId = noteSelect.value || null;

    if (!title) {
      alert('Calendar event title is required.');
      return;
    }

    if (currentEvent) {
      await calendarContextManager.updateEvent({
        ...currentEvent.toJSON(),
        title,
        description,
        startTime,
        endTime,
        associatedTaskId,
        associatedNoteId
      });
    } else {
      await calendarContextManager.createEvent({
        title,
        description,
        startTime,
        endTime,
        associatedTaskId,
        associatedNoteId
      });
    }

    close();
  }

  function open(eventToEdit = null) {
    currentEvent = eventToEdit;
    populateDropdowns(eventToEdit ? eventToEdit.associatedTaskId : null, eventToEdit ? eventToEdit.associatedNoteId : null);

    const titleElInput = titleInput.querySelector('input');
    const descElInput = descInput.querySelector('input');

    const now = new Date();
    const nowIsoLocal = new Date(now.getTime() - now.getTimezoneOffset() * 60000).toISOString().slice(0, 16);
    const endIsoLocal = new Date(now.getTime() + 3600000 - now.getTimezoneOffset() * 60000).toISOString().slice(0, 16);

    if (eventToEdit) {
      titleEl.textContent = `✏️ Edit Event: ${eventToEdit.title}`;
      titleElInput.value = eventToEdit.title;
      descElInput.value = eventToEdit.description;
      startInput.value = eventToEdit.startTime.slice(0, 16);
      endInput.value = eventToEdit.endTime.slice(0, 16);
    } else {
      titleEl.textContent = '📅 Create Calendar Event / Timeblock';
      titleElInput.value = '';
      descElInput.value = '';
      startInput.value = nowIsoLocal;
      endInput.value = endIsoLocal;
    }

    backdrop.classList.add('vys-modal-backdrop--open');
    titleElInput.focus();
  }

  function close() {
    backdrop.classList.remove('vys-modal-backdrop--open');
  }

  return { element: backdrop, open, close };
}
