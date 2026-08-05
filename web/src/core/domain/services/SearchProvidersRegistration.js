import { globalSearchIndex } from './SearchIndex.js';
import { SearchResultEntity } from '../entities/SearchResultEntity.js';
import { localStorageSpaceRepository } from '../../data/LocalStorageSpaceRepository.js';
import { localStorageNoteRepository } from '../../data/LocalStorageNoteRepository.js';
import { localStorageFileRepository } from '../../data/LocalStorageFileRepository.js';
import { localStorageTaskRepository } from '../../data/LocalStorageTaskRepository.js';
import { localStorageCalendarRepository } from '../../data/LocalStorageCalendarRepository.js';
import { PreviewService } from './PreviewService.js';

/**
 * Registers Domain Search Providers for Spaces, Notes, Files, Tasks, and Calendar Events into globalSearchIndex.
 */
export function initGlobalSearchProviders() {
  // 1. Register Spaces Search Provider
  globalSearchIndex.registerSearchProvider('space', async (spaceId) => {
    const spaces = await localStorageSpaceRepository.getSpaces();
    return spaces.map(
      (s) =>
        new SearchResultEntity({
          id: `srch_spc_${s.id}`,
          title: `${s.icon} ${s.name}`,
          snippet: s.description || `Category: ${s.category}`,
          type: 'space',
          targetId: s.id,
          spaceId: s.id,
          urlHash: `#/space-detail?id=${s.id}`
        })
    );
  });

  // 2. Register Notes Search Provider
  globalSearchIndex.registerSearchProvider('note', async (spaceId) => {
    const notes = await localStorageNoteRepository.getNotesBySpaceId(spaceId);
    return notes.map(
      (n) =>
        new SearchResultEntity({
          id: `srch_note_${n.id}`,
          title: `📝 ${n.title}`,
          snippet: n.content,
          type: 'note',
          targetId: n.id,
          spaceId: n.spaceId,
          urlHash: `#/notes`
        })
    );
  });

  // 3. Register Files Search Provider
  globalSearchIndex.registerSearchProvider('file', async (spaceId) => {
    const files = await localStorageFileRepository.getFilesBySpaceId(spaceId);
    return files.map(
      (f) =>
        new SearchResultEntity({
          id: `srch_file_${f.id}`,
          title: `${PreviewService.getPreviewMeta(f).icon} ${f.name}`,
          snippet: `Size: ${PreviewService.formatBytes(f.sizeBytes)} • Tags: ${f.tags.join(', ')}`,
          type: 'file',
          targetId: f.id,
          spaceId: f.spaceId,
          urlHash: `#/files`
        })
    );
  });

  // 4. Register Tasks Search Provider (Milestone 4)
  globalSearchIndex.registerSearchProvider('task', async (spaceId) => {
    const tasks = await localStorageTaskRepository.getTasksBySpaceId(spaceId);
    return tasks.map(
      (t) =>
        new SearchResultEntity({
          id: `srch_task_${t.id}`,
          title: `✅ ${t.title}`,
          snippet: `Status: ${t.status.toUpperCase()} • Priority: ${t.priority.toUpperCase()} • ${t.description}`,
          type: 'task',
          targetId: t.id,
          spaceId: t.spaceId,
          urlHash: `#/tasks`
        })
    );
  });

  // 5. Register Calendar Events Search Provider (Milestone 5)
  globalSearchIndex.registerSearchProvider('calendar', async (spaceId) => {
    const events = await localStorageCalendarRepository.getEventsBySpaceId(spaceId);
    return events.map(
      (e) =>
        new SearchResultEntity({
          id: `srch_cal_${e.id}`,
          title: `📅 ${e.title}`,
          snippet: `Time: ${e.startTime.replace('T', ' ').substring(0, 16)} • ${e.location} • ${e.description}`,
          type: 'calendar',
          targetId: e.id,
          spaceId: e.spaceId,
          urlHash: `#/calendar`
        })
    );
  });
}
