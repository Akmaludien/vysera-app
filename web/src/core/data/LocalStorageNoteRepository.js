import { NoteRepository } from '../domain/repositories/NoteRepository.js';
import { NoteEntity } from '../domain/entities/NoteEntity.js';

export class LocalStorageNoteRepository extends NoteRepository {
  static STORAGE_KEY = 'vysera_notes_v1';

  static DEFAULT_NOTES = [
    {
      id: 'note_q4_arch',
      title: 'Vysera Web & Flutter Hybrid Architecture Blueprint',
      content: `# Vysera Hybrid Architecture Guidelines\n\n1. **Core Domain Isolation**: All entities and interactors MUST live in \`src/core/\` without DOM bindings.\n2. **State Management**: Use reactive state managers (\`SpaceContextManager\`, \`NoteContextManager\`) to broadcast state changes.\n3. **Visual Tokens**: Only use Design System v1.0 tokens defined in \`tokens.css\`.`,
      spaceId: 'spc_q4_strategy',
      tags: ['architecture', 'flutter', 'v1.0'],
      isPinned: true,
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString()
    },
    {
      id: 'note_clean_arch',
      title: 'Clean Architecture Layer Contracts',
      content: `Use Cases are responsible for executing specific business operations. Repositories abstract storage mechanisms. Data Sources interact with LocalStorage or Remote APIs.`,
      spaceId: 'spc_q4_strategy',
      tags: ['clean-architecture', 'domain'],
      isPinned: false,
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString()
    },
    {
      id: 'note_habits_journal',
      title: 'Daily Productivity Rituals & Focus Blocks',
      content: `Morning Routine:\n- 10 min Mindful Planning in Today Dashboard\n- 2 Focus Blocks (90 min each)\n- Evening Review & Quick Capture sweep`,
      spaceId: 'spc_personal_life',
      tags: ['habits', 'focus'],
      isPinned: true,
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString()
    }
  ];

  async getNotesBySpaceId(spaceId) {
    const list = await this._getAllNotes();
    if (!spaceId) return list;
    return list.filter((n) => n.spaceId === spaceId);
  }

  async getNoteById(id) {
    const list = await this._getAllNotes();
    return list.find((n) => n.id === id) || null;
  }

  async createNote(noteEntity) {
    const list = await this._getAllNotes();
    list.unshift(noteEntity);
    this._saveList(list);
    return noteEntity;
  }

  async updateNote(noteEntity) {
    const list = await this._getAllNotes();
    const index = list.findIndex((n) => n.id === noteEntity.id);
    if (index !== -1) {
      list[index] = noteEntity;
      this._saveList(list);
    }
    return noteEntity;
  }

  async deleteNote(id) {
    let list = await this._getAllNotes();
    list = list.filter((n) => n.id !== id);
    this._saveList(list);
    return true;
  }

  async _getAllNotes() {
    try {
      const raw = localStorage.getItem(LocalStorageNoteRepository.STORAGE_KEY);
      if (!raw) {
        const defaults = LocalStorageNoteRepository.DEFAULT_NOTES.map((n) => new NoteEntity(n));
        this._saveList(defaults);
        return defaults;
      }
      const list = JSON.parse(raw);
      return list.map((item) => new NoteEntity(item));
    } catch (err) {
      console.error('Failed to read notes from localStorage:', err);
      return [];
    }
  }

  _saveList(list) {
    try {
      const serialized = JSON.stringify(list.map((n) => n.toJSON()));
      localStorage.setItem(LocalStorageNoteRepository.STORAGE_KEY, serialized);
    } catch (err) {
      console.error('Failed to write notes to localStorage:', err);
    }
  }
}

export const localStorageNoteRepository = new LocalStorageNoteRepository();
