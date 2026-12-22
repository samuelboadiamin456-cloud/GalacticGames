const bcrypt = require('bcryptjs');
const { db } = require('./db');

const DEMO_PASSWORD = 'Galactic#2026';

const iso = (ms) => new Date(Date.now() + ms).toISOString();
const ago = (minutes) => new Date(Date.now() - minutes * 60_000).toISOString();

const PLAYER_DEFS = [
  { email: 'kai@galactic.gg', username: 'Kai', displayName: 'Kai (Atlas)', country: 'US', ign: 'AtlasStrike', xnid: 'Atlas', role: 'IGL', rank: 'ELO 2680', bio: 'IGL. Controls rotations and pushes late.' },
  { email: 'nadia@galactic.gg', username: 'Nadia', displayName: 'Nadia (Ghostline)', country: 'GB', ign: 'Ghostline', xnid: 'NadiaG', role: 'Sniper', rank: 'ELO 2540', bio: 'Longest-range anchor in the squad.' },
  { email: 'tomas@galactic.gg', username: 'Tomas', displayName: 'Tomas (Vanta)', country: 'PL', ign: 'Vanta', xnid: 'TomasV', role: 'Rusher', rank: 'ELO 2410', bio: 'Entry fragger, opens every site.' },
  { email: 'mia@galactic.gg', username: 'Mia', displayName: 'Mia (Zephyr)', country: 'CA', ign: 'Zephyr', xnid: 'MiaZ', role: 'Support', rank: 'ELO 2380', bio: 'Rescue specialist and anchor.' },
  { email: 'dante@galactic.gg', username: 'Dante', displayName: 'Dante (Reaper)', country: 'BR', ign: 'Reaper', xnid: 'DanteR', role: 'Rusher', rank: 'ELO 2290', bio: 'Hard-liner who only plays hot drops.' },
  { email: 'ivy@galactic.gg', username: 'Ivy', displayName: 'Ivy (Nova)', country: 'JP', ign: 'Nova', xnid: 'IvyN', role: 'Flex', rank: 'ELO 2150', bio: 'Adapts between support and sniper.' },
  { email: 'ron@galactic.gg', username: 'Ron', displayName: 'Ron (Ironclad)', country: 'US', ign: 'Ironclad', xnid: 'RonI', role: 'Sniper', rank: 'ELO 2080', bio: 'Three years in squad extraction.' },
  { email: 'len@galactic.gg', username: 'Len', displayName: 'Len (Pulse)', country: 'DE', ign: 'Pulse', xnid: 'LenP', role: 'Flex', rank: 'ELO 1970', bio: 'Fresh, ranked series player.' },
  { email: 'sora@galactic.gg', username: 'Sora', displayName: 'Sora (Orbit)', country: 'JP', ign: 'Orbit', xnid: 'SoraO', role: 'IGL', rank: 'ELO 1880', bio: 'Tactical IGL for smaller squads.' },
  { email: 'axel@galactic.gg', username: 'Axel', displayName: 'Axel (Havoc)', country: 'SE', ign: 'Havoc', xnid: 'AxelH', role: 'Rusher', rank: 'ELO 1760', bio: 'Aggressive entry player.' },
  { email: 'zara@galactic.gg', username: 'Zara', displayName: 'Zara (Lumen)', country: 'NL', ign: 'Lumen', xnid: 'ZaraL', role: 'Support', rank: 'ELO 1650', bio: 'Patch coach turned competitor.' },
  { email: 'ivo@galactic.gg', username: 'Ivo', displayName: 'Ivo (Cinder)', country: 'HR', ign: 'Cinder', xnid: 'IvoC', role: 'Sniper', rank: 'ELO 1580', bio: 'Marksman with a heavy schedule.' },
  { email: 'lina@galactic.gg', username: 'Lina', displayName: 'Lina (Drift)', country: 'SE', ign: 'Drift', xnid: 'LinaD', role: 'Flex', rank: 'ELO 1490', bio: 'Rides the edge of the drop map.' },
  { email: 'marcus@galactic.gg', username: 'Marcus', displayName: 'Marcus (Onyx)', country: 'US', ign: 'Onyx', xnid: 'MarcusO', role: 'Rusher', rank: 'ELO 1420', bio: 'Breach specialist.' },
  { email: 'nina@galactic.gg', username: 'Nina', displayName: 'Nina (Ripple)', country: 'AU', ign: 'Ripple', xnid: 'NinaR', role: 'Support', rank: 'ELO 1350', bio: 'Support player, late-game anchor.' },
  { email: 'viktor@galactic.gg', username: 'Viktor', displayName: 'Viktor (Static)', country: 'RU', ign: 'Static', xnid: 'ViktorS', role: 'Sniper', rank: 'ELO 1280', bio: 'Long range, low flash.' },
  { email: 'amara@galactic.gg', username: 'Amara', displayName: 'Amara (Ember)', country: 'NG', ign: 'Ember', xnid: 'AmaraE', role: 'Rusher', rank: 'ELO 1210', bio: 'Aggressive first contact.' },
  { email: 'leo@galactic.gg', username: 'Leo', displayName: 'Leo (Halo)', country: 'MX', ign: 'Halo', xnid: 'LeoH', role: 'Flex', rank: 'ELO 1140', bio: 'Adaptive, playmaking.' },
  { email: 'ines@galactic.gg', username: 'Ines', displayName: 'Ines (Quill)', country: 'ES', ign: 'Quill', xnid: 'InesQ', role: 'Sniper', rank: 'ELO 1080', bio: 'Patient, precise.' },
  { email: 'omar@galactic.gg', username: 'Omar', displayName: 'Omar (Zephyr 2)', country: 'EG', ign: 'OmarO', xnid: 'OmarO', role: 'Support', rank: 'ELO 1020', bio: 'Squad utility player.' },
];

