const express = require('express');
const router = express.Router();
const { db } = require('../db/db');
const { computeLeaderboards } = require('../db/seed');
const { authenticate } = require('../middleware/auth');
const { requireRole } = require('../middleware/rbac');

const isoNow = () => new Date().toISOString();

// GET /api/tournaments - list all tournaments
router.get('/', authenticate, async (req, res) => {
  try {
    const tournaments = db.prepare(`
      SELECT t.id,
             t.slug,
             t.name,
             t.description,
             t.type,
             t.format,
             t.max_participants AS maxParticipants,
             t.max_teams AS maxTeams,
             t.registration_deadline AS registrationDeadline,
             t.start_at AS startAt,
             t.end_at AS endAt,
             t.prize,
             t.rules,
             t.map_name AS mapName,
             t.mode_name AS modeName,
             t.scoring_config AS scoringConfig,
             t.rounds_count AS roundsCount,
             t.status,
             t.visibility,
             t.organizer_user_id AS organizerUserId,
             t.created_at AS createdAt,
             t.updated_at AS updatedAt,
             u.display_name AS organizerName,
             (SELECT COUNT(*) FROM tournament_participants tp WHERE tp.tournament_id = t.id AND tp.status = 'registered') AS participantCount
      FROM tournaments t
      JOIN users u ON t.organizer_user_id = u.id
      ORDER BY t.created_at DESC
    `).all();
    return res.json(tournaments);
  } catch (err) {
    console.error('tournaments list error:', err);
    return res.status(500).json({ error: 'Failed to fetch tournaments' });
  }
});

// GET /api/tournaments/:id - get tournament details
router.get('/:id', authenticate, async (req, res) => {
  try {
    const tournament = db.prepare(`
      SELECT t.id,
             t.slug,
             t.name,
             t.description,
             t.type,
             t.format,
             t.max_participants AS maxParticipants,
             t.max_teams AS maxTeams,
             t.registration_deadline AS registrationDeadline,
             t.start_at AS startAt,
             t.end_at AS endAt,
             t.prize,
             t.rules,
             t.map_name AS mapName,
             t.mode_name AS modeName,
             t.scoring_config AS scoringConfig,
             t.rounds_count AS roundsCount,
             t.status,
             t.visibility,
             t.organizer_user_id AS organizerUserId,
             t.created_at AS createdAt,
             t.updated_at AS updatedAt,
             u.display_name AS organizerName,
             (SELECT COUNT(*) FROM tournament_participants tp WHERE tp.tournament_id = t.id) AS participantCount,
             (SELECT COUNT(*) FROM tournament_participants tp WHERE tp.tournament_id = t.id AND tp.status = 'registered') AS registeredCount
      FROM tournaments t
      JOIN users u ON t.organizer_user_id = u.id
      WHERE t.id = ?
    `).get(req.params.id);

    if (!tournament) {
      return res.status(404).json({ error: 'Tournament not found' });
    }

    const userId = req.user.sub;
    const participant = db.prepare(`
      SELECT status FROM tournament_participants
      WHERE tournament_id = ? AND user_id = ?
    `).get(tournament.id, userId);

    return res.json({
      ...tournament,
      currentParticipation: participant ? participant.status : null,
    });
  } catch (err) {
    console.error('tournament detail error:', err);
    return res.status(500).json({ error: 'Failed to fetch tournament details' });
  }
});

// POST /api/tournaments - create new tournament (admin only)
router.post('/', authenticate, requireRole('admin'), async (req, res) => {
  try {
    console.error('TOURNAMENT CREATE: body', JSON.stringify(req.body), 'user', req.user ? req.user.sub : 'no user');

    const {
      name, description, type, format, maxParticipants, maxTeams,
      registrationDeadline, startAt, endAt, mapName, modeName, prize, rules,
    } = req.body;

    if (!name || !type || !format || !maxParticipants) {
      return res.status(400).json({ error: 'Missing required tournament fields' });
    }

    const game = db.prepare(`SELECT id FROM games WHERE slug = 'blood-strike'`).get();
    console.error('TOURNAMENT CREATE: game', game);
    if (!game) {
      return res.status(400).json({ error: 'Invalid game' });
    }

    const tid = db.prepare(
      `INSERT INTO tournaments
        (game_id, slug, name, description, type, format, max_participants, max_teams,
         registration_deadline, start_at, end_at, prize, rules, map_name, mode_name,
         scoring_config, rounds_count, status, visibility, organizer_user_id, created_at, updated_at)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`
    ).run(
      game.id,
      `${name.toLowerCase().replace(/\s+/g, '-')}-${Date.now()}`,
      name,
      description || '',
      type,
      format,
      maxParticipants,
      maxTeams || 0,
      registrationDeadline || isoNow(),
      startAt || isoNow(),
      endAt || isoNow(),
      prize || '',
      rules || '',
      mapName || null,
      modeName || null,
      JSON.stringify({ placementPoints: { 1: 100, 2: 80, 3: 70, 4: 60, 5: 50 }, killPoints: 5 }),
      4,
      'draft',
      'public',
      req.user.sub,
      isoNow(),
      isoNow(),
    ).lastInsertRowid;

    console.error('TOURNAMENT CREATE: inserted', tid);

    // Add organizer as first participant
    db.prepare(
      `INSERT INTO tournament_participants (tournament_id, user_id, status, joined_at, seeded_position)
       VALUES (?, ?, 'registered', ?, 1)`
    ).run(tid, req.user.sub, isoNow());

    return res.status(201).json({ tournamentId: tid });
  } catch (err) {
    console.error('tournament create error:', err);
    return res.status(500).json({ error: 'Failed to create tournament' });
  }
});

