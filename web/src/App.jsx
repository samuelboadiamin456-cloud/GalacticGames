import { createElement } from 'react';

export default function App() {
  return createElement('div', { style: { fontFamily: 'Oxanium, sans-serif', padding: '2rem' } },
    createElement('h1', { style: { fontWeight: 700, fontSize: '2.5rem', marginBottom: '1rem' } }, 'Galactic'),
    createElement('p', { style: { color: '#666', marginBottom: '2rem' } }, 'Competitive Gaming MVP'),
    createElement('a', { href: '/tournaments', style: { marginRight: '1rem', textDecoration: 'none', color: '#333' } }, 'Tournaments'),
    createElement('a', { href: '/teams', style: { textDecoration: 'none', color: '#333' } }, 'Teams'),
    createElement('a', { href: '/search', style: { textDecoration: 'none', color: '#333' } }, 'Search')
  );
}