const ADMIN_DEF = {
  email: 'admin@galactic.gg', username: 'Admin', displayName: 'Mara Voss', role: 'admin',
  country: 'DE', rank: 'ELO 2410', bio: 'Tournament director and former pro IGL.',
};

const TEAM_DEFS = [
  { name: 'Ghostline Syndicate', tag: 'GHS', region: 'EMEA', members: ['Kai', 'Nadia', 'Tomas', 'Mia'] },
  { name: 'Iron Reapers', tag: 'IRP', region: 'LATAM', members: ['Dante', 'Ivy', 'Ron', 'Sora'] },
  { name: 'Pulse Squadron', tag: 'PLS', region: 'NA', members: ['Mia', 'Len', 'Axel', 'Zara'] },
  { name: 'Nova Esports', tag: 'NOV', region: 'APAC', members: ['Ivy', 'Nadia', 'Tomas', 'Dante'] },
];

const TOURNAMENT_DEFS = [
  {
    slug: 'blood-strike-squad-rising-2026',
    name: 'Blood Strike: Squad Rising 2026',
    description: 'A 16-player squad championship. Single elimination across four rounds, air drop at round three.',
    type: 'open', format: 'squad', maxParticipants: 32, maxTeams: 16,
    prize: 'USD 12,000 + 120,000 in-game currency',
    rules: 'Squads of four. One elimination per player per round. Screen recording or match replay required for verification.',
    mapName: 'Haven', modeName: 'Squad', roundsCount: 4, status: 'completed', visibility: 'public',
    organizer: 'Admin', createdAtMinutesAgo: 4000, participantCount: 16, completed: true,
    registrationOffsetMs: -40 * 3600e3,
    startOffsetMs: -26 * 3600e3,
    endOffsetMs: -12 * 3600e3,
  },
  {
    slug: 'blood-strike-open-cup-season-7',
    name: 'Blood Strike Open Cup — Season 7',
    description: 'Open registration 32-player squad cup. Online, best-of-one rounds, live lobby.',
    type: 'open', format: 'squad', maxParticipants: 32, maxTeams: 16,
    prize: 'USD 4,000 + 40,000 in-game currency',
    rules: 'Squads of four. Winner advances by placement and kills.',
    mapName: 'Rift', modeName: 'Squad', roundsCount: 4, status: 'live', visibility: 'public',
    organizer: 'Admin', createdAtMinutesAgo: 2000, participantCount: 16, live: true,
    registrationOffsetMs: -30 * 3600e3,
    startOffsetMs: 0,
    endOffsetMs: 12 * 3600e3,
  },
  {
    slug: 'atlas-registration-open',
    name: 'Atlas Presents: Solo Showdown',
    description: 'Solo 64-player battle royale cup. Solo entries, sniper-heavy map.',
    type: 'invitational', format: 'solo', maxParticipants: 64, maxTeams: 0,
    prize: 'USD 2,500 + 25,000 in-game currency',
    rules: 'Solo entries. One life per player. Regeneration points awarded by placement.',
    mapName: 'Cascade', modeName: 'Solo', roundsCount: 6, status: 'registration_open', visibility: 'public',
    organizer: 'Kai', createdAtMinutesAgo: 120, participantCount: 12,
    registrationOffsetMs: 18 * 3600e3,
    startOffsetMs: 24 * 3600e3,
    endOffsetMs: 48 * 3600e3,
  },
  {
    slug: 'ghostline-invitational',
    name: 'Ghostline Invitational',
    description: 'Closed 8-team invitation cup for registered squads.',
    type: 'invitational', format: 'squad', maxParticipants: 32, maxTeams: 8,
    prize: 'USD 8,000',
    rules: 'Invitation only. Team size fixed at four.',
    mapName: 'Haven', modeName: 'Squad', roundsCount: 4, status: 'registration_closed', visibility: 'public',
    organizer: 'Admin', createdAtMinutesAgo: 600, participantCount: 8,
    registrationOffsetMs: -123 * 3600e3,
    startOffsetMs: 120 * 3600e3,
    endOffsetMs: 144 * 3600e3,
  },
  {
    slug: 'pilot-cup-draft',
    name: 'Pilot Cup — Draft Session',
    description: 'Private draft cup for a demo group of eight squads.',
    type: 'open', format: 'squad', maxParticipants: 32, maxTeams: 8,
    prize: 'USD 1,000',
    rules: 'Private draft cup for a demo group of eight squads.',
    mapName: 'Rift', modeName: 'Squad', roundsCount: 4, status: 'draft', visibility: 'private',
    organizer: 'Admin', createdAtMinutesAgo: 30, participantCount: 0,
    registrationOffsetMs: -24 * 3600e3,
    startOffsetMs: 300 * 3600e3,
    endOffsetMs: 324 * 3600e3,
  },
];