// POST /api/tournaments/:id/join - join tournament (player)
router.post('/:id/join', authenticate, async (req, res) => {
  try {
    const tournamentIdParam = req.params.id;
    const userId = req.user.sub;

    const existing = db.prepare(`
      SELECT status FROM tournament_participants
      WHERE tournament_id = ? AND user_id = ?
    `).get(tournamentIdParam, userId);

    if (existing) {
      return res.status(409).json({ error: 'Already joined this tournament' });
    }

    const tournament = db.prepare(`SELECT * FROM tournaments WHERE id = ?`).get(tournamentIdParam);

    if (!tournament) {
      return res.status(404).json({ error: 'Tournament not found' });
    }

    const now = new Date();
    if (now > new Date(tournament.registration_deadline)) {
      return res.status(409).json({ error: 'Registration period has ended' });
    }

    db.prepare(`
      INSERT INTO tournament_participants (tournament_id, user_id, status, joined_at)
      VALUES (?, ?, 'registered', ?)
    `).run(tournamentIdParam, userId, isoNow());

    return res.status(201).json({ message: 'Joined tournament successfully' });
  } catch (err) {
    console.error('tournament join error:', err);
    return res.status(500).json({ error: 'Failed to join tournament' });
  }
});

// GET /api/tournaments/:id/participants - list participants (admin only)
router.get('/:id/participants', authenticate, requireRole('admin'), async (req, res) => {
  try {
    const participants = db.prepare(`
      SELECT u.display_name, u.username, tp.status, tp.joined_at
      FROM tournament_participants tp
      JOIN users u ON tp.user_id = u.id
      WHERE tp.tournament_id = ?
      ORDER BY tp.joined_at DESC
    `).all(req.params.id);

    return res.json(participants);
  } catch (err) {
    console.error('tournament participants error:', err);
    return res.status(500).json({ error: 'Failed to fetch participants' });
  }
});

// POST /api/tournaments/:id/matches - create matches (admin only)
router.post('/:id/matches', authenticate, requireRole('admin'), async (req, res) => {
  try {
    const tournamentIdParam = req.params.id;
    const { playerAUserId, playerBUserId, roundNumber, matchNumber, scheduledAt } = req.body;

    if (!playerAUserId || !playerBUserId || !roundNumber || !matchNumber) {
      return res.status(400).json({ error: 'Missing required match fields' });
    }

    const tournament = db.prepare(`SELECT * FROM tournaments WHERE id = ?`).get(tournamentIdParam);
    if (!tournament) {
      return res.status(404).json({ error: 'Tournament not found' });
    }

    const round = db.prepare(`SELECT * FROM rounds WHERE tournament_id = ? AND round_number = ?`).get(tournamentIdParam, roundNumber);
    if (!round) {
      return res.status(404).json({ error: 'Round not found' });
    }

    const playerAExists = db.prepare(`
      SELECT 1 FROM tournament_participants
      WHERE tournament_id = ? AND user_id = ?
    `).get(tournamentIdParam, playerAUserId);
    const playerBExists = db.prepare(`
      SELECT 1 FROM tournament_participants
      WHERE tournament_id = ? AND user_id = ?
    `).get(tournamentIdParam, playerBUserId);

    if (!playerAExists) {
      return res.status(404).json({ error: 'Player A not registered' });
    }
    if (!playerBExists) {
      return res.status(404).json({ error: 'Player B not registered' });
    }

    const now = isoNow();
    const matchId = db.prepare(`
      INSERT INTO matches (tournament_id, round_id, round_number, match_number, player_a_user_id, player_b_user_id,
                           status, scheduled_at, winner_type, winner_user_id, score_a, score_b, instructions,
                           verified_by_user_id, verified_at, created_at, updated_at)
      VALUES (?, ?, ?, ?, ?, ?, 'scheduled', ?, NULL, NULL, NULL, NULL, NULL, NULL, NULL, ?, ?)
    `).run(
      tournamentIdParam,
      round.id,
      roundNumber,
      matchNumber,
      playerAUserId,
      playerBUserId,
      scheduledAt ? new Date(scheduledAt).toISOString() : now,
      now,
      now,
    ).lastInsertRowid;

    db.prepare(`
      INSERT INTO match_participants (match_id, user_id, team_id, side, status)
      VALUES (?, ?, NULL, 'a', 'pending')
    `).run(matchId, playerAUserId);

    db.prepare(`
      INSERT INTO match_participants (match_id, user_id, team_id, side, status)
      VALUES (?, ?, NULL, 'b', 'pending')
    `).run(matchId, playerBUserId);

    return res.status(201).json({ matchId });
  } catch (err) {
    console.error('tournament matches create error:', err);
    return res.status(500).json({ error: 'Failed to create match' });
  }
});

