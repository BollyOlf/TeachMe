import { Capacitor } from '@capacitor/core';
import {
  CapacitorSQLite,
  SQLiteConnection,
  type SQLiteDBConnection,
} from '@capacitor-community/sqlite';

import { LESSONS, QUIZZES, SEED_VERSION, SERIES, SERIE_SUBJECTS, SUBJECTS, TIPS } from '@/data/seed';

// Nouveau nom = base neuve (l'ancienne base de test n'est plus utilisée)
const DB_NAME = 'cap_lycee_v2';
const isWeb = Capacitor.getPlatform() === 'web';

const sqlite = new SQLiteConnection(CapacitorSQLite);
let db: SQLiteDBConnection | null = null;

export type Stmt = { statement: string; values: unknown[] };

const SCHEMA = `
CREATE TABLE IF NOT EXISTS meta (key TEXT PRIMARY KEY NOT NULL, value TEXT);

CREATE TABLE IF NOT EXISTS profile (
  id INTEGER PRIMARY KEY CHECK (id = 1),
  prenom TEXT,
  serie_id TEXT,
  daily_goal INTEGER NOT NULL DEFAULT 30,
  onboarded INTEGER NOT NULL DEFAULT 0
);
INSERT OR IGNORE INTO profile (id) VALUES (1);

-- Contenu (identique à Supabase, rechargé par la synchronisation)
CREATE TABLE IF NOT EXISTS series (id TEXT PRIMARY KEY NOT NULL, label TEXT NOT NULL, icon TEXT NOT NULL, tint TEXT NOT NULL, position INTEGER NOT NULL DEFAULT 0);
CREATE TABLE IF NOT EXISTS subjects (id TEXT PRIMARY KEY NOT NULL, name TEXT NOT NULL, icon TEXT NOT NULL, tint TEXT NOT NULL, position INTEGER NOT NULL DEFAULT 0);
CREATE TABLE IF NOT EXISTS serie_subjects (serie_id TEXT NOT NULL, subject_id TEXT NOT NULL, position INTEGER NOT NULL DEFAULT 0, PRIMARY KEY (serie_id, subject_id));
CREATE TABLE IF NOT EXISTS lessons (id TEXT PRIMARY KEY NOT NULL, subject_id TEXT NOT NULL, chapter INTEGER NOT NULL, title TEXT NOT NULL, summary TEXT NOT NULL DEFAULT '', duration_min INTEGER NOT NULL DEFAULT 10, content TEXT NOT NULL DEFAULT '[]');
CREATE TABLE IF NOT EXISTS quizzes (id TEXT PRIMARY KEY NOT NULL, subject_id TEXT NOT NULL, title TEXT NOT NULL);
CREATE TABLE IF NOT EXISTS questions (id TEXT PRIMARY KEY NOT NULL, quiz_id TEXT NOT NULL, position INTEGER NOT NULL DEFAULT 0, prompt TEXT NOT NULL, options TEXT NOT NULL, answer_index INTEGER NOT NULL, explanation TEXT NOT NULL DEFAULT '');
CREATE TABLE IF NOT EXISTS tips (id TEXT PRIMARY KEY NOT NULL, title TEXT NOT NULL, body TEXT NOT NULL, category TEXT NOT NULL DEFAULT '');

-- Données de l'élève (jamais écrasées par la synchronisation)
CREATE TABLE IF NOT EXISTS lesson_progress (lesson_id TEXT PRIMARY KEY NOT NULL, progress INTEGER NOT NULL DEFAULT 0, done INTEGER NOT NULL DEFAULT 0, updated_at INTEGER NOT NULL);
CREATE TABLE IF NOT EXISTS quiz_results (id INTEGER PRIMARY KEY AUTOINCREMENT, quiz_id TEXT NOT NULL, score INTEGER NOT NULL, total INTEGER NOT NULL, taken_at INTEGER NOT NULL);
CREATE TABLE IF NOT EXISTS study_log (day TEXT PRIMARY KEY NOT NULL, minutes INTEGER NOT NULL DEFAULT 0);

CREATE TABLE IF NOT EXISTS cache (key TEXT PRIMARY KEY NOT NULL, value TEXT NOT NULL, updated_at INTEGER NOT NULL);
`;

export const CONTENT_TABLES = ['series', 'subjects', 'serie_subjects', 'lessons', 'quizzes', 'questions', 'tips'] as const;