const ROUND_NAMES = ['Round of 16', 'Quarter Finals', 'Semi Finals', 'Final', 'Final', 'Final'];

async function insertUser(def, role) {
  const t = new Date().toISOString();
  const passwordHash = bcrypt.hashSync(DEMO_PASSWORD, 10);
  const result = await db.query(
    `INSERT INTO users (email, username, password_hash, display_name, role, status, created_at, updated_at)
     VALUES ($1, $2, $3, $4, $5, 'active', $6, $7) RETURNING id`,
    [def.email, def.username, passwordHash, def.displayName, role, t, t]
  );
  const userId = Number(result.rows[0].id);

  await db.query(
    `INSERT INTO profiles (user_id, country, bio, blood_strike_ign, xnid, player_role, rank, statistics, created_at, updated_at)
     VALUES ($1, $2, $3, $4, $5, $6, $7, '{}', $8, $9)`,
    [userId, def.country || null, def.bio || null, def.ign || null, def.xnid || null,
      role === 'admin' ? null : def.role, def.rank, t, t]
  );
  return userId;
}

async function tournamentId(t) {
  const createdAt = iso(-(t.createdMinutesAgo || 60) * 60_000);
  const result = await db.query(
    `INSERT INTO tournaments
      (game_id, slug, name, description, banner_url, type, format, max_participants, max_teams,
       registration_deadline, start_at, end_at, entry_requirements, prize, rules, map_name, mode_name,
       scoring_config, rounds_count, status, visibility, organizer_user_id, cancelled_reason, created_at, updated_at)
     VALUES ($1, $2, $3, $4, NULL, $5, $6, $7, $8, $9, $10, $11, '{}', $12, $13, $14, $15, $16, $17, $18, $19, $20, NULL, $21, $22) RETURNING id`,
    [t.gameId, t.slug, t.name, t.description, t.type, t.format, t.maxParticipants, t.maxTeams,
      iso(t.registrationOffsetMs), iso(t.startOffsetMs), iso(t.endOffsetMs), t.prize, t.rules,
      t.mapName || null, t.modeName || null,
      JSON.stringify({ placementPoints: { 1: 100, 2: 80, 3: 70, 4: 60, 5: 50 }, killPoints: 5 }),
      t.roundsCount, t.status, t.visibility || 'public',
      t.organizerId, createdAt, createdAt]
  );
  return Number(result.rows[0].id);
}

