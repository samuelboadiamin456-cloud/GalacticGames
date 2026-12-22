const express = require('express');
const router = express.Router();
const { db } = require('../db/db');
const { authenticate, requireRole } = require('../middleware/auth');

function isoNow() { return new Date().toISOString(); }

router.post('/join', authenticate, async (req, res) => {
  try {
    const { roomCredential } = req.body;
    const userId = req.user.sub;

    // Look up match by finding a tournament participant first
    // Then check if user is a participant in that tournament
    const match = await db.get(`
      SELECT m.id, m.tournament_id
      FROM matches m
      JOIN tournament_participants tp ON m.tournament_id = tp.tournament_id
      WHERE tp.user_id = $1 AND m.status IN ('scheduled', 'live', 'verified')
    `, [userId]);

    if (!match) {
      return res.status(404).json({ error: 'No active match found for your tournament participation' });
    }

    // Check if user is registered in the tournament
    const participant = await db.get(`
      SELECT status FROM tournament_participants
      WHERE tournament_id = $1 AND user_id = $2
    `, [match.tournament_id, userId]);

    if (!participant) {
      return res.status(403).json({ error: 'Not registered in this tournament' });
    }

    // Return room credentials only to tournament participants
    const room = await db.get(`
      SELECT room_id, room_password, instructions
      FROM match_rooms
      WHERE match_id = $1
    `, [match.id]);

    if (!room) {
      return res.status(404).json({ error: 'Room credentials not found for this match' });
    }

    return res.json({
      roomId: room.room_id,
      roomPassword: room.room_password,
      instructions: room.instructions,
      matchId: match.id,
      tournamentId: match.tournament_id
    });
  } catch (err) {
    console.error('match join error:', err);
    return res.status(500).json({ error: 'Failed to join match' });
  }
});

module.exports = router;