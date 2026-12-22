const express = require('express');
const router = express.Router();
const { db } = require('../db/db');
const { authenticate } = require('../middleware/auth');
const { requireRole } = require('../middleware/rbac');

router.get('/users', authenticate, requireRole('admin'), async (req, res) => {
  try {
    const users = await db.all(`SELECT id, email, username, display_name, role, status, created_at FROM users ORDER BY created_at DESC`);
    return res.json(users);
  } catch (err) {
    console.error('admin users error:', err);
    return res.status(500).json({ error: 'Failed to fetch users' });
  }
});

router.get('/tournaments/stats', authenticate, requireRole('admin'), async (req, res) => {
  try {
    const total = (await db.get(`SELECT COUNT(*) AS n FROM tournaments`)).n;
    const live = (await db.get(`SELECT COUNT(*) AS n FROM tournaments WHERE status = 'live'`)).n;
    const completed = (await db.get(`SELECT COUNT(*) AS n FROM tournaments WHERE status = 'completed'`)).n;
    const registrationOpen = (await db.get(`SELECT COUNT(*) AS n FROM tournaments WHERE status = 'registration_open'`)).n;
    const registrationClosed = (await db.get(`SELECT COUNT(*) AS n FROM tournaments WHERE status = 'registration_closed'`)).n;
    const draft = (await db.get(`SELECT COUNT(*) AS n FROM tournaments WHERE status = 'draft'`)).n;
    return res.json({ total, live, completed, registrationOpen, registrationClosed, draft });
  } catch (err) {
    console.error('admin tour stats error:', err);
    return res.status(500).json({ error: 'Failed to fetch tournament stats' });
  }
});

router.get('/teams/stats', authenticate, requireRole('admin'), async (req, res) => {
  try {
    const total = (await db.get(`SELECT COUNT(*) AS n FROM teams`)).n;
    const active = (await db.get(`SELECT COUNT(*) AS n FROM teams WHERE owner_user_id IS NOT NULL`)).n;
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

    const tournaments = await db.all(`
      SELECT id, name, slug, type, format, status, visibility FROM tournaments
      WHERE name LIKE $1 OR slug LIKE $2
      ORDER BY created_at DESC LIMIT 10
    `, [`%${q}%`, `%${q}%`]);

    const teams = await db.all(`
      SELECT id, name, tag, region, slug FROM teams
      WHERE name LIKE $1 OR tag LIKE $2 OR region LIKE $3
      ORDER BY created_at DESC LIMIT 10
    `, [`%${q}%`, `%${q}%`, `%${q}%`]);

    const users = await db.all(`
      SELECT id, email, username, display_name, role FROM users
      WHERE display_name LIKE $1 OR username LIKE $2 OR email LIKE $3
      ORDER BY display_name ASC LIMIT 20
    `, [`%${q}%`, `%${q}%`, `%${q}%`]);

    return res.json({ tournaments, teams, users });
  } catch (err) {
    console.error('search error:', err);
    return res.status(500).json({ error: 'Search failed' });
  }
});

module.exports = router;