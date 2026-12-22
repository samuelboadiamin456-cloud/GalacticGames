const path = require('path');
const fs = require('fs');
const Database = require('better-sqlite3');

const DATA_DIR = process.env.DATA_DIR || path.join(__dirname, '../../data');
const DB_FILE = process.env.DB_FILE || path.join(DATA_DIR, 'galactic.sqlite');

fs.mkdirSync(path.dirname(DB_FILE), { recursive: true });

const db = new Database(DB_FILE);
db.pragma('journal_mode = WAL');
db.pragma('foreign_keys = ON');
db.pragma('busy_timeout = 5000');

function migrate() {
  const dir = path.join(__dirname, 'migrations');
  fs.mkdirSync(dir, { recursive: true });
  const files = fs.readdirSync(dir).filter((f) => f.endsWith('.sql')).sort();

  const applied = db.prepare('SELECT name FROM schema_migrations').all().map((r) => r.name);
  const run = db.transaction((file) => {
    db.exec(fs.readFileSync(path.join(dir, file), 'utf8'));
    db.prepare('INSERT INTO schema_migrations (name, applied_at) VALUES (?, ?)').run(file, new Date().toISOString());
  });

  for (const file of files) {
    if (applied.includes(file)) continue;
    console.log(`[db] applying migration ${file}`);
    run(file);
  }
}

db.exec(`
  CREATE TABLE IF NOT EXISTS schema_migrations (
    name TEXT PRIMARY KEY,
    applied_at TEXT NOT NULL
  );
`);

migrate();

module.exports = { db, DB_FILE, migrate };