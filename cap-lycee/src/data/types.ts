export type Tint = 'sky' | 'green' | 'violet';

export interface Profile { prenom: string | null; serie_id: string | null; daily_goal: number; onboarded: boolean }
export type AccountMethod = 'email' | 'phone';
export interface Account { activated: boolean; method: AccountMethod; identifier: string }
export interface SerieItem { id: string; label: string; icon: string; tint: Tint; subjects: string[] }
export interface SubjectItem { id: string; name: string; icon: string; tint: Tint; lessons_total: number; lessons_done: number }

export interface LessonItem {
  id: string; subject_id: string; subject_name: string; subject_icon: string; subject_tint: Tint;
  chapter: number; title: string; summary: string; duration_min: number; progress: number; done: boolean;
}
export type Block = { t: 'h' | 'p' | 'li' | 'tip'; text: string };
export interface LessonFull extends LessonItem { content: Block[] }

export interface QuizItem {
  id: string; subject_id: string; subject_name: string; subject_icon: string; subject_tint: Tint;
  title: string; questions_count: number; best_score: number | null;
}
export interface Question { id: string; prompt: string; options: string[]; answer_index: number; explanation: string }
export interface QuizFull { id: string; title: string; subject_name: string; questions: Question[] }

export interface Tip { id: string; title: string; body: string; category: string }
export interface DayStat { day: string; label: string; minutes: number; today: boolean }
export interface Stats { lessons_done: number; quizzes_taken: number; minutes: number }
