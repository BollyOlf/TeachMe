import { beforeEach, describe, expect, it, vi } from 'vitest';

import {
  getProfile,
  getStats,
  getAccount,
  logStudy,
  quizById,
  saveQuizResult,
  saveProgress,
  studyWeek,
} from '@/services/repo';

const dbMock = vi.hoisted(() => ({
  all: vi.fn(),
  run: vi.fn(),
  batch: vi.fn(),
  cacheGet: vi.fn(),
  cacheSet: vi.fn(),
}));

vi.mock('@/services/db', () => dbMock);

describe('repository local', () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  it('retourne un profil par défaut lorsque la base ne contient aucune ligne', async () => {
    dbMock.all.mockResolvedValueOnce([]);

    await expect(getProfile()).resolves.toEqual({
      prenom: null,
      serie_id: null,
      daily_goal: 30,
      onboarded: false,
    });
  });

  it('lit un compte absent avec des valeurs sûres', async () => {
    dbMock.cacheGet.mockResolvedValueOnce(null);

    await expect(getAccount()).resolves.toEqual({
      activated: false,
      method: 'email',
      identifier: '',
    });
  });

  it('enregistre la progression dans une requête idempotente', async () => {
    await saveProgress('lesson-1', 42.6, false);

    expect(dbMock.run).toHaveBeenCalledWith(
      expect.stringContaining('ON CONFLICT(lesson_id)'),
      ['lesson-1', 43, 0, expect.any(Number)],
    );
  });

  it('journalise le temps sur le jour courant', async () => {
    await logStudy(12);

    expect(dbMock.run).toHaveBeenCalledWith(
      expect.stringContaining('ON CONFLICT(day)'),
      [expect.stringMatching(/^\d{4}-\d{2}-\d{2}$/), 12],
    );
  });

  it('complète les sept jours même quand aucune statistique ne manque', async () => {
    dbMock.all.mockResolvedValueOnce([]);

    const week = await studyWeek();

    expect(week).toHaveLength(7);
    expect(week.every((day) => day.minutes === 0)).toBe(true);
    expect(week.at(-1)?.today).toBe(true);
  });

  it('retourne des statistiques à zéro sans données', async () => {
    dbMock.all
      .mockResolvedValueOnce([])
      .mockResolvedValueOnce([])
      .mockResolvedValueOnce([]);

    await expect(getStats()).resolves.toEqual({ lessons_done: 0, quizzes_taken: 0, minutes: 0 });
  });

  it('tolère un quiz avec des options mal formées sans faire tomber la lecture', async () => {
    dbMock.all
      .mockResolvedValueOnce([{ id: 'q1', title: 'Quiz test', subject_name: 'Maths' }])
      .mockResolvedValueOnce([{ id: 'question-1', prompt: 'Question ?', options: '{bad', answer_index: 0, explanation: '' }]);

    await expect(quizById('q1')).resolves.toMatchObject({
      id: 'q1',
      questions: [{ id: 'question-1', options: [] }],
    });
  });

  it('enregistre un résultat et journalise cinq minutes', async () => {
    await saveQuizResult('q1', 2, 3, 7);

    expect(dbMock.run).toHaveBeenCalledWith(
      expect.stringContaining('INSERT INTO quiz_results'),
      ['q1', 2, 3, expect.any(Number)],
    );
    expect(dbMock.run).toHaveBeenCalledWith(
      expect.stringContaining('INSERT INTO study_log'),
      [expect.stringMatching(/^\d{4}-\d{2}-\d{2}$/), 7],
    );
  });
});
