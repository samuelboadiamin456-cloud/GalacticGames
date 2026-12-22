const express = require('express');
const bcrypt = require('bcryptjs');
const { db } = require('../db/db');
const { signToken, setTokenCookie, clearTokenCookie, authenticate } = require('../middleware/auth');

const router = express.Router();

function validateEmail(email) {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email);
}

router.post('/register', async (req, res) => {
  try {
    const { email, username, password, display_name } = req.body || {};

    if (!email || !username || !password) {
      return res.status(400).json({ error: 'email, username, and password are required' });
    }
    if (!validateEmail(email)) {
      return res.status(400).json({ error: 'Invalid email address' });
    }
    if (username.length < 3 || username.length > 30) {
      return res.status(400).json({ error: 'Username must be 3–30 characters' });
    }
    if (!/^[a-zA-Z0-9_-]+$/.test(username)) {
      return res.status(400).json({ error: 'Username may only contain letters, numbers, underscores and hyphens' });
    }
    if (password.length < 8) {
      return res.status(400).json({ error: 'Password must be at least 8 characters' });
    }

    const existingEmail = db.prepare('SELECT id FROM users WHERE email = ?').get(email);
    if (existingEmail) {
      return res.status(409).json({ error: 'Email already registered' });
    }
    const existingUser = db.prepare('SELECT id FROM users WHERE username = ?').get(username);
    if (existingUser) {
      return res.status(409).json({ error: 'Username already taken' });
    }

    const passwordHash = bcrypt.hashSync(password, 10);
    const now = new Date().toISOString();
    const userId = db.prepare(
      `INSERT INTO users (email, username, password_hash, display_name, role, status, created_at, updated_at)
       VALUES (?, ?, ?, ?, 'player', 'active', ?, ?)`
    ).run(email, username, passwordHash, display_name || username, now, now).lastInsertRowid;

    db.prepare(
      `INSERT INTO profiles (user_id, country, bio, blood_strike_ign, xnid, player_role, rank, statistics, created_at, updated_at)
       VALUES (?, NULL, NULL, NULL, NULL, NULL, NULL, '{}', ?, ?)`
    ).run(userId, now, now);

    const user = db.prepare('SELECT id, email, username, display_name, role, status FROM users WHERE id = ?').get(userId);
    const token = signToken(user);
    setTokenCookie(res, token);

    return res.status(201).json({ user, token });
  } catch (err) {
    console.error('register error:', err);
    return res.status(500).json({ error: 'Registration failed' });
  }
});

router.post('/login', async (req, res) => {
  try {
    const { email, password } = req.body || {};

    if (!email || !password) {
      return res.status(400).json({ error: 'Email and password are required' });
    }

    const user = db.prepare(
      'SELECT id, email, username, password_hash, display_name, role, status FROM users WHERE email = ?'
    ).get(email);

    if (!user || !bcrypt.compareSync(password, user.password_hash)) {
      return res.status(401).json({ error: 'Invalid email or password' });
    }

    if (user.status === 'suspended') {
      return res.status(403).json({ error: 'Account suspended' });
    }

    const token = signToken({ id: user.id, email: user.email, username: user.username, role: user.role });
    setTokenCookie(res, token);

    return res.json({
      user: { id: user.id, email: user.email, username: user.username, display_name: user.display_name, role: user.role, status: user.status },
      token,
    });
  } catch (err) {
    console.error('login error:', err);
    return res.status(500).json({ error: 'Login failed' });
  }
});

router.post('/logout', authenticate, (req, res) => {
  clearTokenCookie(res);
  return res.json({ ok: true });
});

router.get('/me', authenticate, (req, res) => {
  const user = db.prepare(
    `SELECT u.id, u.email, u.username, u.display_name, u.role, u.status, u.created_at, u.updated_at,
            p.country, p.bio, p.blood_strike_ign, p.xnid, p.player_role, p.rank, p.statistics, p.avatar_url
     FROM users u LEFT JOIN profiles p ON p.user_id = u.id
     WHERE u.id = ?`
  ).get(req.user.sub);

  if (!user) {
    return res.status(404).json({ error: 'User not found' });
  }

  let statistics = {};
  if (user.statistics) {
    try { statistics = JSON.parse(user.statistics); } catch { statistics = {}; }
  }

  return res.json({
    user: {
      id: user.id,
      email: user.email,
      username: user.username,
      display_name: user.display_name,
      role: user.role,
      status: user.status,
      created_at: user.created_at,
      updated_at: user.updated_at,
      country: user.country,
      bio: user.bio,
      blood_strike_ign: user.blood_strike_ign,
      xnid: user.xnid,
      player_role: user.player_role,
      rank: user.rank,
      statistics,
      avatar_url: user.avatar_url,
    },
  });
});

router.patch('/me', authenticate, async (req, res) => {
  try {
    const { display_name, country, bio, blood_strike_ign, xnid, player_role } = req.body || {};
    const userId = req.user.sub;

    const user = db.prepare('SELECT id FROM users WHERE id = ?').get(userId);
    if (!user) {
      return res.status(404).json({ error: 'User not found' });
    }

    if (player_role && !['Rusher', 'Sniper', 'Support', 'IGL', 'Flex'].includes(player_role)) {
      return res.status(400).json({ error: 'Invalid player role' });
    }

    db.prepare(
      `UPDATE profiles SET country = COALESCE(?, country), bio = COALESCE(?, bio),
        blood_strike_ign = COALESCE(?, blood_strike_ign), xnid = COALESCE(?, xnid),
        player_role = COALESCE(?, player_role), updated_at = ?
       WHERE user_id = ?`
    ).run(country, bio, blood_strike_ign, xnid, player_role, new Date().toISOString(), userId);

    if (display_name !== undefined) {
      db.prepare('UPDATE users SET display_name = ?, updated_at = ? WHERE id = ?')
        .run(display_name, new Date().toISOString(), userId);
    }

    const updated = db.prepare(
      `SELECT u.id, u.email, u.username, u.display_name, u.role, u.status,
              p.country, p.bio, p.blood_strike_ign, p.xnid, p.player_role, p.rank, p.statistics, p.avatar_url
       FROM users u LEFT JOIN profiles p ON p.user_id = u.id
       WHERE u.id = ?`
    ).get(userId);

    let statistics = {};
    if (updated.statistics) {
      try { statistics = JSON.parse(updated.statistics); } catch { statistics = {}; }
    }

    return res.json({
      user: {
        id: updated.id,
        email: updated.email,
        username: updated.username,
        display_name: updated.display_name,
        role: updated.role,
        status: updated.status,
        country: updated.country,
        bio: updated.bio,
        blood_strike_ign: updated.blood_strike_ign,
        xnid: updated.xnid,
        player_role: updated.player_role,
        rank: updated.rank,
        statistics,
        avatar_url: updated.avatar_url,
      },
    });
  } catch (err) {
    console.error('profile update error:', err);
    return res.status(500).json({ error: 'Profile update failed' });
  }
});

module.exports = router;
