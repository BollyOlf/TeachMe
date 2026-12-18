import { all, batch, cacheGet, cacheSet, run } from './db';

import type {
  Account, DayStat, LessonFull, LessonItem, Profile, Question, QuizFull, QuizItem, SerieItem, Stats, SubjectItem, Tip,
} from '@/data/types';

// --- Dates ------------------------------------------------------------------

export function dayKey(d: Date = new Date()): string {
  const m = String(d.getMonth() + 1).padStart(2, '0');
  const day = String(d.getDate()).padStart(2, '0');
  return `${d.getFullYear()}-${m}-${day}`;
}

// --- Profil -----------------------------------------------------------------

export async function getProfile(): Promise<Profile> {
  const r = (await all('SELECT prenom, serie_id, daily_goal, onboarded FROM profile WHERE id = 1;'))[0];
  return {
    prenom: r?.prenom?.trim() || null,
    serie_id: r?.serie_id || null,
    daily_goal: r?.daily_goal ?? 30,
    onboarded: !!r?.onboarded,
  };
}

export async function updateProfile(patch: Partial<Profile>): Promise<void> {
  const sets: string[] = [];
  const values: unknown[] = [];
  if (patch.prenom !== undefined) { sets.push('prenom = ?'); values.push(patch.prenom?.trim() ?? null); }
  if (patch.serie_id !== undefined) { sets.push('serie_id = ?'); values.push(patch.serie_id); }
  if (patch.daily_goal !== undefined) { sets.push('daily_goal = ?'); values.push(patch.daily_goal); }
  if (patch.onboarded !== undefined) { sets.push('onboarded = ?'); values.push(patch.onboarded ? 1 : 0); }
  if (!sets.length) return;
  await run(`UPDATE profile SET ${sets.join(', ')} WHERE id = 1;`, values);
}

/** Efface la progression et le profil (le contenu des cours est conservé). */
export async function resetAll(): Promise<void> {
  await batch([
    { statement: 'DELETE FROM lesson_progress;', values: [] },
    { statement: 'DELETE FROM quiz_results;', values: [] },
    { statement: 'DELETE FROM study_log;', values: [] },
    { statement: 'DELETE FROM cache;', values: [] },
    { statement: 'UPDATE profile SET prenom = NULL, serie_id = NULL, daily_goal = 30, onboarded = 0 WHERE id = 1;', values: [] },
  ]);
}

// --- Compte et photo de profil ------------------------------------------------

const ACCOUNT_KEY = 'account';
const PHOTO_KEY = 'profile_photo';

export async function getAccount(): Promise<Account> {
  const a = await cacheGet<Partial<Account>>(ACCOUNT_KEY);
  return {
    activated: !!a?.activated,
    method: a?.method === 'phone' ? 'phone' : 'email',
    identifier: a?.identifier ?? '',
  };
}

export async function saveAccount(account: Account): Promise<void> {
  await cacheSet(ACCOUNT_KEY, account);
}

export async function getProfilePhoto(): Promise<string | null> {
  return cacheGet<string>(PHOTO_KEY);
}

export async function saveProfilePhoto(dataUrl: string | null): Promise<void> {
  await cacheSet(PHOTO_KEY, dataUrl);
}

// --- Séries et matières -------------------------------------------------------

export async function listSeries(): Promise<SerieItem[]> {
  const series = await all<Omit<SerieItem, 'subjects'>>('SELECT id, label, icon, tint FROM series ORDER BY position;');
  const out: SerieItem[] = [];
  for (const s of series) {
    const names = await all<{ name: string }>(
      'SELECT sub.name FROM serie_subjects ss JOIN subjects sub ON sub.id = ss.subject_id WHERE ss.serie_id = ? ORDER BY ss.position;',
      [s.id],
    );
    out.push({ ...s, subjects: names.map((n) => n.name) });
  }
  return out;
}

const SUBJECT_COLS = `s.id, s.name, s.icon, s.tint,
  (SELECT COUNT(*) FROM lessons l WHERE l.subject_id = s.id) AS lessons_total,
  (SELECT COUNT(*) FROM lessons l JOIN lesson_progress p ON p.lesson_id = l.id WHERE l.subject_id = s.id AND p.done = 1) AS lessons_done`;

