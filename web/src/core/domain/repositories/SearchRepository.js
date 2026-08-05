import { Repository } from '../Repository.js';

/**
 * SearchRepository Abstract Interface
 * Framework Agnostic contract for cross-module search querying.
 */
export class SearchRepository extends Repository {
  async search({ query, spaceId = null, filterTypes = [] }) {
    throw new Error('SearchRepository.search() not implemented');
  }
}
