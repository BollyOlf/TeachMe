#!/usr/bin/env bash
# À lancer à la racine du projet (là où se trouve package.json) :
#   bash ajout-serie.sh
set -e

if [ ! -f src/views/HomePage.vue ]; then
  echo "Erreur : lance ce script à la racine du projet, après creer-fichiers.sh."
  exit 1
fi

# ---------------------------------------------------------------------------
# 1. Types et données par série
# ---------------------------------------------------------------------------
cat > src/data/types.ts <<'EOF'
export type SerieId = 'S' | 'L' | 'OSE';
export type SubjectIcon = 'math' | 'physics' | 'history' | 'french' | 'leaf' | 'globe' | 'chart' | 'idea';
export type Tint = 'sky' | 'green' | 'violet';

export interface Subject {
  id: string;
  name: string;
  icon: SubjectIcon;
  tint: Tint;
  series: SerieId[];
  chapters_total: number;
  chapters_done: number;
  position: number;
}

export interface LastLesson {
  id: string;
  icon: SubjectIcon;
  subject: string;
  chapter: string;
  title: string;
  progress: number; // 0-100
}

export interface HomeData {
  lastLesson: LastLesson;
  weekMinutes: number[]; // 7 valeurs, la dernière = aujourd'hui
  goal: { days_done: number; days_target: number };
  subjects: Subject[];
}
EOF

cat > src/data/series.ts <<'EOF'
import type { SerieId, SubjectIcon, Tint } from './types';

export interface Serie {
  id: SerieId;
  label: string;
  icon: SubjectIcon;
  tint: Tint;
  subjects: string[];
}

export const SERIES: Serie[] = [
  { id: 'S', label: 'Série S', icon: 'physics', tint: 'sky', subjects: ['Mathématiques', 'Physique-Chimie', 'SVT'] },
  { id: 'L', label: 'Série L', icon: 'french', tint: 'violet', subjects: ['Malagasy', 'Français', 'Anglais', 'Philosophie'] },
  { id: 'OSE', label: 'Série OSE', icon: 'chart', tint: 'green', subjects: ['SES', 'Mathématiques', 'Histoire-Géographie'] },
];

export const TINT: Record<Tint, { bg: string; fg: string }> = {
  sky: { bg: '#dceefc', fg: '#1a73c8' },
  green: { bg: '#e3f6ec', fg: '#0e6b45' },
  violet: { bg: '#ece7fd', fg: '#6d4ae0' },
};

export const isSerieId = (v: unknown): v is SerieId => v === 'S' || v === 'L' || v === 'OSE';
EOF

cat > src/data/mock.ts <<'EOF'
import type { LastLesson, SerieId, Subject } from './types';

export const MOCK_SUBJECTS: Subject[] = [
  { id: 'maths', name: 'Mathématiques', icon: 'math', tint: 'sky', series: ['S', 'OSE'], chapters_total: 12, chapters_done: 5, position: 1 },
  { id: 'physique', name: 'Physique-Chimie', icon: 'physics', tint: 'green', series: ['S'], chapters_total: 9, chapters_done: 3, position: 2 },
  { id: 'svt', name: 'SVT', icon: 'leaf', tint: 'violet', series: ['S'], chapters_total: 8, chapters_done: 2, position: 3 },
  { id: 'malagasy', name: 'Malagasy', icon: 'french', tint: 'green', series: ['L'], chapters_total: 10, chapters_done: 4, position: 1 },
  { id: 'francais', name: 'Français', icon: 'french', tint: 'sky', series: ['L'], chapters_total: 14, chapters_done: 6, position: 2 },
  { id: 'anglais', name: 'Anglais', icon: 'globe', tint: 'violet', series: ['L'], chapters_total: 9, chapters_done: 3, position: 3 },
  { id: 'philo', name: 'Philosophie', icon: 'idea', tint: 'green', series: ['L'], chapters_total: 7, chapters_done: 1, position: 4 },
  { id: 'ses', name: 'SES', icon: 'chart', tint: 'green', series: ['OSE'], chapters_total: 11, chapters_done: 4, position: 2 },
  { id: 'histoire', name: 'Histoire-Géographie', icon: 'history', tint: 'violet', series: ['OSE'], chapters_total: 10, chapters_done: 4, position: 3 },
];

