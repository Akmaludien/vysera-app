/**
 * Card & BentoCard Component Primitive
 */
export function createCard({
  title = '',
  subtitle = '',
  content = null, // string or HTMLElement or Array<HTMLElement>
  footer = null,
  isBento = false,
  isGlass = false,
  interactive = false,
  onClick = null,
  className = ''
} = {}) {
  const card = document.createElement('div');
  const classes = ['vys-card'];
  
  if (isBento) classes.push('vys-card--bento');
  if (isGlass) classes.push('vys-card--glass');
  if (interactive) classes.push('vys-card--interactive');
  if (className) classes.push(className);

  card.className = classes.join(' ');

  if (title || subtitle) {
    const headerEl = document.createElement('div');
    headerEl.className = 'vys-card__header';
    
    const textGroup = document.createElement('div');
    if (title) {
      const titleEl = document.createElement('h3');
      titleEl.className = 'vys-card__title';
      titleEl.textContent = title;
      textGroup.appendChild(titleEl);
    }
    if (subtitle) {
      const subEl = document.createElement('p');
      subEl.className = 'vys-card__subtitle';
      subEl.textContent = subtitle;
      textGroup.appendChild(subEl);
    }
    headerEl.appendChild(textGroup);
    card.appendChild(headerEl);
  }

  if (content) {
    const bodyEl = document.createElement('div');
    bodyEl.className = 'vys-card__body';
    if (typeof content === 'string') {
      bodyEl.innerHTML = content;
    } else if (Array.isArray(content)) {
      content.forEach(el => bodyEl.appendChild(el));
    } else if (content instanceof HTMLElement) {
      bodyEl.appendChild(content);
    }
    card.appendChild(bodyEl);
  }

  if (footer) {
    const footerEl = document.createElement('div');
    footerEl.className = 'vys-card__footer';
    if (typeof footer === 'string') {
      footerEl.innerHTML = footer;
    } else if (footer instanceof HTMLElement) {
      footerEl.appendChild(footer);
    }
    card.appendChild(footerEl);
  }

  if (interactive && onClick) {
    card.addEventListener('click', onClick);
  }

  return card;
}