// GET /api/tournaments/:id/matches - list matches (participants only)
router.get('/:id/matches', authenticate, async (req, res) => {
  try {
    const tournamentIdParam = req.params.id;
    const userId = req.user.sub;

    const participant = db.prepare(`
      SELECT status FROM tournament_participants
      WHERE tournament_id = ? AND user_id = ?
    `).get(tournamentIdParam, userId);

    if (!participant) {
      return res.status(403).json({ error: 'Not registered in this tournament' });
    }

    const matches = db.prepare(`
      SELECT m.id,
             m.tournament_id,
             m.round_id,
             m.round_number,
             m.match_number,
             m.player_a_user_id AS playerAUserId,
             m.player_b_user_id AS playerBUserId,
             m.status,
             m.scheduled_at AS scheduledAt,
             m.winner_type AS winnerType,
             m.winner_user_id AS winnerUserId,
             m.score_a AS scoreA,
             m.score_b AS scoreB,
             m.instructions,
             paA.display_name AS playerAName,
             paB.display_name AS playerBName
      FROM matches m
      JOIN users paA ON m.player_a_user_id = paA.id
      JOIN users paB ON m.player_b_user_id = paB.id
      WHERE m.tournament_id = ?
      ORDER BY m.round_number, m.match_number
    `).all(tournamentIdParam);

    return res.json(matches);
  } catch (err) {
    console.error('tournament matches list error:', err);
    return res.status(500).json({ error: 'Failed to fetch matches' });
  }
});

// POST /api/tournaments/:id/matches/:matchId/results - submit match results (admin only)
router.post('/:id/matches/:matchId/results', authenticate, requireRole('admin'), async (req, res) => {
  try {
    const matchId = req.params.matchId;
    const { placement, kills, deaths, scoreA, scoreB, notes } = req.body;

    if (!placement || !kills || !deaths || scoreA === undefined || scoreB === undefined) {
      return res.status(400).json({ error: 'Missing required result fields' });
    }

    const match = db.prepare(`
      SELECT m.*, t.game_id
      FROM matches m
      JOIN tournaments t ON m.tournament_id = t.id
      WHERE m.id = ?
    `).get(matchId);
    if (!match) {
      return res.status(404).json({ error: 'Match not found' });
    }

    if (match.status !== 'verified' && match.status !== 'live') {
      return res.status(400).json({ error: 'Match not ready for results' });
    }

    const now = isoNow();

    const participantA = db.prepare(`SELECT id FROM match_participants WHERE match_id = ? AND side = 'a'`).get(matchId);
    if (!participantA) {
      return res.status(404).json({ error: 'Participant A not found' });
    }

    db.prepare(`
      INSERT INTO results (match_id, match_participant_id, placement, kills, deaths, score, is_winner, notes,
                           status, submitted_by_user_id, submitted_at, created_at, updated_at)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'verified', ?, ?, ?, ?)
    `).run(
      matchId,
      participantA.id,
      placement,
      kills,
      deaths,
      scoreA,
      scoreA > scoreB ? 1 : 0,
      notes || 'Match result submitted',
      req.user.sub,
      now,
      now,
      now,
    );

    const participantB = db.prepare(`SELECT id FROM match_participants WHERE match_id = ? AND side = 'b'`).get(matchId);
    if (participantB) {
      db.prepare(`
        INSERT INTO results (match_id, match_participant_id, placement, kills, deaths, score, is_winner, notes,
                             status, submitted_by_user_id, submitted_at, created_at, updated_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'verified', ?, ?, ?, ?)
      `).run(
        matchId,
        participantB.id,
        placement,
        0,
        0,
        scoreB,
        scoreB > scoreA ? 1 : 0,
        notes || 'Match result submitted',
        req.user.sub,
        now,
        now,
        now,
      );
    }

    if (scoreA > scoreB) {
      db.prepare(`
        UPDATE matches
        SET status = 'verified', winner_type = 'player', winner_user_id = ?, updated_at = ?
        WHERE id = ?
      `).run(match.player_a_user_id, now, matchId);
    }

    computeLeaderboards(match.game_id);

    return res.status(201).json({ message: 'Results submitted successfully' });
  } catch (err) {
    console.error('match results error:', err);
    return res.status(500).json({ error: 'Failed to submit results' });
  }
});

module.exports = router;