export const MOCK_LAST_LESSON: Record<SerieId, LastLesson> = {
  S: { id: 'maths-ch4', icon: 'math', subject: 'Mathématiques', chapter: 'Chapitre 4', title: 'Les fonctions affines', progress: 44 },
  L: { id: 'fr-ch3', icon: 'french', subject: 'Français', chapter: 'Chapitre 3', title: 'Le commentaire composé', progress: 60 },
  OSE: { id: 'ses-ch2', icon: 'chart', subject: 'SES', chapter: 'Chapitre 2', title: 'La croissance économique', progress: 30 },
};

export const MOCK_WEEK_MINUTES = [45, 70, 30, 85, 20, 50, 35];
export const MOCK_GOAL = { days_done: 4, days_target: 5 };
EOF

cat > src/services/dataService.ts <<'EOF'
import { supabase } from './supabase';
import { cacheGet, cacheSet } from './db';
import { MOCK_GOAL, MOCK_LAST_LESSON, MOCK_SUBJECTS, MOCK_WEEK_MINUTES } from '@/data/mock';
import type { HomeData, SerieId, Subject } from '@/data/types';

const USE_MOCK = import.meta.env.VITE_USE_MOCK !== 'false';

const mockFor = (serie: SerieId) =>
  MOCK_SUBJECTS.filter((s) => s.series.includes(serie)).sort((a, b) => a.position - b.position);

async function fetchSubjects(serie: SerieId): Promise<Subject[]> {
  if (USE_MOCK) return mockFor(serie);
  const key = `subjects_${serie}`;
  try {
    const { data, error } = await supabase
      .from('subjects')
      .select('*')
      .contains('series', [serie])
      .order('position');
    if (error) throw error;
    await cacheSet(key, data); // copie locale pour le hors-ligne
    return data as Subject[];
  } catch (e) {
    console.warn('[Supabase] indisponible, lecture du cache SQLite', e);
    return (await cacheGet<Subject[]>(key)) ?? mockFor(serie);
  }
}

export async function loadHome(serie: SerieId | null): Promise<HomeData> {
  const s: SerieId = serie ?? 'S';
  const subjects = await fetchSubjects(s);
  // TODO Supabase : remplacer ces blocs fictifs quand les tables existeront
  return {
    lastLesson: MOCK_LAST_LESSON[s],
    weekMinutes: MOCK_WEEK_MINUTES,
    goal: MOCK_GOAL,
    subjects,
  };
}
EOF

cat > supabase/schema.sql <<'EOF'
-- À coller dans Supabase > SQL Editor quand tu passeras aux vraies données.
drop table if exists public.subjects;

create table public.subjects (
  id text primary key,
  name text not null,
  icon text not null check (icon in ('math','physics','history','french','leaf','globe','chart','idea')),
  tint text not null check (tint in ('sky','green','violet')),
  series text[] not null,
  chapters_total int not null default 0,
  chapters_done int not null default 0,
  position int not null default 0
);

alter table public.subjects enable row level security;
create policy "subjects lisibles par tous" on public.subjects for select using (true);

insert into public.subjects (id, name, icon, tint, series, chapters_total, chapters_done, position) values
  ('maths',    'Mathématiques',       'math',    'sky',    '{S,OSE}', 12, 5, 1),
  ('physique', 'Physique-Chimie',     'physics', 'green',  '{S}',      9, 3, 2),
  ('svt',      'SVT',                 'leaf',    'violet', '{S}',      8, 2, 3),
  ('malagasy', 'Malagasy',            'french',  'green',  '{L}',     10, 4, 1),
  ('francais', 'Français',            'french',  'sky',    '{L}',     14, 6, 2),
  ('anglais',  'Anglais',             'globe',   'violet', '{L}',      9, 3, 3),
  ('philo',    'Philosophie',         'idea',    'green',  '{L}',      7, 1, 4),
  ('ses',      'SES',                 'chart',   'green',  '{OSE}',   11, 4, 2),
  ('histoire', 'Histoire-Géographie', 'history', 'violet', '{OSE}',   10, 4, 3);