async function addParticipants(tid, playerIds) {
  playerIds.slice(0, 32).forEach(async (userId, i) => {
    await db.query(
      `INSERT INTO tournament_participants (tournament_id, user_id, status, joined_at, seeded_position) VALUES ($1, $2, 'registered', $3, $4)`,
      [tid, userId, ago(i * 7 + 100), i + 1]
    );
  });
}

async function addRound(tid, number, name, status) {
  const result = await db.query(
    `INSERT INTO rounds (tournament_id, round_number, name, status, created_at) VALUES ($1, $2, $3, $4, $5) RETURNING id`,
    [tid, number, name, status, ago(1000)]
  );
  return Number(result.rows[0].id);
}

async function insertMatch(tid, rid, round, number, a, b, status, scheduledAt, winnerType, winnerUserId, scoreA, scoreB, instructions, verifiedByUserId, verifiedAt, createdAt, updatedAt) {
  const result = await db.query(
    `INSERT INTO matches (tournament_id, round_id, round_number, match_number, player_a_user_id, player_b_user_id,
       status, scheduled_at, winner_type, winner_user_id, score_a, score_b, instructions,
       verified_by_user_id, verified_at, created_at, updated_at)
     VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15, $16, $17) RETURNING id`,
    [tid, rid, round, number, a, b, status, scheduledAt, winnerType, winnerUserId, scoreA, scoreB, instructions,
      verifiedByUserId, verifiedAt, createdAt, updatedAt]
  );
  return Number(result.rows[0].id);
}

async function insertParticipant(matchId, userId, side, status) {
  const result = await db.query(
    `INSERT INTO match_participants (match_id, user_id, team_id, side, status) VALUES ($1, $2, NULL, $3, $4) RETURNING id`,
    [matchId, userId, side, status]
  );
  return Number(result.rows[0].id);
}

async function insertResult(matchId, matchParticipantId, placement, kills, deaths, score, isWinner, notes, submittedByUserId, submittedAt, createdAt, updatedAt) {
  await db.query(
    `INSERT INTO results (match_id, match_participant_id, placement, kills, deaths, score, is_winner, notes,
       status, submitted_by_user_id, submitted_at, created_at, updated_at)
     VALUES ($1, $2, $3, $4, $5, $6, $7, $8, 'verified', $9, $10, $11, $12)`,
    [matchId, matchParticipantId, placement, kills, deaths, score, isWinner, notes, submittedByUserId, submittedAt, createdAt, updatedAt]
  );
}

