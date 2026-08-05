/**
 * Input Field Factory
 */
export function createInput({
  label = '',
  placeholder = '',
  value = '',
  type = 'text',
  iconLeading = null,
  onChange = null,
  id = ''
} = {}) {
  const container = document.createElement('div');
  container.className = 'vys-field';

  if (label) {
    const labelEl = document.createElement('label');
    labelEl.className = 'vys-field__label';
    labelEl.textContent = label;
    if (id) labelEl.setAttribute('for', id);
    container.appendChild(labelEl);
  }

  const wrapper = document.createElement('div');
  wrapper.className = 'vys-field__wrapper';

  if (iconLeading) {
    const iconEl = document.createElement('span');
    iconEl.className = 'vys-field__icon-leading';
    iconEl.innerHTML = iconLeading;
    wrapper.appendChild(iconEl);
  }

  const input = document.createElement('input');
  input.type = type;
  input.className = `vys-input${iconLeading ? ' vys-input--icon-leading' : ''}`;
  input.placeholder = placeholder;
  input.value = value;
  if (id) input.id = id;

  if (onChange && typeof onChange === 'function') {
    input.addEventListener('input', (e) => onChange(e.target.value, e));
  }

  wrapper.appendChild(input);
  container.appendChild(wrapper);

  return container;
}
