import { createElement } from 'react';

export default function TournamentList() {
  return createElement('div', null,
    createElement('h2', null, 'Tournaments'),
    createElement('p', null, 'Tournament list coming soon'),
    createElement('a', { href: '/teams/create', style: { marginBottom: '1rem' } }, 'Create Team')
  );
}