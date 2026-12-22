const express = require('express');
const cookieParser = require('cookie-parser');
const authRoutes = require('./routes/auth');
const gamesRoutes = require('./routes/games');
const profileRoutes = require('./routes/profile');
const tournamentRoutes = require('./routes/tournaments');
const teamsRoutes = require('./routes/teams');
const adminRoutes = require('./routes/admin');
const matchesRoutes = require('./routes/matches');
const uploadsRoutes = require('./routes/uploads');
const socialRoutes = require('./routes/social');
const gameLaunchRoutes = require('./routes/game-launch');

function createApp() {
  const app = express();
  app.use(cookieParser());
  app.use(express.json());
  app.use('/api/auth', authRoutes);
  app.use('/api/social', socialRoutes);
  app.use('/api', gamesRoutes);
  app.use('/api/profile', profileRoutes);
  app.use('/api/tournaments', tournamentRoutes);
  app.use('/api/teams', teamsRoutes);
  app.use('/api/admin', adminRoutes);
  app.use('/api/matches', matchesRoutes);
  app.use('/api/uploads', uploadsRoutes);
  app.use('/api/game-launch', gameLaunchRoutes);

  app.get('/', (req, res) => {
    res.send('Galactic API running');
  });

  return app;
}

module.exports = { createApp };