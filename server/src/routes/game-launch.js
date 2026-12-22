const express = require('express');
const router = express.Router();
const { db } = require('../db/db');
const { authenticate, requireRole } = require('../middleware/auth');
const fs = require('fs');
const path = require('path');
const { exec } = require('child_process');

const GAMES_DIR = path.join(__dirname, '..', '..', 'games');

router.post('/launch', authenticate, requireRole('admin'), async (req, res) => {
  try {
    const { gameSlug, exePath } = req.body;

    if (!gameSlug) {
      return res.status(400).json({ error: 'Game slug is required' });
    }

    // Validate game exists in DB
    const game = db.prepare(`SELECT * FROM games WHERE slug = ?`).get(gameSlug);
    if (!game) {
      return res.status(404).json({ error: 'Game not found' });
    }

    // Resolve exe path - only allow if within games directory
    let fullExePath;
    if (exePath) {
      fullExePath = path.resolve(exePath);
      // Security: ensure resolved path is within games directory
      if (!fullExePath.startsWith(GAMES_DIR)) {
        return res.status(400).json({ error: 'Invalid exe path: access outside games directory not allowed' });
      }
    } else {
      // Default: look for {slug}.exe in games dir
      fullExePath = path.join(GAMES_DIR, `${gameSlug}.exe`);
      if (!fs.existsSync(fullExePath)) {
        return res.status(404).json({ error: 'Game .exe not found on server' });
      }
    }

    // Log launch to audit trail
    db.prepare(`
      INSERT INTO audit_log (user_id, action, details, created_at)
      VALUES (?, ?, ?, ?)
    `).run(
      req.user.sub,
      'game_launch',
      `game_slug=${gameSlug}, exe_path=${fullExePath}`,
      new Date().toISOString()
    );

    // Launch the .exe process
    return new Promise((resolve, reject) => {
      const child = exec(`"${fullExePath}"`, (error, stdout, stderr) => {
        if (error) {
          console.error(`Game launch error for ${gameSlug}:`, error.message);
          resolve({ status: 'launched', error: error.message });
        } else {
          console.log(`Game launched successfully for ${gameSlug}:`, stdout);
          resolve({ status: 'launched', output: stdout });
        }
      });

      // Kill child process after 2 minutes if still running
      setTimeout(() => {
        child.kill();
      }, 120000);

      res.json({
        status: 'launched',
        gameSlug,
        exePath: fullExePath,
        message: 'Game launch initiated - process started on server'
      });
    });
  } catch (err) {
    console.error('game launch error:', err);
    return res.status(500).json({ error: 'Failed to launch game' });
  }
});

module.exports = router;