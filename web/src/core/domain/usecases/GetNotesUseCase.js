import { UseCase } from '../UseCase.js';

export class GetNotesUseCase extends UseCase {
  constructor(noteRepository) {
    super();
    this.noteRepository = noteRepository;
  }

  async execute(spaceId) {
    return this.runSafe(async () => {
      return await this.noteRepository.getNotesBySpaceId(spaceId);
    });
  }
}
