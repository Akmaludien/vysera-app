import {
  createCard,
  createButton,
  createBadge,
  createInput,
  createTaskModal,
  showToast,
  showConfirmModal,
  createEmptyState
} from '@/design_system/index.js';
import {
  taskContextManager,
  spaceContextManager,
  noteContextManager
} from '@/core/index.js';

export function renderTasksView(container) {
  container.innerHTML = '';

  const taskModal = createTaskModal();
  document.body.appendChild(taskModal.element);

  const wrapper = document.createElement('div');
  wrapper.style.display = 'flex';
  wrapper.style.flexDirection = 'column';
  wrapper.style.gap = '20px';

  // State
  let viewMode = 'kanban'; // 'kanban' | 'list'
  let searchQuery = '';
  let selectedFilter = 'all';

  // --- TOP CONTROL BAR ---
  const controlCard = createCard({
    content: (() => {
      const box = document.createElement('div');
      box.style.display = 'flex';
      box.style.flexDirection = 'column';
      box.style.gap = '16px';

      // Context Info Header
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

      const viewToggleBtn = createButton({
        label: viewMode === 'kanban' ? 'View: List 📋' : 'View: Kanban 📊',
        variant: 'secondary',
        size: 'sm',
        onClick: () => {
          viewMode = viewMode === 'kanban' ? 'list' : 'kanban';
          renderTasks();
        }
      });

      const newBtn = createButton({
        label: 'New Task',
        icon: '✨',
        variant: 'primary',
        size: 'sm',
        onClick: () => taskModal.open(null)
      });

      actionsGroup.appendChild(viewToggleBtn);
      actionsGroup.appendChild(newBtn);
      headerRow.appendChild(actionsGroup);
      box.appendChild(headerRow);

      // Filters & Search Row
      const filterRow = document.createElement('div');
      filterRow.style.display = 'flex';
      filterRow.style.gap = '12px';
      filterRow.style.flexWrap = 'wrap';
      filterRow.style.alignItems = 'center';

      const searchInput = createInput({
        placeholder: 'Search tasks by title or label...',
        iconLeading: '🔍',
        onChange: (val) => {
          searchQuery = val.toLowerCase().trim();
          renderTasks();
        }
      });
      searchInput.style.flex = '1';
      searchInput.style.minWidth = '220px';

      // Status Filter Chips
      const filterChips = document.createElement('div');
      filterChips.className = 'vys-type-selector';

      const filters = [
        { id: 'all', label: 'All Tasks' },
        { id: 'todo', label: '📋 To Do' },
        { id: 'in_progress', label: '⏳ In Progress' },
        { id: 'completed', label: '✅ Completed' }
      ];

      filters.forEach((f) => {
        const btn = document.createElement('button');
        btn.className = `vys-type-chip${f.id === selectedFilter ? ' vys-type-chip--active' : ''}`;
        btn.textContent = f.label;
        btn.addEventListener('click', () => {
          selectedFilter = f.id;
          filterChips.querySelectorAll('.vys-type-chip').forEach((c) => c.classList.remove('vys-type-chip--active'));
          btn.classList.add('vys-type-chip--active');
          renderTasks();
        });
        filterChips.appendChild(btn);
      });

      filterRow.appendChild(searchInput);
      filterRow.appendChild(filterChips);
      box.appendChild(filterRow);

      return box;
    })()
  });

  wrapper.appendChild(controlCard);

  // --- TASKS CONTENT DISPLAY (KANBAN OR LIST) ---
  const contentArea = document.createElement('div');
  wrapper.appendChild(contentArea);
  container.appendChild(wrapper);

  // Subscribe to TaskContextManager & SpaceContextManager
  const unsubscribeTasks = taskContextManager.subscribe(() => {
    renderTasks();
  });

  const unsubscribeSpaces = spaceContextManager.subscribe(() => {
    renderTasks();
  });

  function renderTasks() {
    contentArea.innerHTML = '';
    let tasks = [...taskContextManager.tasks];

    // Filter Search
    if (searchQuery) {
      tasks = tasks.filter(
        (t) =>
          t.title.toLowerCase().includes(searchQuery) ||
          t.description.toLowerCase().includes(searchQuery) ||
          t.labels.some((l) => l.toLowerCase().includes(searchQuery))
      );
    }

    // Filter Status Chip
    if (selectedFilter !== 'all') {
      tasks = tasks.filter((t) => t.status === selectedFilter);
    }

    if (tasks.length === 0) {
      contentArea.appendChild(
        createEmptyState({
          icon: '✅',
          title: 'No Tasks Found',
          description: 'No action items match your selected filter or active space.',
          ctaLabel: 'Create Task',
          onCta: () => taskModal.open(null)
        })
      );
      return;
    }

    if (viewMode === 'kanban') {
      renderKanbanView(tasks);
    } else {
      renderListView(tasks);
    }
  }

  function renderKanbanView(tasksList) {
    const kanbanGrid = document.createElement('div');
    kanbanGrid.className = 'vys-kanban-board';

    const columns = [
      { id: 'todo', title: '📋 To Do', color: 'var(--color-muted)' },
      { id: 'in_progress', title: '⏳ In Progress', color: 'var(--color-accent-amber)' },
      { id: 'completed', title: '✅ Completed', color: 'var(--color-accent-emerald)' }
    ];

    columns.forEach((col) => {
      const columnEl = document.createElement('div');
      columnEl.className = 'vys-kanban-col';

      const colHeader = document.createElement('div');
      colHeader.className = 'vys-kanban-col__header';
      const colTasks = tasksList.filter((t) => t.status === col.id);

      colHeader.innerHTML = `
        <span class="vys-kanban-col__title">${col.title}</span>
        <span class="vys-badge vys-badge--muted">${colTasks.length}</span>
      `;
      columnEl.appendChild(colHeader);

      const cardsContainer = document.createElement('div');
      cardsContainer.className = 'vys-kanban-col__cards';

      colTasks.forEach((task) => {
        cardsContainer.appendChild(createTaskCardElement(task));
      });

      columnEl.appendChild(cardsContainer);
      kanbanGrid.appendChild(columnEl);
    });

    contentArea.appendChild(kanbanGrid);
  }

  function renderListView(tasksList) {
    const listContainer = document.createElement('div');
    listContainer.style.display = 'flex';
    listContainer.style.flexDirection = 'column';
    listContainer.style.gap = '12px';

    tasksList.forEach((task) => {
      listContainer.appendChild(createTaskCardElement(task));
    });

    contentArea.appendChild(listContainer);
  }

  function createTaskCardElement(task) {
    const card = document.createElement('div');
    card.className = `vys-task-card vys-task-card--${task.priority}`;

    // Title Row with Status Checkbox
    const titleRow = document.createElement('div');
    titleRow.className = 'vys-task-card__title-row';

    const checkbox = document.createElement('input');
    checkbox.type = 'checkbox';
    checkbox.className = 'vys-task-card__checkbox';
    checkbox.checked = task.status === 'completed';
    checkbox.addEventListener('change', async () => {
      await taskContextManager.toggleTaskStatus(task.id);
      showToast({ type: 'info', message: task.status === 'completed' ? 'Task marked incomplete' : 'Task completed! 🎉' });
    });

    const titleText = document.createElement('span');
    titleText.className = `vys-task-card__title${task.status === 'completed' ? ' vys-task-card__title--completed' : ''}`;
    titleText.textContent = task.title;

    titleRow.appendChild(checkbox);
    titleRow.appendChild(titleText);
    card.appendChild(titleRow);

    if (task.description) {
      const desc = document.createElement('p');
      desc.className = 'text-body-md text-muted';
      desc.style.fontSize = '14px';
      desc.textContent = task.description;
      card.appendChild(desc);
    }

    // Subtasks Checklist (Interactive)
    if (task.subtasks && task.subtasks.length > 0) {
      const subtasksBox = document.createElement('div');
      subtasksBox.style.display = 'flex';
      subtasksBox.style.flexDirection = 'column';
      subtasksBox.style.gap = '4px';
      subtasksBox.style.marginTop = '4px';

      const progressLabel = document.createElement('span');
      progressLabel.className = 'text-label-sm text-muted';
      progressLabel.textContent = `Subtasks: ${task.subtaskProgressLabel}`;
      subtasksBox.appendChild(progressLabel);

      task.subtasks.forEach((st) => {
        const stItem = document.createElement('label');
        stItem.style.display = 'flex';
        stItem.style.alignItems = 'center';
        stItem.style.gap = '6px';
        stItem.style.fontSize = '13px';
        stItem.style.cursor = 'pointer';

        stItem.innerHTML = `
          <input type="checkbox" ${st.completed ? 'checked' : ''}>
          <span style="${st.completed ? 'text-decoration:line-through;color:var(--color-muted);' : ''}">${st.title}</span>
        `;

        stItem.querySelector('input').addEventListener('change', async () => {
          await taskContextManager.toggleSubtask(task.id, st.id);
        });

        subtasksBox.appendChild(stItem);
      });
      card.appendChild(subtasksBox);
    }

    // Metadata Badges Row
    const metaRow = document.createElement('div');
    metaRow.style.display = 'flex';
    metaRow.style.gap = '6px';
    metaRow.style.flexWrap = 'wrap';
    metaRow.style.marginTop = '6px';

    // Priority Badge
    const priorityVariantMap = {
      urgent: 'rose',
      high: 'amber',
      medium: 'primary',
      low: 'muted'
    };
    metaRow.appendChild(
      createBadge({
        label: task.priority === 'urgent' ? '🔴 URGENT' : task.priority.toUpperCase(),
        variant: priorityVariantMap[task.priority] || 'primary'
      })
    );

    // Due Date Badge
    if (task.dueDate) {
      metaRow.appendChild(
        createBadge({
          label: `📅 ${task.dueDate}`,
          variant: 'teal'
        })
      );
    }

    // Linked Note Badge
    if (task.noteId) {
      const linkedNote = noteContextManager.notes.find((n) => n.id === task.noteId);
      metaRow.appendChild(
        createBadge({
          label: `📝 ${linkedNote ? linkedNote.title : 'Linked Note'}`,
          variant: 'primary'
        })
      );
    }

    card.appendChild(metaRow);

    // Card Actions Footer
    const footer = document.createElement('div');
    footer.style.display = 'flex';
    footer.style.justifyContent = 'flex-end';
    footer.style.gap = '6px';
    footer.style.marginTop = '4px';

    footer.appendChild(
      createButton({
        label: 'Edit',
        variant: 'outline',
        size: 'sm',
        onClick: (e) => {
          e.stopPropagation();
          taskModal.open(task);
        }
      })
    );

    footer.appendChild(
      createButton({
        label: 'Delete',
        variant: 'ghost',
        size: 'sm',
        onClick: (e) => {
          e.stopPropagation();
          showConfirmModal({
            title: 'Delete Task',
            message: `Are you sure you want to delete task "${task.title}"?`,
            confirmLabel: 'Delete Task',
            onConfirm: async () => {
              await taskContextManager.deleteTask(task.id);
              showToast({ type: 'success', message: 'Task deleted successfully' });
            }
          });
        }
      })
    );

    card.appendChild(footer);
    return card;
  }

  // Initialize Data
  taskContextManager.init();
  noteContextManager.init();

  return {
    unsubscribe: () => {
      unsubscribeTasks();
      unsubscribeSpaces();
    }
  };
}
