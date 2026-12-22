const SERVER_ROOT = 'C:/Users/Samuel Boadi/Desktop/Gaming-website-main';
const { db, migrate } = require(`${SERVER_ROOT}/server/src/db/db`);
const { seed } = require(`${SERVER_ROOT}/server/src/db/seed`);

(async () => {
  await migrate();
  await seed();
  const count = async (sql) => (await db.get(`SELECT COUNT(*) as cnt FROM (${sql}) t`))?.cnt ?? 0;
  console.log('users:', count(`SELECT COUNT(*) as cnt FROM users`));
  console.log('profiles:', count(`SELECT COUNT(*) as cnt FROM profiles`));
  console.log('games:', count(`SELECT COUNT(*) as cnt FROM games`));
  console.log('game_modes:', count(`SELECT COUNT(*) as cnt FROM game_modes`));
  console.log('teams:', count(`SELECT COUNT(*) as cnt FROM teams`));
  console.log('team_members:', count(`SELECT COUNT(*) as cnt FROM team_members`));
  console.log('tournaments:', count(`SELECT COUNT(*) as cnt FROM tournaments`));
  console.log('tournament_participants:', count(`SELECT COUNT(*) as cnt FROM tournament_participants`));
  console.log('rounds:', count(`SELECT COUNT(*) as cnt FROM rounds`));
  console.log('matches:', count(`SELECT COUNT(*) as cnt FROM matches`));
  console.log('match_participants:', count(`SELECT COUNT(*) as cnt FROM match_participants`));
  console.log('results:', count(`SELECT COUNT(*) as cnt FROM results`));
  console.log('match_rooms:', count(`SELECT COUNT(*) as cnt FROM match_rooms`));
  console.log('leaderboard_entries:', count(`SELECT COUNT(*) as cnt FROM leaderboard_entries`));
  console.log('announcements:', count(`SELECT COUNT(*) as cnt FROM announcements`));
})();
