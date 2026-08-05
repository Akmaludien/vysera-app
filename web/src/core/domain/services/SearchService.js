import { SearchResultEntity } from '../entities/SearchResultEntity.js';

/**
 * SearchService Domain Service
 * Orchestrates relevance scoring, ranking, and keyword matching across search results.
 */
export class SearchService {
  /**
   * Matches, scores, and ranks SearchResultEntities against a search query
   * @param {Array<SearchResultEntity>} searchResults
   * @param {string} query
   */
  static searchAndRank(searchResults, query) {
    if (!query || query.trim().length === 0) return [];
    const q = query.toLowerCase().trim();

    const matched = [];

    searchResults.forEach((item) => {
      const titleLower = item.title.toLowerCase();
      const snippetLower = item.snippet.toLowerCase();

      let score = 0;

      if (titleLower === q) {
        score += 3.0; // Exact title match
      } else if (titleLower.includes(q)) {
        score += 2.0; // Title substring match
      }

      if (snippetLower.includes(q)) {
        score += 1.0; // Content/Snippet match
      }

      if (score > 0) {
        matched.push(
          new SearchResultEntity({
            ...item.toJSON(),
            score: Number((score * item.score).toFixed(2))
          })
        );
      }
    });

    // Rank by highest score first, then newest
    matched.sort((a, b) => b.score - a.score || new Date(b.createdAt) - new Date(a.createdAt));
    return matched;
  }

  /**
   * Generates a context snippet with keyword highlight markers
   */
  static generateSnippet(text, query, maxLength = 120) {
    if (!text) return '';
    if (!query) return text.substring(0, maxLength);

    const index = text.toLowerCase().indexOf(query.toLowerCase());
    if (index === -1) return text.substring(0, maxLength);

    const start = Math.max(0, index - 20);
    const end = Math.min(text.length, index + query.length + 80);
    const snippet = text.substring(start, end);

    return (start > 0 ? '...' : '') + snippet + (end < text.length ? '...' : '');
  }
}
