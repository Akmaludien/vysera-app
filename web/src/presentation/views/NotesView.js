import {
  createCard,
  createButton,
  createBadge,
  createInput,
  showToast,
  showConfirmModal,
  createEmptyState
} from '@/design_system/index.js';
import {
  noteContextManager,
  spaceContextManager,
  GetFilesUseCase,
  localStorageFileRepository,
  AttachmentEntity,
  PreviewService
} from '@/core/index.js';

export function renderNotesView(container) {
  container.innerHTML = '';

  const getFilesUseCase = new GetFilesUseCase(localStorageFileRepository);

  const wrapper = document.createElement('div');
  wrapper.className = 'vys-notes-container';

  // --- LEFT SIDEBAR: NOTES LIST ---
  const sidebar = document.createElement('div');
  sidebar.className = 'vys-notes-sidebar';

  // Sidebar Header
  const headerCard = createCard({
    content: (() => {
      const box = document.createElement('div');
      box.style.display = 'flex';
      box.style.flexDirection = 'column';
      box.style.gap = '12px';

      const contextInfo = document.createElement('div');
      const activeSpc = spaceContextManager.activeSpace;
      contextInfo.innerHTML = `
        <span class="text-label-sm text-muted">Active Space:</span>
        <h3 class="text-headline-lg" style="font-size: 16px;">${activeSpc ? activeSpc.icon + ' ' + activeSpc.name : 'All Spaces'}</h3>
      `;
      box.appendChild(contextInfo);

      const searchInput = createInput({
        placeholder: 'Filter notes...',
        iconLeading: '🔍',
        onChange: (val) => {
          searchQuery = val.toLowerCase().trim();
          renderNotesList();
        }
      });
      box.appendChild(searchInput);

      const newBtn = createButton({
        label: 'New Note',
        icon: '📝',
        variant: 'primary',
        size: 'sm',
        onClick: handleNewNote
      });
      box.appendChild(newBtn);

      return box;
    })()
  });
  sidebar.appendChild(headerCard);

  const notesListBox = document.createElement('div');
  notesListBox.className = 'vys-notes-list';
  sidebar.appendChild(notesListBox);
  wrapper.appendChild(sidebar);

  // --- RIGHT COLUMN: NOTE EDITOR ---
  const editorArea = document.createElement('div');
  editorArea.className = 'vys-note-editor';
  wrapper.appendChild(editorArea);

  container.appendChild(wrapper);

  // Filter State
  let searchQuery = '';
  let availableSpaceFiles = [];

  // Subscribe to NoteContextManager state
  const unsubscribeNotes = noteContextManager.subscribe(() => {
    renderNotesList();
    renderEditor();
  });

  // Subscribe to SpaceContextManager state
  const unsubscribeSpaces = spaceContextManager.subscribe(async ({ activeSpace }) => {
    if (activeSpace) {
      const filesRes = await getFilesUseCase.execute(activeSpace.id);
      if (filesRes.isSuccess) {
        availableSpaceFiles = filesRes.value;
      }
    }
  });

  async function handleNewNote() {
    await noteContextManager.createNote({
      title: 'Untitled Note',
      content: '',
      tags: [],
      isPinned: false
    });
    showToast({ type: 'success', message: 'New note created' });
  }

  function renderNotesList() {
    notesListBox.innerHTML = '';
    let list = [...noteContextManager.notes];

    if (searchQuery) {
      list = list.filter(
        (n) =>
          n.title.toLowerCase().includes(searchQuery) ||
          n.content.toLowerCase().includes(searchQuery) ||
          n.tags.some((t) => t.toLowerCase().includes(searchQuery))
      );
    }

    // Sort: Pinned first, then newest
    list.sort((a, b) => (b.isPinned ? 1 : 0) - (a.isPinned ? 1 : 0) || new Date(b.createdAt) - new Date(a.createdAt));

    if (list.length === 0) {
      const empty = createEmptyState({
        icon: '📝',
        title: 'No Notes Found',
        description: 'No notes match your active space or search filter.',
        ctaLabel: 'Create Note',
        onCta: handleNewNote
      });
      notesListBox.appendChild(empty);
      return;
    }

    list.forEach((note) => {
      const isSelected = noteContextManager.activeNote && noteContextManager.activeNote.id === note.id;

      const card = document.createElement('div');
      card.className = `vys-note-card${isSelected ? ' vys-note-card--active' : ''}`;

      card.innerHTML = `
        <div class="vys-note-card__header">
          <span class="vys-note-card__title">${note.isPinned ? '📌 ' : ''}${note.title}</span>
        </div>
        <div class="vys-note-card__snippet">${note.content || 'Kosong...'}</div>
      `;

      card.addEventListener('click', () => {
        noteContextManager.setActiveNote(note.id);
      });

      notesListBox.appendChild(card);
    });
  }

  async function renderEditor() {
    editorArea.innerHTML = '';
    const note = noteContextManager.activeNote;

    if (!note) {
      const empty = createEmptyState({
        icon: '📄',
        title: 'No Note Selected',
        description: 'Select a note from the list or create a new one to begin editing.'
      });
      editorArea.appendChild(empty);
      return;
    }

    // Editor Header Actions
    const topBar = document.createElement('div');
    topBar.style.display = 'flex';
    topBar.style.justifyContent = 'space-between';
    topBar.style.alignItems = 'center';

    const pinBtn = createButton({
      label: note.isPinned ? 'Pinned 📌' : 'Pin Note',
      variant: note.isPinned ? 'secondary' : 'outline',
      size: 'sm',
      onClick: async () => {
        await noteContextManager.updateNote({
          ...note.toJSON(),
          isPinned: !note.isPinned
        });
        showToast({ type: 'info', message: note.isPinned ? 'Note unpinned' : 'Note pinned to top' });
      }
    });

    const rightActions = document.createElement('div');
    rightActions.style.display = 'flex';
    rightActions.style.gap = '8px';

    const saveBtn = createButton({
      label: 'Save Changes',
      variant: 'primary',
      size: 'sm',
      onClick: handleSave
    });

    const deleteBtn = createButton({
      label: 'Delete',
      variant: 'ghost',
      size: 'sm',
      onClick: () => {
        showConfirmModal({
          title: 'Delete Note',
          message: `Are you sure you want to delete note "${note.title}"?`,
          confirmLabel: 'Delete Note',
          onConfirm: async () => {
            await noteContextManager.deleteNote(note.id);
            showToast({ type: 'success', message: 'Note deleted successfully' });
          }
        });
      }
    });

    rightActions.appendChild(deleteBtn);
    rightActions.appendChild(saveBtn);

    topBar.appendChild(pinBtn);
    topBar.appendChild(rightActions);
    editorArea.appendChild(topBar);

    // Title Input
    const titleInput = document.createElement('input');
    titleInput.className = 'vys-note-editor__title-input';
    titleInput.value = note.title;
    titleInput.placeholder = 'Note Title...';
    editorArea.appendChild(titleInput);

    // Attachments Section
    const attachmentsBox = document.createElement('div');
    attachmentsBox.className = 'vys-attachments-box';

    const existingAtts = await localStorageFileRepository.getAttachmentsByTarget(note.id, 'note');
    const attachedFileIds = new Set(existingAtts.map((a) => a.fileId));

    attachmentsBox.innerHTML = `
      <div style="display: flex; justify-content: space-between; align-items: center;">
        <span class="text-label-sm"><strong>📎 Related Attachments (${attachedFileIds.size})</strong></span>
        <span class="text-label-sm text-muted">Relasi via AttachmentEntity</span>
      </div>
    `;

    const attList = document.createElement('div');
    attList.style.display = 'flex';
    attList.style.gap = '6px';
    attList.style.flexWrap = 'wrap';

    if (availableSpaceFiles.length > 0) {
      availableSpaceFiles.forEach((file) => {
        const isAttached = attachedFileIds.has(file.id);
        const meta = PreviewService.getPreviewMeta(file);

        const chip = document.createElement('button');
        chip.className = `vys-type-chip${isAttached ? ' vys-type-chip--active' : ''}`;
        chip.innerHTML = `${meta.icon} ${file.name} ${isAttached ? '✓' : '+'}`;

        chip.addEventListener('click', async () => {
          if (!isAttached) {
            await localStorageFileRepository.addAttachment(
              new AttachmentEntity({
                fileId: file.id,
                targetType: 'note',
                targetId: note.id,
                spaceId: note.spaceId
              })
            );
            showToast({ type: 'success', message: `Attached "${file.name}" to note` });
          } else {
            const attToRemove = existingAtts.find((a) => a.fileId === file.id);
            if (attToRemove) {
              await localStorageFileRepository.removeAttachment(attToRemove.id);
              showToast({ type: 'info', message: `Removed "${file.name}" attachment` });
            }
          }
          renderEditor();
        });

        attList.appendChild(chip);
      });
    } else {
      attList.innerHTML = `<span class="text-label-sm text-muted">No files uploaded in active space yet.</span>`;
    }

    attachmentsBox.appendChild(attList);
    editorArea.appendChild(attachmentsBox);

    // Body Content Textarea
    const bodyTextarea = document.createElement('textarea');
    bodyTextarea.className = 'vys-note-editor__body-textarea';
    bodyTextarea.value = note.content;
    bodyTextarea.placeholder = 'Start writing note content (supports Markdown format)...';
    editorArea.appendChild(bodyTextarea);

    async function handleSave() {
      await noteContextManager.updateNote({
        ...note.toJSON(),
        title: titleInput.value.trim() || 'Untitled Note',
        content: bodyTextarea.value
      });
      showToast({ type: 'success', message: 'Note changes saved' });
    }
  }

  // Initialize data
  noteContextManager.init();

  return {
    unsubscribe: () => {
      unsubscribeNotes();
      unsubscribeSpaces();
    }
  };
}
