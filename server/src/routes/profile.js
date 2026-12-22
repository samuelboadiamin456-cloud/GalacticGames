const express = require('express');
const router = express.Router();
const { db } = require('../db/db');
const { authenticate } = require('../middleware/auth');

router.get('/me', authenticate, async (req, res) => {
  try {
    const user = req.user ? {
      id: req.user.sub,
      email: req.user.email,
      username: req.user.username,
      role: req.user.role,
      status: req.user.status
    } : null;
    return res.json({ user });
  } catch (err) {
    return res.status(500).json({ error: 'Failed to get profile' });
  }
});

module.exports = router;