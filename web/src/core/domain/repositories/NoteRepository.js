import { Repository } from '../Repository.js';

/**
 * Note Repository Abstract Interface
 */
export class NoteRepository extends Repository {
  async getNotesBySpaceId(spaceId) {
    throw new Error('NoteRepository.getNotesBySpaceId() not implemented');
  }

  async getNoteById(id) {
    throw new Error('NoteRepository.getNoteById() not implemented');
  }

  async createNote(noteEntity) {
    throw new Error('NoteRepository.createNote() not implemented');
  }

  async updateNote(noteEntity) {
    throw new Error('NoteRepository.updateNote() not implemented');
  }

  async deleteNote(id) {
    throw new Error('NoteRepository.deleteNote() not implemented');
  }
}
