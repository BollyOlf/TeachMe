import type { Tint } from './types';

export const TINT: Record<Tint, { bg: string; fg: string }> = {
  sky: { bg: '#dceefc', fg: '#1a73c8' },
  green: { bg: '#e3f6ec', fg: '#0e6b45' },
  violet: { bg: '#ece7fd', fg: '#6d4ae0' },
};

export const GOALS = [
  { min: 15, label: 'Léger' },
  { min: 30, label: 'Régulier' },
  { min: 45, label: 'Motivé' },
  { min: 60, label: 'Intensif' },
];
