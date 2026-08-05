import { UseCase } from '../UseCase.js';

/**
 * Global Search Business Interactor
 * Executes cross-module search queries scoped to the specified Active Space context.
 */
export class SearchUseCase extends UseCase {
  constructor(searchRepository) {
    super();
    this.searchRepository = searchRepository;
  }

  async execute({ query, spaceId = null, filterTypes = [] }) {
    return this.runSafe(async () => {
      return await this.searchRepository.search({ query, spaceId, filterTypes });
    });
  }
}
