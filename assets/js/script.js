'use strict';


/**
 * add event on multiple elements
 */

const addEventOnElements = function (elements, eventType, callback) {
  for (let i = 0, len = elements.length; i < len; i++) {
    elements[i].addEventListener(eventType, callback);
  }
}


/**
 * TOURNAMENT DATA
 * Stores tournament data in localStorage
 */

const TOURNAMENT_KEY = 'galactic_tournaments';


const loadTournaments = () => {
  const data = localStorage.getItem(TOURNAMENT_KEY);
  return data ? JSON.parse(data) : [];
};

const saveTournaments = (tournaments) => {
  localStorage.setItem(TOURNAMENT_KEY, JSON.stringify(tournaments));
};

const generateTournamentId = () => 'tour_' + Date.now() + Math.random().toString(36).substr(2, 9);


/**
 * GAMES DATABASE
 * Game definitions matching the static site
 */

const GAMES = [
  { id: 'futuristic-racer', name: 'Futuristic Racer', image: './assets/images2/futuristic-racer.jpg' },
  { id: 'stickmangta', name: 'Stick Man GTA', image: './assets/images2/Stickmangta.jpg' },
  { id: 'super-car-driving', name: 'Super Car Driving', image: './assets/images2/Super-car-driving.jpg' },
  { id: 'fps-strike', name: 'FPS Strike', image: './assets/images2/fps-strike.jpg' },
  { id: 'gta-simulator', name: 'GTA Simulator', image: './assets/images2/gta-simulator.jpg' },
  { id: 'guerillas', name: 'Guerillas', image: './assets/images2/guerrillas.jpg' },
  { id: 'army-combat', name: 'Army Combat', image: './assets/images2/army-combat.jpg' },
];


/**
 * RENDER GAMES GRID
 * Renders the games section matching the static grid layout
 */

const renderGamesGrid = () => {
  const gamesGrid = document.querySelector('.games ul');
  if (!gamesGrid) return;

  gamesGrid.innerHTML = '';

  GAMES.forEach((game, index) => {
    const li = document.createElement('li');
    li.innerHTML = `
      <a href="#" class="game-card" data-game-id="${game.id}">
        <img src="${game.image}" width="200" height="200" alt="${game.name}" loading="lazy" loading="lazy">
        <p>${game.name}</p>
      </a>
    `;
    gamesGrid.appendChild(li);
  });

  // Apply same grid shifts as static site
  const liElements = gamesGrid.querySelectorAll('li');
  if (liElements.length >= 5) liElements[0].style.gridColumn = '1';
  if (liElements.length >= 6) liElements[1].style.gridColumn = '2';
  if (liElements.length >= 7) liElements[2].style.gridColumn = '3';
};


/**
 * RENDER TOURNAMENTS SECTION
 * Renders upcoming tournaments from localStorage
 */

const renderTournaments = () => {
  const tournamentSection = document.getElementById('tournament');
  if (!tournamentSection) return;

  const tournaments = loadTournaments();
  const upcomingList = tournamentSection.querySelector('.upcoming-list');
  if (!upcomingList) return;

  upcomingList.innerHTML = '';

  if (tournaments.length === 0) {
    upcomingList.innerHTML = `
      <li style="text-align: center; padding: 40px; color: var(--text-gainsboro);">
        No tournaments yet. Host your first tournament!
      </li>
    `;
    return;
  }

  tournaments.forEach((tournament, index) => {
    const isLeft = index % 2 === 0;
    const li = document.createElement('li');
    li.className = `upcoming-item${isLeft ? ' left' : ' right'} has-before`;
    li.innerHTML = `
      <div class="upcoming-card ${isLeft ? 'left' : 'right'} has-before">
        <img src="https://images.unsplash.com/photo-1542496023-2616c4d8af0d?w=86&h=81&fit=crop" width="86" height="81" loading="lazy" alt="${tournament.name}" class="card-banner">
        <h3 class="h3 card-title">${tournament.name}</h3>
        <div class="card-meta">Group 0${index + 1} | Match ${tournament.round}th</div>
      </div>
      <div class="upcoming-time" data-reveal="bottom">
        <time class="time" datetime="${tournament.datetime}">${tournament.time}</time>
        <time class="date" datetime="${tournament.date}">${tournament.date}</time>
        <div class="social-wrapper">
          <a href="#" class="social-link">
            <ion-icon name="logo-youtube"></ion-icon>
          </a>
          <a href="#" class="social-link">
            <ion-icon name="logo-twitch"></ion-icon>
          </a>
        </div>
      </div>
    `;
    upcomingList.appendChild(li);
  });

  // Re-initialize reveal on scroll after rendering
  window.dispatchEvent(new Event('reveal:update'));
};


