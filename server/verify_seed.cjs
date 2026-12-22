const { db } = require('./src/db/db');
const { seed, DEMO_PASSWORD } = require('./src/db/seed');
const { migrate } = require('./src/db/db');

migrate();
seed();

const tables = ['users', 'profiles', 'games', 'game_modes', 'teams', 'team_members', 'tournaments', 'tournament_participants', 'rounds', 'matches', 'match_participants', 'results', 'match_rooms', 'leaderboard_entries', 'announcements', 'notifications', 'audit_log', 'schema_migrations', 'disputes', 'evidence', 'invitations'];
for (const t of tables) {
  try {
    const n = db.prepare(`SELECT COUNT(*) AS n FROM ${t}`).get().n;
    console.log(`${t.padEnd(24)} ${n}`);
  } catch (e) {
    console.log(`${t.padEnd(24)} ERROR ${e.message}`);
  }
}

const demo = db.prepare("SELECT id FROM users WHERE username = 'Admin'").get();
console.log('Admin user exists:', !!demo);
console.log('DEMO_PASSWORD:', DEMO_PASSWORD);

db.close();
