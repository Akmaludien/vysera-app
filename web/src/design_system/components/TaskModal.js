import { createButton } from './Button.js';
import { createInput } from './Input.js';
import { showToast } from './Toast.js';
import { taskContextManager, noteContextManager } from '../../core/index.js';

export function createTaskModal() {
  const backdrop = document.createElement('div');
  backdrop.className = 'vys-modal-backdrop';

  const modal = document.createElement('div');
  modal.className = 'vys-task-modal';

  let currentTask = null; // null for Create, TaskEntity for Edit
  let subtasksList = [];

  // Header
  const header = document.createElement('div');
  header.className = 'vys-capture-modal__header';
  const titleEl = document.createElement('h2');
  titleEl.className = 'vys-capture-modal__title';
  titleEl.textContent = '✅ Create Action Item / Task';
  header.appendChild(titleEl);
  modal.appendChild(header);

  // Form Container
  const form = document.createElement('div');
  form.style.display = 'flex';
  form.style.flexDirection = 'column';
  form.style.gap = '12px';

  const titleInput = createInput({
    label: 'Task Title',
    placeholder: 'e.g. Implement Task Repository, Finalize UI...',
    id: 'task-title-input'
  });
  form.appendChild(titleInput);

  const descInput = createInput({
    label: 'Description / Instructions',
    placeholder: 'Details, context, or execution steps...',
    id: 'task-desc-input'
  });
  form.appendChild(descInput);

  // Status & Priority Row
  const row1 = document.createElement('div');
  row1.style.display = 'grid';
  row1.style.gridTemplateColumns = '1fr 1fr';
  row1.style.gap = '12px';

  // Status Selector
  const statusGroup = document.createElement('div');
  statusGroup.className = 'vys-field';
  statusGroup.innerHTML = `<label class="vys-field__label">Status</label>`;
  const statusSelect = document.createElement('select');
  statusSelect.className = 'vys-input';
  statusSelect.innerHTML = `
    <option value="todo">To Do</option>
    <option value="in_progress">In Progress</option>
    <option value="completed">Completed</option>
  `;
  statusGroup.appendChild(statusSelect);
  row1.appendChild(statusGroup);

  // Priority Selector
  const priorityGroup = document.createElement('div');
  priorityGroup.className = 'vys-field';
  priorityGroup.innerHTML = `<label class="vys-field__label">Priority</label>`;
  const prioritySelect = document.createElement('select');
  prioritySelect.className = 'vys-input';
  prioritySelect.innerHTML = `
    <option value="low">Low Priority</option>
    <option value="medium" selected>Medium Priority</option>
    <option value="high">High Priority</option>
    <option value="urgent">🔴 URGENT (P0)</option>
  `;
  priorityGroup.appendChild(prioritySelect);
  row1.appendChild(priorityGroup);
  form.appendChild(row1);

  // Due Date & Note Association Row
  const row2 = document.createElement('div');
  row2.style.display = 'grid';
  row2.style.gridTemplateColumns = '1fr 1fr';
  row2.style.gap = '12px';

  // Due Date Input
  const dateGroup = document.createElement('div');
  dateGroup.className = 'vys-field';
  dateGroup.innerHTML = `<label class="vys-field__label">Due Date</label>`;
  const dateInput = document.createElement('input');
  dateInput.type = 'date';
  dateInput.className = 'vys-input';
  dateGroup.appendChild(dateInput);
  row2.appendChild(dateGroup);

  // Note Link Selector (Relates Task to NoteEntity!)
  const noteLinkGroup = document.createElement('div');
  noteLinkGroup.className = 'vys-field';
  noteLinkGroup.innerHTML = `<label class="vys-field__label">Link to Note</label>`;
  const noteSelect = document.createElement('select');
  noteSelect.className = 'vys-input';
  noteLinkGroup.appendChild(noteSelect);
  row2.appendChild(noteLinkGroup);
  form.appendChild(row2);

  // Subtasks Checklist Builder
  const subtaskGroup = document.createElement('div');
  subtaskGroup.className = 'vys-field';
  subtaskGroup.innerHTML = `<label class="vys-field__label">Subtasks Checklist</label>`;

  const addSubtaskRow = document.createElement('div');
  addSubtaskRow.style.display = 'flex';
  addSubtaskRow.style.gap = '8px';

  const newSubtaskInput = createInput({
    placeholder: 'Add a subtask item...'
  });
  newSubtaskInput.style.flex = '1';

  const addSubtaskBtn = createButton({
    label: '+ Add',
    variant: 'secondary',
    size: 'sm',
    onClick: () => {
      const inp = newSubtaskInput.querySelector('input');
      const text = inp.value.trim();
      if (text) {
        subtasksList.push({
          id: `st_${Date.now()}_${Math.random().toString(36).substr(2, 4)}`,
          title: text,
          completed: false
        });
        inp.value = '';
        renderSubtasks();
      }
    }
  });

  addSubtaskRow.appendChild(newSubtaskInput);
  addSubtaskRow.appendChild(addSubtaskBtn);
  subtaskGroup.appendChild(addSubtaskRow);

  const subtasksListContainer = document.createElement('div');
  subtasksListContainer.style.display = 'flex';
  subtasksListContainer.style.flexDirection = 'column';
  subtasksListContainer.style.gap = '4px';
  subtasksListContainer.style.marginTop = '8px';
  subtaskGroup.appendChild(subtasksListContainer);

  form.appendChild(subtaskGroup);
  modal.appendChild(form);

  // Actions Row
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
    label: 'Save Task',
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

  function renderSubtasks() {
    subtasksListContainer.innerHTML = '';
    subtasksList.forEach((st, idx) => {
      const item = document.createElement('div');
      item.style.display = 'flex';
      item.style.alignItems = 'center';
      item.style.justifyContent = 'space-between';
      item.style.padding = '4px 8px';
      item.style.backgroundColor = 'var(--color-surface)';
      item.style.borderRadius = 'var(--radius-sm)';
      item.style.fontSize = '13px';

      item.innerHTML = `
        <span>${st.completed ? '✅' : '⏳'} ${st.title}</span>
        <button type="button" style="background:none;border:none;cursor:pointer;color:var(--color-muted);" aria-label="Remove Subtask">✕</button>
      `;

      item.querySelector('button').addEventListener('click', () => {
        subtasksList.splice(idx, 1);
        renderSubtasks();
      });

      subtasksListContainer.appendChild(item);
    });
  }

  function populateNotesDropdown(selectedNoteId = null) {
    noteSelect.innerHTML = `<option value="">None (No linked note)</option>`;
    const notes = noteContextManager.notes;
    notes.forEach((n) => {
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
    const status = statusSelect.value;
    const priority = prioritySelect.value;
    const dueDate = dateInput.value || null;
    const noteId = noteSelect.value || null;

    if (!title) {
      showToast({ type: 'warning', message: 'Task title is required.' });
      return;
    }

    if (currentTask) {
      await taskContextManager.updateTask({
        ...currentTask.toJSON(),
        title,
        description,
        status,
        priority,
        dueDate,
        noteId,
        subtasks: subtasksList
      });
      showToast({ type: 'success', message: `Task "${title}" updated` });
    } else {
      await taskContextManager.createTask({
        title,
        description,
        status,
        priority,
        dueDate,
        noteId,
        subtasks: subtasksList
      });
      showToast({ type: 'success', message: `Task "${title}" created` });
    }

    close();
  }

  function open(taskToEdit = null) {
    currentTask = taskToEdit;
    populateNotesDropdown(taskToEdit ? taskToEdit.noteId : null);

    const titleElInput = titleInput.querySelector('input');
    const descElInput = descInput.querySelector('input');

    if (taskToEdit) {
      titleEl.textContent = `✏️ Edit Task: ${taskToEdit.title}`;
      titleElInput.value = taskToEdit.title;
      descElInput.value = taskToEdit.description;
      statusSelect.value = taskToEdit.status;
      prioritySelect.value = taskToEdit.priority;
      dateInput.value = taskToEdit.dueDate || '';
      subtasksList = [...taskToEdit.subtasks];
    } else {
      titleEl.textContent = '✅ Create Action Item / Task';
      titleElInput.value = '';
      descElInput.value = '';
      statusSelect.value = 'todo';
      prioritySelect.value = 'medium';
      dateInput.value = '';
      subtasksList = [];
    }

    renderSubtasks();
    backdrop.classList.add('vys-modal-backdrop--open');
    titleElInput.focus();
  }

  function close() {
    backdrop.classList.remove('vys-modal-backdrop--open');
  }

  return { element: backdrop, open, close };
}