/** Creates a finished, verified 1v1 match and its verified result. */
async function verifiedMatch(tid, rid, round, number, a, b, scoreA, scoreB, winner, { killsA = 12, killsB = 9, minutesAgo = 90, adminId } = {}) {
  const m = await insertMatch(
    tid, rid, round, number, a, b, 'verified',
    iso(-minutesAgo * 60_000), 'player', winner, scoreA, scoreB,
    'Offline server match.',
    adminId, iso(-(minutesAgo - 5) * 60_000), iso(-minutesAgo * 60_000), iso(-(minutesAgo - 5) * 60_000)
  );

  const winnerSide = a === winner ? 'a' : 'b';

  for (const side of ['a', 'b']) {
    const uid = side === 'a' ? a : b;
    const mp = await insertParticipant(m, uid, side, 'verified');
    const kills = side === 'a' ? killsA : killsB;
    const death = 4;
    await insertResult(
      m, mp, side === winnerSide ? 1 : 2, kills, death, side === 'a' ? scoreA : scoreB, side === winnerSide ? 1 : 0,
      'Verified by host.', adminId, iso(-(minutesAgo - 4) * 60_000), iso(-(minutesAgo - 4) * 60_000), iso(-(minutesAgo - 4) * 60_000)
    );
  }
  return m;
}