EOF

# ---------------------------------------------------------------------------
# 2. SQLite : colonne serie + migration + garde-fou
# ---------------------------------------------------------------------------
cat > src/services/db.ts <<'EOF'
import { Capacitor } from '@capacitor/core';
import {
  CapacitorSQLite,
  SQLiteConnection,
  type SQLiteDBConnection,
} from '@capacitor-community/sqlite';
import { isSerieId } from '@/data/series';
import type { SerieId } from '@/data/types';

const DB_NAME = 'cap_lycee';
const FALLBACK_PRENOM = 'prenom_fallback';
const FALLBACK_SERIE = 'serie_fallback';
const isWeb = Capacitor.getPlatform() === 'web';

const sqlite = new SQLiteConnection(CapacitorSQLite);
let db: SQLiteDBConnection | null = null;
let aborted = false;

const SCHEMA = `
CREATE TABLE IF NOT EXISTS profile (
  id INTEGER PRIMARY KEY CHECK (id = 1),
  prenom TEXT,
  serie TEXT
);
INSERT OR IGNORE INTO profile (id, prenom) VALUES (1, NULL);

CREATE TABLE IF NOT EXISTS cache (
  key TEXT PRIMARY KEY NOT NULL,
  value TEXT NOT NULL,
  updated_at INTEGER NOT NULL
);
`;

/** Appelé si l'initialisation traîne trop : on bascule sur le stockage de secours. */
export function abortDb(): void {
  aborted = true;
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

  // Migration : base créée avant l'ajout de la série
  const cols = await conn.query('PRAGMA table_info(profile);');
  if (!cols.values?.some((c) => c.name === 'serie')) {
    await conn.execute('ALTER TABLE profile ADD COLUMN serie TEXT;');
  }

  if (!aborted) db = conn;
}

async function persist(): Promise<void> {
  if (isWeb) await sqlite.saveToStore(DB_NAME);
}

// --- Profil -----------------------------------------------------------------

async function readProfile(column: 'prenom' | 'serie', fallbackKey: string): Promise<string | null> {
  let value: unknown = null;
  if (db) {
    const res = await db.query(`SELECT ${column} FROM profile WHERE id = 1;`);
    value = res.values?.[0]?.[column] ?? null;
  } else {
    value = localStorage.getItem(fallbackKey);
  }
  const clean = typeof value === 'string' ? value.trim() : '';
  return clean || null;
}

async function writeProfile(column: 'prenom' | 'serie', fallbackKey: string, value: string): Promise<void> {
  if (db) {
    await db.run(`UPDATE profile SET ${column} = ? WHERE id = 1;`, [value]);
    await persist();
  } else {
    localStorage.setItem(fallbackKey, value);
  }
}

export const getPrenom = () => readProfile('prenom', FALLBACK_PRENOM);
export const setPrenom = (prenom: string) => writeProfile('prenom', FALLBACK_PRENOM, prenom.trim());

export async function getSerie(): Promise<SerieId | null> {
  const v = await readProfile('serie', FALLBACK_SERIE);
  return isSerieId(v) ? v : null;
}
export const setSerie = (serie: SerieId) => writeProfile('serie', FALLBACK_SERIE, serie);

// --- Cache clé/valeur (données Supabase hors-ligne) -------------------------

export async function cacheSet(key: string, value: unknown): Promise<void> {
  if (!db) return;
  await db.run('INSERT OR REPLACE INTO cache (key, value, updated_at) VALUES (?, ?, ?);', [
    key,
    JSON.stringify(value),
    Date.now(),
  ]);
  await persist();
}

