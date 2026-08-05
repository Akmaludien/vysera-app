import {
  localStorageNoteRepository,
  GetNotesUseCase,
  CreateNoteUseCase,
  UpdateNoteUseCase,
  DeleteNoteUseCase,
  spaceContextManager
} from '../index.js';

export class NoteContextManager {
  constructor() {
    this.repo = localStorageNoteRepository;
    this.getNotesUseCase = new GetNotesUseCase(this.repo);
    this.createNoteUseCase = new CreateNoteUseCase(this.repo);
    this.updateNoteUseCase = new UpdateNoteUseCase(this.repo);
    this.deleteNoteUseCase = new DeleteNoteUseCase(this.repo);

    this.notes = [];
    this.activeNote = null;
    this.listeners = new Set();
  }

  async init() {
    spaceContextManager.subscribe(() => {
      this.refresh();
    });
    await this.refresh();
  }

  async refresh() {
    const activeSpace = spaceContextManager.activeSpace;
    const spaceId = activeSpace ? activeSpace.id : null;

    const res = await this.getNotesUseCase.execute(spaceId);
    if (res.isSuccess) {
      this.notes = res.value;
    } else {
      this.notes = [];
    }

    if (this.notes.length > 0) {
      if (!this.activeNote || !this.notes.some((n) => n.id === this.activeNote.id)) {
        this.activeNote = this.notes[0];
      }
    } else {
      this.activeNote = null;
    }

    this.notify();
  }

  setActiveNote(noteId) {
    const target = this.notes.find((n) => n.id === noteId);
    if (target) {
      this.activeNote = target;
      this.notify();
    }
  }

  async createNote(data) {
    const activeSpace = spaceContextManager.activeSpace;
    const spaceId = activeSpace ? activeSpace.id : null;
    const res = await this.createNoteUseCase.execute({ ...data, spaceId });

    if (res.isSuccess) {
      await this.refresh();
      this.setActiveNote(res.value.id);
    }
    return res;
  }

  async updateNote(data) {
    const res = await this.updateNoteUseCase.execute(data);
    if (res.isSuccess) {
      await this.refresh();
      this.setActiveNote(res.value.id);
    }
    return res;
  }

  async deleteNote(id) {
    const res = await this.deleteNoteUseCase.execute(id);
    if (res.isSuccess) {
      await this.refresh();
    }
    return res;
  }

  subscribe(listener) {
    this.listeners.add(listener);
    listener({ activeNote: this.activeNote, notes: this.notes });
    return () => this.listeners.delete(listener);
  }

  notify() {
    const state = { activeNote: this.activeNote, notes: this.notes };
    this.listeners.forEach((fn) => fn(state));
  }
}

export const noteContextManager = new NoteContextManager();