/** Seulement les matières de la série de l'élève. */
export async function subjectsForSerie(serieId: string): Promise<SubjectItem[]> {
  return all<SubjectItem>(
    `SELECT ${SUBJECT_COLS} FROM serie_subjects ss JOIN subjects s ON s.id = ss.subject_id WHERE ss.serie_id = ? ORDER BY ss.position;`,
    [serieId],
  );
}

export async function subjectById(id: string): Promise<SubjectItem | null> {
  return (await all<SubjectItem>(`SELECT ${SUBJECT_COLS} FROM subjects s WHERE s.id = ?;`, [id]))[0] ?? null;
}

// --- Leçons -------------------------------------------------------------------

const LESSON_COLS = `l.id, l.subject_id, s.name AS subject_name, s.icon AS subject_icon, s.tint AS subject_tint,
  l.chapter, l.title, l.summary, l.duration_min, COALESCE(p.progress, 0) AS progress, COALESCE(p.done, 0) AS done`;
const LESSON_FROM = `FROM lessons l JOIN subjects s ON s.id = l.subject_id LEFT JOIN lesson_progress p ON p.lesson_id = l.id`;
const mapLesson = (r: any): LessonItem => ({ ...r, done: !!r.done });

export async function lessonsForSerie(serieId: string): Promise<LessonItem[]> {
  const rows = await all(
    `SELECT ${LESSON_COLS} ${LESSON_FROM} JOIN serie_subjects ss ON ss.subject_id = s.id AND ss.serie_id = ? ORDER BY ss.position, l.chapter;`,
    [serieId],
  );
  return rows.map(mapLesson);
}

export async function lessonsBySubject(subjectId: string): Promise<LessonItem[]> {
  const rows = await all(`SELECT ${LESSON_COLS} ${LESSON_FROM} WHERE l.subject_id = ? ORDER BY l.chapter;`, [subjectId]);
  return rows.map(mapLesson);
}

export async function lessonById(id: string): Promise<LessonFull | null> {
  const r = (await all(`SELECT ${LESSON_COLS}, l.content ${LESSON_FROM} WHERE l.id = ?;`, [id]))[0];
  if (!r) return null;
  try {
    return { ...mapLesson(r), content: JSON.parse(r.content || '[]') };
  } catch {
    return { ...mapLesson(r), content: [] };
  }
}

/** Leçon à reprendre : la dernière commencée, sinon la première non terminée. */
export async function resumeLesson(serieId: string): Promise<LessonItem | null> {
  const r = (
    await all(
      `SELECT ${LESSON_COLS} ${LESSON_FROM} JOIN serie_subjects ss ON ss.subject_id = s.id AND ss.serie_id = ?
       WHERE COALESCE(p.done, 0) = 0
       ORDER BY (COALESCE(p.progress, 0) > 0) DESC, p.updated_at DESC, ss.position, l.chapter LIMIT 1;`,
      [serieId],
    )
  )[0];
  return r ? mapLesson(r) : null;
}

export async function saveProgress(lessonId: string, progress: number, done = false): Promise<void> {
  await run(
    `INSERT INTO lesson_progress (lesson_id, progress, done, updated_at) VALUES (?, ?, ?, ?)
     ON CONFLICT(lesson_id) DO UPDATE SET progress = MAX(progress, excluded.progress), done = MAX(done, excluded.done), updated_at = excluded.updated_at;`,
    [lessonId, Math.min(100, Math.round(progress)), done ? 1 : 0, Date.now()],
  );
}

// --- Suivi d'étude ------------------------------------------------------------

export async function logStudy(minutes: number): Promise<void> {
  const safeMinutes = Math.max(0, Math.min(24 * 60, Math.floor(minutes)));
  if (safeMinutes === 0) return;
  await run(
    'INSERT INTO study_log (day, minutes) VALUES (?, ?) ON CONFLICT(day) DO UPDATE SET minutes = minutes + excluded.minutes;',
    [dayKey(), safeMinutes],
  );
}

export async function todayMinutes(): Promise<number> {
  const r = await all<{ minutes: number }>('SELECT minutes FROM study_log WHERE day = ?;', [dayKey()]);
  return r[0]?.minutes ?? 0;
}

