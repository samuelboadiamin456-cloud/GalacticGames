const express = require('express');
const router = express.Router();
const { db } = require('../db/db');
const { authenticate } = require('../middleware/auth');
const { requireRole } = require('../middleware/rbac');

router.get('/users', authenticate, requireRole('admin'), async (req, res) => {
  try {
    const users = db.prepare(`SELECT id, email, username, display_name, role, status, created_at FROM users ORDER BY created_at DESC`).all();
    return res.json(users);
  } catch (err) {
    console.error('admin users error:', err);
    return res.status(500).json({ error: 'Failed to fetch users' });
  }
});

router.get('/tournaments/stats', authenticate, requireRole('admin'), async (req, res) => {
  try {
    const total = db.prepare(`SELECT COUNT(*) AS n FROM tournaments`).get().n;
    const live = db.prepare(`SELECT COUNT(*) AS n FROM tournaments WHERE status = 'live'`).get().n;
    const completed = db.prepare(`SELECT COUNT(*) AS n FROM tournaments WHERE status = 'completed'`).get().n;
    const registrationOpen = db.prepare(`SELECT COUNT(*) AS n FROM tournaments WHERE status = 'registration_open'`).get().n;
    const registrationClosed = db.prepare(`SELECT COUNT(*) AS n FROM tournaments WHERE status = 'registration_closed'`).get().n;
    const draft = db.prepare(`SELECT COUNT(*) AS n FROM tournaments WHERE status = 'draft'`).get().n;
    return res.json({ total, live, completed, registrationOpen, registrationClosed, draft });
  } catch (err) {
    console.error('admin tour stats error:', err);
    return res.status(500).json({ error: 'Failed to fetch tournament stats' });
  }
});

router.get('/teams/stats', authenticate, requireRole('admin'), async (req, res) => {
  try {
    const total = db.prepare(`SELECT COUNT(*) AS n FROM teams`).get().n;
    const active = db.prepare(`SELECT COUNT(*) AS n FROM teams WHERE owner_user_id IS NOT NULL`).get().n;
    return res.json({ total, active });
  } catch (err) {
    console.error('admin teams stats error:', err);
    return res.status(500).json({ error: 'Failed to fetch team stats' });
  }
});

router.get('/search', authenticate, async (req, res) => {
  try {
    const q = req.query.q || '';
    if (!q) return res.json({ tournaments: [], teams: [], users: [] });

    const tournaments = db.prepare(`
      SELECT id, name, slug, type, format, status, visibility FROM tournaments
      WHERE name LIKE ? OR slug LIKE ?
      ORDER BY created_at DESC LIMIT 10
    `).all(`%${q}%`, `%${q}%`);

    const teams = db.prepare(`
      SELECT id, name, tag, region, slug FROM teams
      WHERE name LIKE ? OR tag LIKE ? OR region LIKE ?
      ORDER BY created_at DESC LIMIT 10
    `).all(`%${q}%`, `%${q}%`, `%${q}%`);

    const users = db.prepare(`
      SELECT id, email, username, display_name, role FROM users
      WHERE display_name LIKE ? OR username LIKE ? OR email LIKE ?
      ORDER BY display_name ASC LIMIT 20
    `).all(`%${q}%`, `%${q}%`, `%${q}%`);

    return res.json({ tournaments, teams, users });
  } catch (err) {
    console.error('search error:', err);
    return res.status(500).json({ error: 'Search failed' });
  }
});

module.exports = router;