export async function cacheGet<T>(key: string): Promise<T | null> {
  if (!db) return null;
  const res = await db.query('SELECT value FROM cache WHERE key = ?;', [key]);
  const raw = res.values?.[0]?.value;
  return raw ? (JSON.parse(raw) as T) : null;
}
EOF

cat > src/main.ts <<'EOF'
import { createApp } from 'vue';
import App from './App.vue';
import router from './router';
import { IonicVue } from '@ionic/vue';

import '@ionic/vue/css/core.css';
import '@ionic/vue/css/normalize.css';
import '@ionic/vue/css/structure.css';
import '@ionic/vue/css/typography.css';

import '@fontsource-variable/plus-jakarta-sans';
import './theme/variables.css';

import { abortDb, initDb } from './services/db';

function withTimeout<T>(promise: Promise<T>, ms: number): Promise<T> {
  return Promise.race([
    promise,
    new Promise<T>((_, reject) => setTimeout(() => reject(new Error('délai dépassé')), ms)),
  ]);
}

async function bootstrap() {
  // La base doit être prête AVANT le routeur (le guard lit le profil dans SQLite).
  // Si elle ne répond pas, on démarre quand même avec le stockage de secours.
  try {
    await withTimeout(initDb(), 5000);
  } catch (e) {
    abortDb();
    console.error('[SQLite] initialisation impossible, mode secours', e);
  }
  const app = createApp(App).use(IonicVue).use(router);
  await router.isReady();
  app.mount('#app');
}

bootstrap();
EOF

# ---------------------------------------------------------------------------
# 3. Routeur : prénom -> série -> accueil
# ---------------------------------------------------------------------------
cat > src/router/index.ts <<'EOF'
import { createRouter, createWebHistory } from '@ionic/vue-router';
import type { RouteLocationNormalized, RouteRecordRaw } from 'vue-router';
import { getPrenom, getSerie } from '@/services/db';

const routes: Array<RouteRecordRaw> = [
  { path: '/', redirect: '/home' },
  { path: '/bienvenue', name: 'bienvenue', component: () => import('@/views/BienvenuePage.vue') },
  { path: '/serie', name: 'serie', component: () => import('@/views/SeriePage.vue') },
  { path: '/home', name: 'home', component: () => import('@/views/HomePage.vue') },
];

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  routes,
});

router.beforeEach(async (to: RouteLocationNormalized) => {
  const [prenom, serie] = await Promise.all([getPrenom(), getSerie()]);

  // Inscription terminée : plus d'accès aux écrans d'accueil du parcours
  if (prenom && serie && (to.name === 'bienvenue' || to.name === 'serie')) return { name: 'home' };
  // Pas de prénom : on commence par là
  if (!prenom && to.name !== 'bienvenue') return { name: 'bienvenue' };
  // Prénom connu mais pas de série
  if (prenom && !serie && to.name === 'home') return { name: 'serie' };
  return true;
});

export default router;
EOF

