/**
 * SearchIndex Registry & Memory Indexer
 * Modular registry allowing any domain module (Spaces, Notes, Files, Tasks, Calendar)
 * to register its search data provider without coupling to other modules.
 */
export class SearchIndex {
  constructor() {
    this.providers = new Map(); // Map<typeString, async () => SearchResultEntity[]>
  }

  /**
   * Registers a domain search provider for a specific module type
   * @param {string} type - e.g. 'space', 'note', 'file', 'task', 'calendar'
   * @param {Function} providerFn - async (spaceId) => SearchResultEntity[]
   */
  registerSearchProvider(type, providerFn) {
    if (!type || typeof providerFn !== 'function') {
      throw new Error('SearchIndex.registerSearchProvider requires a valid type and providerFn.');
    }
    this.providers.set(type, providerFn);
  }

  /**
   * Unregisters a module search provider
   */
  unregisterSearchProvider(type) {
    this.providers.delete(type);
  }

  /**
   * Aggregates search index results across all registered module providers for a space context
   * @param {string|null} spaceId
   * @param {Array<string>} filterTypes - optional types filter (e.g. ['note', 'file'])
   */
  async indexAll(spaceId = null, filterTypes = []) {
    const results = [];
    const activeTypes = filterTypes.length > 0
      ? Array.from(this.providers.keys()).filter((t) => filterTypes.includes(t))
      : Array.from(this.providers.keys());

    for (const type of activeTypes) {
      const provider = this.providers.get(type);
      if (provider) {
        try {
          const items = await provider(spaceId);
          if (Array.isArray(items)) {
            results.push(...items);
          }
        } catch (err) {
          console.error(`SearchIndex error fetching from provider "${type}":`, err);
        }
      }
    }
    return results;
  }
}

export const globalSearchIndex = new SearchIndex();