async function seed() {
  const existing = (await db.get('SELECT COUNT(*) AS n FROM users')).n;
  if (existing > 0) {
    console.log('[seed] database already contains data, skipping seed');
    return false;
  }

  const result = await db.query(
    `INSERT INTO games (slug, name, description, logo_url, modes, formats, status, created_at)
     VALUES ($1, $2, $3, NULL, $4, '["solo","duo","squad"]', 'active', $5) RETURNING id`,
    ['blood-strike', 'Blood Strike', 'Battle Royale shooters with a squad extraction loop, air drops and elimination stages.', JSON.stringify(['Solo', 'Duo', 'Squad', 'Duo Battle Royale']), ago(90 * 24 * 60)]
  );
  const gameId = Number(result.rows[0].id);

  for (const [name, slug] of [['Squad', 'squad'], ['Duo', 'duo'], ['Solo', 'solo']]) {
    await db.query(`INSERT INTO game_modes (game_id, name, slug) VALUES ($1, $2, $3)`, [gameId, name, slug]);
  }

  const users = {};
  users.Admin = await insertUser(ADMIN_DEF, 'admin');
  for (const p of PLAYER_DEFS) {
    users[p.username] = await insertUser(p, 'player');
  }

  for (const t of TEAM_DEFS) {
    const result2 = await db.query(
      `INSERT INTO teams (name, slug, tag, description, region, owner_user_id, created_at, updated_at)
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8) RETURNING id`,
      [
        t.name,
        `${t.tag.toLowerCase()}-${Date.now().toString(36)}`,
        t.tag,
        `${t.tag} — competing in Blood Strike squad league.`,
        t.region,
        users[t.members[0]],
        ago(60 * 24 * 60),
        ago(60 * 24 * 60)
      ]
    );
    const id = Number(result2.rows[0].id);
    t.members.forEach(async (member, i) => {
      await db.query(`INSERT INTO team_members (team_id, user_id, role, joined_at) VALUES ($1, $2, $3, $4)`,
        [id, users[member], i === 0 ? 'owner' : ['manager', 'captain', 'member'][i - 1] || 'member', ago(60 * 24 * 60)]);
    });
  }

  const playerIds = PLAYER_DEFS.map((p) => users[p.username]);
  const tournaments = [];

  for (const def of TOURNAMENT_DEFS) {
    const organizerId = users[def.organizer];
    const tid = await tournamentId({
      ...def,
      gameId,
      organizerId,
      createdMinutesAgo: def.createdMinutesAgo,
    });
    tournaments.push({ ...def, id: tid });

    if (def.participantCount > 0) await addParticipants(tid, playerIds.slice(0, def.participantCount));
  }

  const completed = tournaments[0];
  const live = tournaments[1];
  const registrationOpen = tournaments[2];
  const registrationClosed = tournaments[3];

  if (completed.completed) {
    const roundIds = [1, 2, 3, 4].map((n) => addRound(completed.id, n, ROUND_NAMES[n - 1], 'completed'));
    const bracketSeeds = playerIds.slice(0, 16);
    let advance = bracketSeeds;
    for (let r = 0; r < roundIds.length; r++) {
      const rid = await roundIds[r];
      const next = [];
      for (let i = 0; i < advance.length / 2; i++) {
        const a = advance[i * 2];
        const b = advance[i * 2 + 1];
        const winner = i % 2 === 0 ? a : b;
        const scoreA = i % 2 === 0 ? 1800 + i * 120 : 1700 + i * 120;
        const scoreB = i % 2 === 0 ? 1700 + i * 120 : 1800 + i * 120;
        await verifiedMatch(completed.id, rid, r + 1, i + 1, a, b, scoreA, scoreB, winner, { minutesAgo: 220 - i * 35, adminId: users.Admin });
        next.push(winner);
      }
      advance = next;
    }
  }

  if (live.live) {
    const rounds = [1, 2, 3, 4].map((n) => addRound(live.id, n, ROUND_NAMES[n - 1], n === 1 ? 'active' : 'pending'));
    const r1 = await rounds[0];
    const players = playerIds.slice(0, 16);
    for (let i = 0; i < 8; i++) {
      const a = players[i * 2];
      const b = players[i * 2 + 1];
      const status = i < 3 ? 'verified' : i === 3 ? 'awaiting_results' : 'live';
      const winner = i % 2 === 0 ? a : b;
      const scoreA = i % 2 === 0 ? 1200 + i * 150 : 1100 + i * 150;
      const scoreB = i % 2 === 0 ? 1100 + i * 150 : 1200 + i * 150;
      const m = await insertMatch(
        live.id, r1, 1, i + 1, a, b, status,
        iso(-(6 - i) * 3_600_000),
        status === 'verified' ? 'player' : null,
        status === 'verified' ? winner : null,
        status === 'verified' ? scoreA : null,
        status === 'verified' ? scoreB : null,
        status === 'live' ? 'Room A — drop is live.' : null,
        status === 'verified' ? users.Admin : null,
        status === 'verified' ? iso(-(90 + i * 5) * 60_000) : null,
        iso(-1000 + i * 10), iso(-1000 + i * 10)
      );

      for (const side of ['a', 'b']) {
        const uid = side === 'a' ? a : b;
        await insertParticipant(m, uid, side, status === 'verified' ? 'verified' : 'pending');
        if (status === 'verified') {
          const winnerSide = a === winner ? 'a' : 'b';
          const score = side === winnerSide ? scoreA : scoreB;
          const mpResult = await db.query(`SELECT id FROM match_participants WHERE match_id = $1 AND user_id = $2`, [m, uid]);
          await insertResult(
            m, Number(mpResult.rows[0].id),
            side === winnerSide ? 1 : 2, side === winnerSide ? 14 : 9, 3, score, side === winnerSide ? 1 : 0,
            'Verified.', users.Admin, iso(-(89 + i * 5) * 60_000), iso(-(89 + i * 5) * 60_000), iso(-(89 + i * 5) * 60_000)
          );
        }
      }
      if (status === 'live' || status === 'awaiting_results') {
        await db.query(`INSERT INTO match_rooms (match_id, room_id, room_password, instructions, created_at, updated_at) VALUES ($1, $2, $3, $4, $5, $6)`,
          [m, `ROOM-${1000 + i}`, `room${1000 + i}`, status === 'live' ? 'Room A — drop is live.' : 'Results pending.', iso(-60 * 60_000), iso(-60 * 60_000)]);
      }
    }
  }

  if (registrationOpen.participantCount > 0) {
    await addRound(registrationOpen.id, 1, 'Group Stage', 'pending');
    await addRound(registrationOpen.id, 2, 'Round of 16', 'pending');
  }
  if (registrationClosed.participantCount > 0) {
    await addRound(registrationClosed.id, 1, 'Round of 16', 'pending');
  }

  await computeLeaderboards(gameId);

  await db.query(`INSERT INTO announcements (tournament_id, author_user_id, body, created_at) VALUES ($1, $2, $3, $4)`,
    [live.id, users.Admin, 'Open Cup is live. Check the lobby for room assignments and start times.', ago(1000)]);
  await db.query(`INSERT INTO announcements (tournament_id, author_user_id, body, created_at) VALUES ($1, $2, $3, $4)`,
    [completed.id, users.Admin, 'Squad Rising has concluded. Final standings are on the tournament page.', ago(24 * 60)]);

  console.log('[seed] inserted game, 21 users, 4 teams, 5 tournaments, matches, results, leaderboards');
  return true;
}