# ---------------------------------------------------------------------------
# 4. Composants : icônes (+ nouvelles) et indicateur d'étapes
# ---------------------------------------------------------------------------
cat > src/components/Icon.vue <<'EOF'
<script setup lang="ts">
const PATHS: Record<string, string> = {
  math: 'M18 5H6l6 7-6 7h12',
  physics: 'M10 3v6l-5 9a2 2 0 0 0 2 3h10a2 2 0 0 0 2-3l-5-9V3M8 3h8',
  history: 'M3 21h18M5 21V10M10 21V10M14 21V10M19 21V10M3 10l9-6 9 6',
  french: 'M4 5a2 2 0 0 1 2-2h13v16H6a2 2 0 0 0-2 2z',
  leaf: 'M5 19c0-8 5-13 14-14 0 9-5 14-13 14M5 19l7-7',
  globe: 'M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18zM3 12h18M12 3c3 3.5 3 14.5 0 18M12 3c-3 3.5-3 14.5 0 18',
  chart: 'M4 20V10M10 20V4M16 20v-7M22 20H2',
  idea: 'M9 18h6M10 21h4M12 3a6 6 0 0 0-4 10c1 1 1 2 1 3h6c0-1 0-2 1-3a6 6 0 0 0-4-10z',
  bell: 'M6 9a6 6 0 0 1 12 0c0 6 3 7 3 7H3s3-1 3-7M10 20a2 2 0 0 0 4 0',
  search: 'M21 21l-4.3-4.3M11 18a7 7 0 1 0 0-14 7 7 0 0 0 0 14z',
  home: 'M3 11l9-8 9 8v10H3z',
  course: 'M4 5a2 2 0 0 1 2-2h13v16H6a2 2 0 0 0-2 2z',
  practice: 'M12 20h9M16.5 3.5a2.1 2.1 0 0 1 3 3L7 19l-4 1 1-4z',
  user: 'M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM4 21c0-4 4-6 8-6s8 2 8 6',
  chevron: 'M9 6l6 6-6 6',
  play: 'M8 5l11 7-11 7z',
  check: 'M5 12l5 5 9-10',
};

withDefaults(defineProps<{ name: string; size?: number }>(), { size: 22 });
</script>

<template>
  <svg
    :width="size"
    :height="size"
    viewBox="0 0 24 24"
    fill="none"
    stroke="currentColor"
    stroke-width="1.8"
    stroke-linecap="round"
    stroke-linejoin="round"
    aria-hidden="true"
  >
    <path :d="PATHS[name]" />
  </svg>
</template>
EOF

cat > src/components/Steps.vue <<'EOF'
<script setup lang="ts">
defineProps<{ current: number; total: number }>();
</script>

<template>
  <div class="steps" role="img" :aria-label="`Étape ${current} sur ${total}`">
    <span v-for="n in total" :key="n" class="seg" :class="{ on: n <= current }"></span>
  </div>
</template>

