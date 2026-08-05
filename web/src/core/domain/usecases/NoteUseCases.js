import { UseCase } from '../UseCase.js';
import { NoteEntity } from '../entities/NoteEntity.js';

export class CreateNoteUseCase extends UseCase {
  constructor(noteRepository) {
    super();
    this.noteRepository = noteRepository;
  }

  async execute({ title, content, spaceId, tags, isPinned }) {
    return this.runSafe(async () => {
      if (!spaceId) throw new Error('Cannot create Note without an Active Space ID context.');
      const note = new NoteEntity({ title, content, spaceId, tags, isPinned });
      return await this.noteRepository.createNote(note);
    });
  }
}

export class UpdateNoteUseCase extends UseCase {
  constructor(noteRepository) {
    super();
    this.noteRepository = noteRepository;
  }

  async execute(noteData) {
    return this.runSafe(async () => {
      const note = new NoteEntity(noteData);
      return await this.noteRepository.updateNote(note);
    });
  }
}

export class DeleteNoteUseCase extends UseCase {
  constructor(noteRepository) {
    super();
    this.noteRepository = noteRepository;
  }

  async execute(id) {
    return this.runSafe(async () => {
      return await this.noteRepository.deleteNote(id);
    });
  }
}
