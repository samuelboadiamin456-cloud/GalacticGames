import { createElement } from 'react';

export default function TeamList() {
  return createElement('div', null,
    createElement('h2', null, 'Teams'),
    createElement('p', null, 'Team list coming soon'),
    createElement('a', { href: '/tournaments/create', style: { marginBottom: '1rem' } }, 'Create Tournament')
  );
}