function seedStatements(): Stmt[] {
  const s: Stmt[] = CONTENT_TABLES.map((t) => ({ statement: `DELETE FROM ${t};`, values: [] }));
  for (const x of SERIES)
    s.push({ statement: 'INSERT INTO series (id, label, icon, tint, position) VALUES (?, ?, ?, ?, ?);', values: [x.id, x.label, x.icon, x.tint, x.position] });
  for (const x of SUBJECTS)
    s.push({ statement: 'INSERT INTO subjects (id, name, icon, tint, position) VALUES (?, ?, ?, ?, ?);', values: [x.id, x.name, x.icon, x.tint, x.position] });
  for (const [serie, subject, position] of SERIE_SUBJECTS)
    s.push({ statement: 'INSERT INTO serie_subjects (serie_id, subject_id, position) VALUES (?, ?, ?);', values: [serie, subject, position] });
  for (const l of LESSONS)
    s.push({
      statement: 'INSERT INTO lessons (id, subject_id, chapter, title, summary, duration_min, content) VALUES (?, ?, ?, ?, ?, ?, ?);',
      values: [l.id, l.subject_id, l.chapter, l.title, l.summary, l.duration_min, JSON.stringify(l.content)],
    });
  for (const q of QUIZZES) {
    s.push({ statement: 'INSERT INTO quizzes (id, subject_id, title) VALUES (?, ?, ?);', values: [q.id, q.subject_id, q.title] });
    for (const x of q.questions)
      s.push({
        statement: 'INSERT INTO questions (id, quiz_id, position, prompt, options, answer_index, explanation) VALUES (?, ?, ?, ?, ?, ?, ?);',
        values: [x.id, q.id, x.position, x.prompt, JSON.stringify(x.options), x.answer_index, x.explanation],
      });
  }
  for (const t of TIPS)
    s.push({ statement: 'INSERT INTO tips (id, title, body, category) VALUES (?, ?, ?, ?);', values: [t.id, t.title, t.body, t.category] });
  s.push({ statement: 'INSERT OR REPLACE INTO meta (key, value) VALUES (?, ?);', values: ['content_source', `seed:${SEED_VERSION}`] });
  return s;
}

export async function initDb(): Promise<void> {
  if (db) return;

  if (isWeb) {
    const { defineCustomElements } = await import('jeep-sqlite/loader');
    defineCustomElements(window);
    document.body.appendChild(document.createElement('jeep-sqlite'));
    await customElements.whenDefined('jeep-sqlite');
    await sqlite.initWebStore();
  }

  const consistent = (await sqlite.checkConnectionsConsistency()).result;
  const exists = (await sqlite.isConnection(DB_NAME, false)).result;
  const conn =
    consistent && exists
      ? await sqlite.retrieveConnection(DB_NAME, false)
      : await sqlite.createConnection(DB_NAME, false, 'no-encryption', 1, false);

  await conn.open();
  await conn.execute(SCHEMA);
  db = conn;

  // Premier lancement (ou nouvelle version du contenu embarqué) : on remplit la base.
  // Si le contenu vient de Supabase ('remote'), on n'y touche pas.
  const source = await metaGet('content_source');
  if (!source || (source.startsWith('seed:') && source !== `seed:${SEED_VERSION}`)) {
    await batch(seedStatements());
  }
}

function need(): SQLiteDBConnection {
  if (!db) throw new Error('Base SQLite non initialisée');
  return db;
}

async function persist(): Promise<void> {
  if (isWeb) await sqlite.saveToStore(DB_NAME);
}

export async function all<T = Record<string, any>>(sql: string, params: unknown[] = []): Promise<T[]> {
  const res = await need().query(sql, params);
  return (res.values ?? []) as T[];
}

export async function run(sql: string, params: unknown[] = []): Promise<void> {
  await need().run(sql, params);
  await persist();
}

export async function batch(statements: Stmt[]): Promise<void> {
  await need().executeSet(statements, true);
  await persist();
}

export async function metaGet(key: string): Promise<string | null> {
  const rows = await all<{ value: string | null }>('SELECT value FROM meta WHERE key = ?;', [key]);
  return rows[0]?.value ?? null;
}

// --- Cache clé/valeur --------------------------------------------------------

export async function cacheSet(key: string, value: unknown): Promise<void> {
  await run('INSERT OR REPLACE INTO cache (key, value, updated_at) VALUES (?, ?, ?);', [key, JSON.stringify(value), Date.now()]);
}

export async function cacheGet<T>(key: string): Promise<T | null> {
  const rows = await all<{ value: string }>('SELECT value FROM cache WHERE key = ?;', [key]);
  return rows[0] ? (JSON.parse(rows[0].value) as T) : null;
}
