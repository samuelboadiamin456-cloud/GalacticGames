const express = require('express');
const router = express.Router();
const passport = require('passport');
const { db } = require('../db/db');
const { signToken, setTokenCookie } = require('../middleware/auth');

// Steam OAuth
router.get('/steam', passport.authenticate('steam', { session: false }));

router.get('/steam/return', passport.authenticate('steam', { session: false }), async (req, res) => {
  try {
    const steamId = req.user._json.steamid;
    const profile = req.user._json;

    // Map Steam account to user
    let user = await db.get(`SELECT * FROM users WHERE email LIKE '%steam_%'`);
    if (!user) {
      const displayName = profile.personaname || `Steam User ${steamId}`;
      const username = `steam_${steamId}`;
      const email = `steam_${steamId}@galactic.gg`;

      const result = await db.query(`INSERT INTO users (email, username, password_hash, display_name, role, status, created_at, updated_at)
        VALUES ($1, $2, $3, $4, $5, 'active', $6, $7) RETURNING id`,
        [email, username, '', displayName, 'player', new Date().toISOString(), new Date().toISOString()]);
      user = { id: Number(result.rows[0].id), email, username, display_name: displayName, role: 'player' };
    } else {
      user = { id: user.id, email: user.email, username: user.username, display_name: user.display_name, role: user.role };
    }

    const token = signToken(user);
    setTokenCookie(res, token);
    return res.json({ user, token });
  } catch (err) {
    console.error('Steam auth error:', err);
    return res.status(500).json({ error: 'Steam authentication failed' });
  }
});

// Google OAuth
router.get('/google', passport.authenticate('google', { scope: ['profile', 'email'], session: false }));

router.get('/google/return', passport.authenticate('google', { session: false }), async (req, res) => {
  try {
    const profile = req.user;
    const email = profile.email;
    const username = profile.username || profile.displayName.split(' ')[0].toLowerCase();
    const displayName = profile.displayName;

    let user = await db.get(`SELECT * FROM users WHERE email = $1`, [email]);
    if (!user) {
      const passwordHash = Math.random().toString(36).slice(-12);
      const result = await db.query(`INSERT INTO users (email, username, password_hash, display_name, role, status, created_at, updated_at)
        VALUES ($1, $2, $3, $4, $5, 'active', $6, $7) RETURNING id`,
        [email, username, passwordHash, displayName, 'player', new Date().toISOString(), new Date().toISOString()]);
      user = { id: Number(result.rows[0].id), email, username, display_name: displayName, role: 'player' };
    } else {
      user = { id: user.id, email: user.email, username: user.username, display_name: user.display_name, role: user.role };
    }

    const token = signToken(user);
    setTokenCookie(res, token);
    return res.json({ user, token });
  } catch (err) {
    console.error('Google auth error:', err);
    return res.status(500).json({ error: 'Google authentication failed' });
  }
});

// Xbox Live OAuth
router.get('/xbox', passport.authenticate('xbox-live', { session: false }));

router.get('/xbox/return', passport.authenticate('xbox-live', { session: false }), async (req, res) => {
  try {
    const profile = req.user;
    const email = profile.email || `xbox_${req.user.xuid}@galactic.gg`;
    const username = profile.gamertag || `xbox_${req.user.xuid}`;
    const displayName = profile.gamertag || `Xbox User ${req.user.xuid}`;

    let user = await db.get(`SELECT * FROM users WHERE email = $1`, [email]);
    if (!user) {
      const passwordHash = Math.random().toString(36).slice(-12);
      const result = await db.query(`INSERT INTO users (email, username, password_hash, display_name, role, status, created_at, updated_at)
        VALUES ($1, $2, $3, $4, $5, 'active', $6, $7) RETURNING id`,
        [email, username, passwordHash, displayName, 'player', new Date().toISOString(), new Date().toISOString()]);
      user = { id: Number(result.rows[0].id), email, username, display_name: displayName, role: 'player' };
    } else {
      user = { id: user.id, email: user.email, username: user.username, display_name: user.display_name, role: user.role };
    }

    const token = signToken(user);
    setTokenCookie(res, token);
    return res.json({ user, token });
  } catch (err) {
    console.error('Xbox auth error:', err);
    return res.status(500).json({ error: 'Xbox authentication failed' });
  }
});

module.exports = router;