/** Recomputes global/game/monthly leaderboard rows from verified results. */
async function computeLeaderboards(gameId) {
  const rows = await db.all(
    `SELECT r.match_id, r.score, r.placement, r.kills, r.deaths, mp.user_id
     FROM results r
     JOIN match_participants mp ON mp.id = r.match_participant_id
     JOIN matches m ON m.id = r.match_id
     WHERE r.status = 'verified'`
  );

  const agg = new Map();
  for (const row of rows) {
    const entry = agg.get(row.user_id) || { points: 0, matches: 0, wins: 0, kills: 0, deaths: 0, placements: [] };
    const scoringRow = await db.get('SELECT scoring_config FROM tournaments WHERE id = $1',
      (await db.get('SELECT tournament_id FROM matches WHERE id = $1', [row.match_id])).tournament_id
    );
    let placementPoints = 0;
    let killPoints = 5;
    try {
      const cfg = JSON.parse(scoringRow?.scoring_config || '{}');
      placementPoints = Number(cfg.placementPoints?.[String(row.placement)] ?? 0);
      killPoints = Number(cfg.killPoints ?? 5);
    } catch { /* ignore malformed config */ }
    entry.points += placementPoints + row.kills * killPoints;
    entry.matches += 1;
    entry.kills += row.kills;
    entry.deaths += row.deaths;
    entry.placements.push(row.placement || 2);
    if (row.placement === 1) entry.wins += 1;
    agg.set(row.user_id, entry);
  }

  const week = new Date();
  const day = week.getUTCDay();
  const diff = day === 0 ? -6 : 1 - day;
  week.setUTCDate(week.getUTCDate() + diff);
  week.setUTCHours(0, 0, 0, 0);
  const weekStart = week.toISOString().slice(0, 10);
  const updatedAt = new Date().toISOString();

  for (const [userId, e] of agg) {
    const winRate = e.matches ? e.wins / e.matches : 0;
    const avgPlacement = e.placements.reduce((s, p) => s + p, 0) / e.placements.length;
    for (const scope of ['global', 'game']) {
      await db.query(
        `INSERT INTO leaderboard_entries
          (scope, game_id, tournament_id, team_id, user_id, period, week_start, points, matches_played, wins, losses, kills, deaths, win_rate, avg_placement, updated_at)
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15, $16)
         ON CONFLICT(scope, game_id, tournament_id, team_id, user_id, period, week_start) DO UPDATE SET
           points = excluded.points, matches_played = excluded.matches_played, wins = excluded.wins,
           losses = excluded.losses, kills = excluded.kills, deaths = excluded.deaths,
           win_rate = excluded.win_rate, avg_placement = excluded.avg_placement, updated_at = excluded.updated_at`,
        [scope, gameId, null, null, userId, 'all_time', weekStart, e.points, e.matches, e.wins, e.matches - e.wins, e.kills, e.deaths, winRate, avgPlacement, updatedAt]
      );
    }
    await db.query(
      `INSERT INTO leaderboard_entries
        (scope, game_id, tournament_id, team_id, user_id, period, week_start, points, matches_played, wins, losses, kills, deaths, win_rate, avg_placement, updated_at)
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15, $16)
       ON CONFLICT(scope, game_id, tournament_id, team_id, user_id, period, week_start) DO UPDATE SET
         points = excluded.points, matches_played = excluded.matches_played, wins = excluded.wins,
         losses = excluded.losses, kills = excluded.kills, deaths = excluded.deaths,
         win_rate = excluded.win_rate, avg_placement = excluded.avg_placement, updated_at = excluded.updated_at`,
      ['game', gameId, null, null, userId, 'monthly', weekStart, e.points, e.matches, e.wins, e.matches - e.wins, e.kills, e.deaths, winRate, avgPlacement, updatedAt]
    );
  }
}

module.exports = { seed, DEMO_PASSWORD, computeLeaderboards };
