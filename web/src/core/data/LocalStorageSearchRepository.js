import { SearchRepository } from '../domain/repositories/SearchRepository.js';
import { globalSearchIndex } from '../domain/services/SearchIndex.js';
import { SearchService } from '../domain/services/SearchService.js';

export class LocalStorageSearchRepository extends SearchRepository {
  constructor(searchIndex = globalSearchIndex) {
    super();
    this.searchIndex = searchIndex;
  }

  async search({ query, spaceId = null, filterTypes = [] }) {
    if (!query || query.trim().length === 0) return [];
    
    // 1. Gather all search results from registered SearchIndex providers
    const allIndexedItems = await this.searchIndex.indexAll(spaceId, filterTypes);

    // 2. Score, rank, and generate snippets via SearchService
    return SearchService.searchAndRank(allIndexedItems, query);
  }
}

export const localStorageSearchRepository = new LocalStorageSearchRepository();
