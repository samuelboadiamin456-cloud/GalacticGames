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

    const existingEmail = await db.get('SELECT id FROM users WHERE email = $1', [email]);
    if (existingEmail) {
      return res.status(409).json({ error: 'Email already registered' });
    }
    const existingUser = await db.get('SELECT id FROM users WHERE username = $1', [username]);
    if (existingUser) {
      return res.status(409).json({ error: 'Username already taken' });
    }

    const passwordHash = bcrypt.hashSync(password, 10);
    const now = new Date().toISOString();
    const result = await db.query(
      `INSERT INTO users (email, username, password_hash, display_name, role, status, created_at, updated_at)
       VALUES ($1, $2, $3, $4, 'player', 'active', $5, $6)
       RETURNING id, email, username, display_name, role, status`,
      [email, username, passwordHash, display_name || username, now, now]
    );
    const user = result.rows[0];

    await db.query(
      `INSERT INTO profiles (user_id, country, bio, blood_strike_ign, xnid, player_role, rank, statistics, created_at, updated_at)
       VALUES ($1, NULL, NULL, NULL, NULL, NULL, NULL, '{}', $2, $3)`,
      [user.id, now, now]
    );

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

    const user = await db.get(
      'SELECT id, email, username, password_hash, display_name, role, status FROM users WHERE email = $1',
      [email]
    );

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

router.get('/me', authenticate, async (req, res) => {
  const user = await db.get(
    `SELECT u.id, u.email, u.username, u.display_name, u.role, u.status, u.created_at, u.updated_at,
            p.country, p.bio, p.blood_strike_ign, p.xnid, p.player_role, p.rank, p.statistics, p.avatar_url
     FROM users u LEFT JOIN profiles p ON p.user_id = u.id
     WHERE u.id = $1`,
    [req.user.sub]
  );

  if (!user) {
    return res.status(404).json({ error: 'User not found' });
  }

  let statistics = {};
  if (user.statistics) {
    try { statistics = JSON.parse(user.statistics); } catch { statistics = {}; }
  }

  return res.json({
    id: Number(user.id),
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
  });
});

router.patch('/me', authenticate, async (req, res) => {
  try {
    const { display_name, country, bio, blood_strike_ign, xnid, player_role } = req.body || {};
    const userId = req.user.sub;

    const user = await db.get('SELECT id FROM users WHERE id = $1', [userId]);
    if (!user) {
      return res.status(404).json({ error: 'User not found' });
    }

    if (player_role && !['Rusher', 'Sniper', 'Support', 'IGL', 'Flex'].includes(player_role)) {
      return res.status(400).json({ error: 'Invalid player role' });
    }

    await db.query(
      `UPDATE profiles SET country = COALESCE($1, country), bio = COALESCE($2, bio),
        blood_strike_ign = COALESCE($3, blood_strike_ign), xnid = COALESCE($4, xnid),
        player_role = COALESCE($5, player_role), updated_at = $6
       WHERE user_id = $7`,
      [country, bio, blood_strike_ign, xnid, player_role, new Date().toISOString(), userId]
    );

    if (display_name !== undefined) {
      await db.query('UPDATE users SET display_name = $1, updated_at = $2 WHERE id = $3', [display_name, new Date().toISOString(), userId]);
    }

    const updated = await db.get(
      `SELECT u.id, u.email, u.username, u.display_name, u.role, u.status,
              p.country, p.bio, p.blood_strike_ign, p.xnid, p.player_role, p.rank, p.statistics, p.avatar_url
       FROM users u LEFT JOIN profiles p ON p.user_id = u.id
       WHERE u.id = $1`,
      [userId]
    );

    let statistics = {};
    if (updated.statistics) {
      try { statistics = JSON.parse(updated.statistics); } catch { statistics = {}; }
    }

    return res.json({
      id: Number(updated.id),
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
    });
  } catch (err) {
    console.error('profile update error:', err);
    return res.status(500).json({ error: 'Profile update failed' });
  }
});

module.exports = router;