export async function studyWeek(): Promise<DayStat[]> {
  const dates: Date[] = [];
  for (let i = 6; i >= 0; i--) {
    const d = new Date();
    d.setDate(d.getDate() - i);
    dates.push(d);
  }
  const rows = await all<{ day: string; minutes: number }>('SELECT day, minutes FROM study_log WHERE day >= ?;', [dayKey(dates[0])]);
  const byDay = new Map(rows.map((r) => [r.day, r.minutes]));
  return dates.map((d, i) => ({
    day: dayKey(d),
    label: d.toLocaleDateString('fr-FR', { weekday: 'narrow' }).toUpperCase(),
    minutes: byDay.get(dayKey(d)) ?? 0,
    today: i === dates.length - 1,
  }));
}

/** Nombre de jours consécutifs d'étude (aujourd'hui compte s'il y a de l'activité). */
export async function streakDays(): Promise<number> {
  const rows = await all<{ day: string }>('SELECT day FROM study_log WHERE minutes > 0 ORDER BY day DESC LIMIT 400;');
  const days = new Set(rows.map((r) => r.day));
  const d = new Date();
  if (!days.has(dayKey(d))) d.setDate(d.getDate() - 1);
  let n = 0;
  while (days.has(dayKey(d))) { n++; d.setDate(d.getDate() - 1); }
  return n;
}

export async function getStats(): Promise<Stats> {
  const lessons = (await all<{ n: number }>('SELECT COUNT(*) AS n FROM lesson_progress WHERE done = 1;'))[0]?.n ?? 0;
  const quizzes = (await all<{ n: number }>('SELECT COUNT(*) AS n FROM quiz_results;'))[0]?.n ?? 0;
  const minutes = (await all<{ n: number }>('SELECT COALESCE(SUM(minutes), 0) AS n FROM study_log;'))[0]?.n ?? 0;
  return { lessons_done: lessons, quizzes_taken: quizzes, minutes };
}

// --- Quiz et astuces -------------------------------------------------------------

const QUIZ_SELECT = `SELECT q.id, q.subject_id, s.name AS subject_name, s.icon AS subject_icon, s.tint AS subject_tint, q.title,
  (SELECT COUNT(*) FROM questions x WHERE x.quiz_id = q.id) AS questions_count,
  (SELECT MAX(score) FROM quiz_results r WHERE r.quiz_id = q.id) AS best_score
  FROM quizzes q JOIN subjects s ON s.id = q.subject_id`;

export async function quizzesForSerie(serieId: string): Promise<QuizItem[]> {
  return all<QuizItem>(`${QUIZ_SELECT} JOIN serie_subjects ss ON ss.subject_id = s.id AND ss.serie_id = ? ORDER BY ss.position;`, [serieId]);
}

export async function quizForSubject(subjectId: string): Promise<QuizItem | null> {
  return (await all<QuizItem>(`${QUIZ_SELECT} WHERE q.subject_id = ? LIMIT 1;`, [subjectId]))[0] ?? null;
}

export async function quizById(id: string): Promise<QuizFull | null> {
  const q = (await all<{ id: string; title: string; subject_name: string }>(
    'SELECT q.id, q.title, s.name AS subject_name FROM quizzes q JOIN subjects s ON s.id = q.subject_id WHERE q.id = ?;',
    [id],
  ))[0];
  if (!q) return null;
  const rows = await all<Omit<Question, 'options'> & { options: string }>(
    'SELECT id, prompt, options, answer_index, explanation FROM questions WHERE quiz_id = ? ORDER BY position;',
    [id],
  );
  return {
    ...q,
    questions: rows.map((r): Question => {
      let options: string[] = [];
      try { options = JSON.parse(r.options) as string[]; } catch { /* malformed content stays empty */ }
      return { ...r, options };
    }),
  };
}

export async function saveQuizResult(quizId: string, score: number, total: number, studyMinutes = 0): Promise<void> {
  await run('INSERT INTO quiz_results (quiz_id, score, total, taken_at) VALUES (?, ?, ?, ?);', [quizId, score, total, Date.now()]);
  if (studyMinutes > 0) await logStudy(studyMinutes);
}

export async function listTips(): Promise<Tip[]> {
  return all<Tip>('SELECT id, title, body, category FROM tips ORDER BY id;');
}
