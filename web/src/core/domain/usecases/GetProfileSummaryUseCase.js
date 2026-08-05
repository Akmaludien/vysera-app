import { UseCase } from '../UseCase.js';
import { localStorageProfileRepository } from '../../data/LocalStorageProfileRepository.js';
import { localStorageProductivityRepository } from '../../data/LocalStorageProductivityRepository.js';
import { localStorageSpaceRepository } from '../../data/LocalStorageSpaceRepository.js';
import { localStorageActivityRepository } from '../../data/LocalStorageActivityRepository.js';
import { spaceContextManager } from '../../state/SpaceContextManager.js';
import { GetProductivitySummaryUseCase } from './GetProductivitySummaryUseCase.js';
import { GetTimelineUseCase } from './GetTimelineUseCase.js';

/**
 * GetProfileSummary Business Interactor
 * Aggregates user profile, active space, productivity summary, and workspace identity statistics.
 */
export class GetProfileSummaryUseCase extends UseCase {
  constructor(
    profileRepo = localStorageProfileRepository,
    prodRepo = localStorageProductivityRepository,
    spaceRepo = localStorageSpaceRepository,
    actRepo = localStorageActivityRepository
  ) {
    super();
    this.profileRepo = profileRepo;
    this.spaceRepo = spaceRepo;
    this.prodUseCase = new GetProductivitySummaryUseCase(prodRepo);
    this.actUseCase = new GetTimelineUseCase(actRepo);
  }

  async execute() {
    return this.runSafe(async () => {
      const activeSpace = spaceContextManager.activeSpace;
      const spaceId = activeSpace ? activeSpace.id : null;

      const [profile, spaces, prodRes, actRes] = await Promise.all([
        this.profileRepo.getProfile(),
        this.spaceRepo.getSpaces(),
        this.prodUseCase.execute(spaceId),
        this.actUseCase.execute({ spaceId, limit: 3 })
      ]);

      const productivity = prodRes.isSuccess ? prodRes.value : {};
      const recentActivities = actRes.isSuccess ? actRes.value : [];

      return {
        profile,
        activeSpace: activeSpace ? { id: activeSpace.id, name: activeSpace.name, icon: activeSpace.icon, category: activeSpace.category } : null,
        totalSpacesCount: spaces.length,
        productivity,
        recentActivities,
        aiUsage: {
          promptsCount: 12,
          toolsExecutedCount: 8,
          activeModel: 'Vysera AI Intelligence Engine v1.0'
        },
        timestamp: new Date().toISOString()
      };
    });
  }
}
