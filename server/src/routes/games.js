const express = require('express');
const router = express.Router();
const { db } = require('../db/db');
const { authenticate } = require('../middleware/auth');
const { requireRole } = require('../middleware/rbac');

router.get('/games', authenticate, async (req, res) => {
  try {
    const games = db.prepare('SELECT * FROM games ORDER BY name').all();
    return res.json(games);
  } catch (err) {
    console.error('games error:', err);
    return res.status(500).json({ error: 'Failed to fetch games' });
  }
});

router.get('/games/:id', authenticate, requireRole('admin'), async (req, res) => {
  try {
    const game = db.prepare('SELECT * FROM games WHERE id = ?').get(req.params.id);
    if (!game) {
      return res.status(404).json({ error: 'Game not found' });
    }
    return res.json(game);
  } catch (err) {
    console.error('game error:', err);
    return res.status(500).json({ error: 'Failed to fetch game' });
  }
});

module.exports = router;