/**
 * HOST TOURNAMENT FORM HANDLER
 */

const hostTournamentForm = document.querySelector('[data-host-tournament]');
if (hostTournamentForm) {
  hostTournamentForm.addEventListener('submit', (e) => {
    e.preventDefault();

    const formData = new FormData(hostTournamentForm);
    const tournament = {
      id: generateTournamentId(),
      name: formData.get('tournamentName'),
      game: formData.get('gameSelect'),
      datetime: formData.get('tournamentDateTime'),
      time: formData.get('tournamentTime'),
      round: formData.get('tournamentRound') || '1',
      createdAt: new Date().toISOString(),
      participants: []
    };

    const tournaments = loadTournaments();
    tournaments.push(tournament);
    saveTournaments(tournaments);

    renderTournaments();
    hostTournamentForm.reset();

    // Show success message
    alert('Tournament hosted successfully!');
  });
}


/**
 * JOIN TOURNAMENT BUTTON HANDLER
 */

const joinTournamentButtons = document.querySelectorAll('[data-join-tournament]');
joinTournamentButtons.forEach(btn => {
  btn.addEventListener('click', (e) => {
    e.preventDefault();
    const tournamentId = btn.getAttribute('data-join-tournament');
    const tournaments = loadTournaments();
    const tournament = tournaments.find(t => t.id === tournamentId);

    if (tournament) {
      if (tournament.participants.includes('currentUser')) {
        alert('You are already registered for this tournament!');
      } else {
        tournament.participants.push('currentUser');
        saveTournaments(tournaments);
        alert(`You have joined the ${tournament.name} tournament!`);
        renderTournaments();
      }
    } else {
      alert('Tournament not found!');
    }
  });
});


/**
 * NEWSLETTER FORM HANDLER
 */

const newsletterForm = document.querySelector('.footer-form');
if (newsletterForm) {
  newsletterForm.addEventListener('submit', (e) => {
    e.preventDefault();
    const email = newsletterForm.querySelector('input').value;
    if (email) {
      alert(`Thanks for subscribing with ${email}!`);
      newsletterForm.reset();
    }
  });
}


/**
 * CUSTOM CURSOR ANIMATION ENHANCEMENT
 */

const cursor = document.querySelector("[data-cursor]");
if (cursor) {
  const hoverElements = [...document.querySelectorAll("a"), ...document.querySelectorAll("button")];

  const cursorMove = function (event) {
    cursor.style.top = `${event.clientY}px`;
    cursor.style.left = `${event.clientX}px`;
  };

  window.addEventListener("mousemove", cursorMove);

  addEventOnElements(hoverElements, "mouseover", function () {
    cursor.classList.add("hovered");
  });

  addEventOnElements(hoverElements, "mouseout", function () {
    cursor.classList.remove("hovered");
  });
}


/**
 * INITIALIZE ON LOAD
 */

window.addEventListener('load', () => {
  renderGamesGrid();
  renderTournaments();

  // Initialize reveal elements after content loads
  const revealElements = document.querySelectorAll("[data-reveal]");
  const revealElementOnScroll = function () {
    for (let i = 0, len = revealElements.length; i < len; i++) {
      const isElementInsideWindow = revealElements[i].getBoundingClientRect().top < window.innerHeight / 1.1;
      if (isElementInsideWindow) {
        revealElements[i].classList.add("revealed");
      }
    }
  };

  window.addEventListener("scroll", revealElementOnScroll);
  revealElementOnScroll();
});


/**
 * REVEAL: UPDATE EVENT
 * Dispatches a custom event so rendered content can update reveals
 */

document.addEventListener('DOMContentLoaded', () => {
  window.dispatchEvent(new Event('reveal:update'));
});


/**
 * NAVIGATION SMOOTH SCROLLING
 */

document.querySelectorAll('a[href^="#"]').forEach(anchor => {
  anchor.addEventListener('click', function (e) {
    e.preventDefault();
    const target = document.querySelector(this.getAttribute('href'));
    if (target) {
      target.scrollIntoView({ behavior: 'smooth' });
    }
  });
});