<style scoped>
.steps { display: flex; gap: 6px; flex: 1; }
.seg { flex: 1; height: 4px; border-radius: 2px; background: #e6edf6; }
.seg.on { background: var(--c-sky); }
</style>
EOF

# ---------------------------------------------------------------------------
# 5. Page Bienvenue (étape 1/2) et page Série (étape 2/2)
# ---------------------------------------------------------------------------
cat > src/views/BienvenuePage.vue <<'EOF'
<template>
  <ion-page>
    <ion-content :fullscreen="true">
      <form class="page" @submit.prevent="submit">
        <header class="bar">
          <Steps :current="1" :total="2" />
          <span class="step-text">1 / 2</span>
        </header>

        <div class="intro">
          <AppLogo :size="72" />
          <h1>Bienvenue sur Cap Lycée</h1>
          <p class="lead">Révise tes cours, retrouve tes astuces et pratique à ton rythme.</p>
        </div>

        <div class="group">
          <label class="field" for="prenom">Ton prénom</label>
          <input
            id="prenom"
            v-model="prenom"
            type="text"
            autocomplete="given-name"
            maxlength="30"
            placeholder="Ex. Léa"
            :aria-invalid="touched && !valid"
          />
          <p v-if="touched && !valid" class="error" role="alert">Entre au moins 2 lettres.</p>
        </div>

        <button type="submit" class="cta" :disabled="saving">Continuer</button>
      </form>
    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue';
import { IonPage, IonContent, useIonRouter } from '@ionic/vue';
import AppLogo from '@/components/AppLogo.vue';
import Steps from '@/components/Steps.vue';
import { getPrenom, setPrenom } from '@/services/db';

const ionRouter = useIonRouter();
const prenom = ref('');
const touched = ref(false);
const saving = ref(false);
const valid = computed(() => prenom.value.trim().length >= 2);

onMounted(async () => {
  prenom.value = (await getPrenom()) ?? ''; // si on revient depuis l'étape série
});

async function submit() {
  touched.value = true;
  if (!valid.value || saving.value) return;
  saving.value = true;
  try {
    await setPrenom(prenom.value);
    ionRouter.navigate('/serie', 'forward', 'replace');
  } finally {
    saving.value = false;
  }
}
</script>

<style scoped>
.page {
  min-height: 100%;
  box-sizing: border-box;
  padding: calc(env(safe-area-inset-top, 0px) + 20px) 24px calc(env(safe-area-inset-bottom, 0px) + 24px);
  display: flex;
  flex-direction: column;
  gap: 24px;
}
.bar { display: flex; align-items: center; gap: 12px; min-height: 44px; }
.step-text { font-size: 12px; font-weight: 600; color: var(--c-muted); }
.intro { display: flex; flex-direction: column; gap: 10px; margin-top: 16px; }
h1 { margin: 12px 0 0; font-size: 26px; font-weight: 700; }
.lead { margin: 0; font-size: 15px; line-height: 1.5; color: var(--c-muted); }
.group { display: flex; flex-direction: column; gap: 8px; }
.field { font-size: 14px; font-weight: 600; }
input {
  height: 52px; padding: 0 14px; font: inherit; font-size: 16px; color: var(--c-ink);
  background: #fff; border: 1px solid var(--c-border); border-radius: 12px; outline: none;
}
input:focus-visible { border-color: var(--c-sky); box-shadow: 0 0 0 3px var(--c-sky-tint); }
.error { margin: 0; font-size: 13px; color: #b3261e; }
.cta {
  margin-top: auto; height: 52px; border: 0; border-radius: 12px; background: var(--c-sky);
  color: #fff; font: inherit; font-size: 16px; font-weight: 600; cursor: pointer;
}
.cta:disabled { opacity: 0.6; }
</style>
EOF

cat > src/views/SeriePage.vue <<'EOF'
<template>
  <ion-page>
    <ion-content :fullscreen="true">
      <div class="page">
        <header class="bar">
          <button class="back" aria-label="Retour" @click="back"><Icon name="chevron" /></button>
          <Steps :current="2" :total="2" />
          <span class="step-text">2 / 2</span>
        </header>

        <div class="intro">
          <h1>Quelle est ta série, {{ prenom }} ?</h1>
          <p class="lead">Les matières et les exercices s’adaptent à ton bac.</p>
        </div>

        <div class="list" role="radiogroup" aria-label="Série du baccalauréat">
          <button
            v-for="s in SERIES"
            :key="s.id"
            class="opt"
            :class="{ sel: choice === s.id }"
            role="radio"
            :aria-checked="choice === s.id"
            @click="choice = s.id"
          >
            <span class="badge" :style="{ background: TINT[s.tint].bg, color: TINT[s.tint].fg }">
              <Icon :name="s.icon" />
            </span>
            <span class="opt-text">
              <span class="opt-title">{{ s.label }}</span>
              <span class="chips"><span v-for="m in s.subjects" :key="m" class="chip">{{ m }}</span></span>
            </span>
            <span class="radio" :class="{ on: choice === s.id }">
              <Icon v-if="choice === s.id" name="check" :size="16" />
            </span>
          </button>
        </div>

        <button class="cta" :disabled="!choice || saving" @click="confirm">Commencer</button>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue';
import { IonPage, IonContent, useIonRouter } from '@ionic/vue';
import Icon from '@/components/Icon.vue';
import Steps from '@/components/Steps.vue';
import { SERIES, TINT } from '@/data/series';
import type { SerieId } from '@/data/types';
import { getPrenom, getSerie, setSerie } from '@/services/db';

const ionRouter = useIonRouter();
const prenom = ref('');
const choice = ref<SerieId | null>(null);
const saving = ref(false);

onMounted(async () => {
  prenom.value = (await getPrenom()) ?? '';
  choice.value = await getSerie();
});

function back() {
  ionRouter.navigate('/bienvenue', 'back', 'replace');
}

async function confirm() {
  if (!choice.value || saving.value) return;
  saving.value = true;
  try {
    await setSerie(choice.value);
    ionRouter.navigate('/home', 'forward', 'replace');
  } finally {
    saving.value = false;
  }
}
</script>

<style scoped>
button { font-family: inherit; cursor: pointer; }
button:focus-visible { outline: 2px solid var(--c-sky); outline-offset: 2px; }

.page {
  min-height: 100%;
  box-sizing: border-box;
  padding: calc(env(safe-area-inset-top, 0px) + 20px) 20px calc(env(safe-area-inset-bottom, 0px) + 24px);
  display: flex;
  flex-direction: column;
  gap: 20px;
}
.bar { display: flex; align-items: center; gap: 12px; }
.back {
  width: 44px; height: 44px; border-radius: 12px; background: #fff; color: var(--c-ink);
  border: 1px solid var(--c-border); display: flex; align-items: center; justify-content: center;
}
.back :deep(svg) { transform: rotate(180deg); }
.step-text { font-size: 12px; font-weight: 600; color: var(--c-muted); }

h1 { margin: 0; font-size: 24px; font-weight: 700; line-height: 1.25; }
.lead { margin: 6px 0 0; font-size: 15px; line-height: 1.5; color: var(--c-muted); }

.list { display: flex; flex-direction: column; gap: 12px; }
.opt {
  display: flex; align-items: center; gap: 14px; width: 100%; padding: 16px; text-align: left;
  background: #fff; color: var(--c-ink); border: 1px solid var(--c-border); border-radius: 14px;
}
.opt.sel { border-color: var(--c-sky); box-shadow: 0 0 0 1px var(--c-sky); background: #f3f9fe; }

.badge {
  width: 44px; height: 44px; border-radius: 12px; flex: none;
  display: flex; align-items: center; justify-content: center;
}
.opt-text { flex: 1; display: flex; flex-direction: column; gap: 8px; }
.opt-title { font-size: 16px; font-weight: 700; }
.chips { display: flex; flex-wrap: wrap; gap: 6px; }
.chip { font-size: 12px; font-weight: 500; color: var(--c-muted); background: #eef3fa; padding: 3px 8px; border-radius: 6px; }

.radio {
  width: 24px; height: 24px; border-radius: 12px; flex: none; box-sizing: border-box;
  border: 2px solid #b8c6da; display: flex; align-items: center; justify-content: center; color: #fff;
}
.radio.on { background: var(--c-sky); border-color: var(--c-sky); }

.cta {
  margin-top: auto; height: 52px; border: 0; border-radius: 12px; background: var(--c-sky);
  color: #fff; font-size: 16px; font-weight: 600;
}
.cta:disabled { opacity: 0.5; cursor: default; }
</style>
EOF

# ---------------------------------------------------------------------------
# 6. Accueil : matières et leçon selon la série (petits correctifs ciblés)
# ---------------------------------------------------------------------------
node - <<'EOF'
const fs = require('fs');
const f = 'src/views/HomePage.vue';
let s = fs.readFileSync(f, 'utf8');
const rep = (a, b) => {
  if (!s.includes(a)) { console.error('Motif introuvable dans HomePage.vue :', a); process.exit(1); }
  s = s.replace(a, b);
};
rep("import { getPrenom } from '@/services/db';", "import { getPrenom, getSerie } from '@/services/db';");
rep("import type { HomeData, Tint } from '@/data/types';", "import type { HomeData, SerieId, Tint } from '@/data/types';");
rep("const prenom = ref('');", "const prenom = ref('');\nconst serie = ref<SerieId | null>(null);");
rep("data.value = await loadHome();", "serie.value = await getSerie();\n  data.value = await loadHome(serie.value);");
rep("<h2>Matières</h2>", '<div class="card-head"><h2>Matières</h2><span v-if="serie" class="chip">Série {{ serie }}</span></div>');
fs.writeFileSync(f, s);
EOF

echo ""
echo "Mise à jour terminée. Relance : ionic serve"
