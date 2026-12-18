import { supabase } from './supabase';
import { batch, CONTENT_TABLES, type Stmt } from './db';

// Désactivée tant que VITE_USE_MOCK=true (contenu embarqué dans l'app).
const REMOTE = import.meta.env.VITE_USE_MOCK === 'false';

const COLUMNS: Record<(typeof CONTENT_TABLES)[number], string[]> = {
  series: ['id', 'label', 'icon', 'tint', 'position'],
  subjects: ['id', 'name', 'icon', 'tint', 'position'],
  serie_subjects: ['serie_id', 'subject_id', 'position'],
  lessons: ['id', 'subject_id', 'chapter', 'title', 'summary', 'duration_min', 'content'],
  quizzes: ['id', 'subject_id', 'title'],
  questions: ['id', 'quiz_id', 'position', 'prompt', 'options', 'answer_index', 'explanation'],
  tips: ['id', 'title', 'body', 'category'],
};

const val = (v: unknown) => (v !== null && typeof v === 'object' ? JSON.stringify(v) : v);

/** Télécharge le contenu depuis Supabase et remplace la copie locale (progression conservée). */
export async function syncContent(): Promise<void> {
  if (!REMOTE) return;
  try {
    const stmts: Stmt[] = CONTENT_TABLES.map((t) => ({ statement: `DELETE FROM ${t};`, values: [] }));
    for (const t of CONTENT_TABLES) {
      const { data, error } = await supabase.from(t).select('*');
      if (error) throw error;
      const cols = COLUMNS[t];
      for (const row of data ?? []) {
        stmts.push({
          statement: `INSERT INTO ${t} (${cols.join(', ')}) VALUES (${cols.map(() => '?').join(', ')});`,
          values: cols.map((c) => val((row as Record<string, unknown>)[c])),
        });
      }
    }
    stmts.push({ statement: 'INSERT OR REPLACE INTO meta (key, value) VALUES (?, ?);', values: ['content_source', 'remote'] });
    await batch(stmts);
  } catch (e) {
    console.warn('[Supabase] synchronisation impossible, contenu local conservé', e);
  }
}
