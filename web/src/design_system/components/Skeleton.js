/**
 * Skeleton Loader Primitives Generator
 */
export function createSkeletonCard({ count = 1, lines = 3 } = {}) {
  const container = document.createElement('div');
  container.style.display = 'flex';
  container.style.flexDirection = 'column';
  container.style.gap = '16px';
  container.style.width = '100%';

  for (let i = 0; i < count; i++) {
    const card = document.createElement('div');
    card.className = 'vys-skeleton-card';

    const title = document.createElement('div');
    title.className = 'vys-skeleton vys-skeleton-title';
    card.appendChild(title);

    for (let j = 0; j < lines; j++) {
      const line = document.createElement('div');
      line.className = 'vys-skeleton vys-skeleton-text';
      if (j === lines - 1) {
        line.style.width = '40%';
      }
      card.appendChild(line);
    }

    container.appendChild(card);
  }

  return container;
}
