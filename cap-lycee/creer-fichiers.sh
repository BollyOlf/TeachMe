#!/usr/bin/env bash
# À lancer À LA RACINE du projet Ionic (là où se trouve package.json) :
#   bash creer-fichiers.sh
set -e

if [ ! -f package.json ]; then
  echo "Erreur : lance ce script dans le dossier du projet (package.json introuvable)."
  exit 1
fi

mkdir -p src/{components,data,services,views,router,theme} assets supabase public/assets

# ---------------------------------------------------------------------------
# 1. Variables d'environnement (valeurs FICTIVES, à remplacer plus tard)
# ---------------------------------------------------------------------------
cat > .env.example <<'EOF'
VITE_SUPABASE_URL=https://xxxxxxxxxxxxxxxx.supabase.co
VITE_SUPABASE_ANON_KEY=eyJ-cle-anon-fictive
VITE_USE_MOCK=true
EOF
[ -f .env ] || cp .env.example .env
grep -qxF ".env" .gitignore 2>/dev/null || printf "\n.env\n" >> .gitignore

# ---------------------------------------------------------------------------
# 2. Config Capacitor
# ---------------------------------------------------------------------------
cat > capacitor.config.ts <<'EOF'
import type { CapacitorConfig } from '@capacitor/cli';

const config: CapacitorConfig = {
  appId: 'com.caplycee.app',
  appName: 'Cap Lycée',
  webDir: 'dist',
  plugins: {
    CapacitorSQLite: {
      androidIsEncryption: false,
    },
  },
};

export default config;
EOF

# ---------------------------------------------------------------------------
# 3. Thème (Palette C – Ciel)
# ---------------------------------------------------------------------------
cat > src/theme/variables.css <<'EOF'
:root {
  --c-sky: #1a73c8;
  --c-sky-tint: #dceefc;
  --c-green: #0e6b45;
  --c-green-tint: #e3f6ec;
  --c-violet: #6d4ae0;
  --c-violet-tint: #ece7fd;
  --c-bg: #f5f8fc;
  --c-ink: #14213d;
  --c-muted: #5a6b85;
  --c-border: #dde5f0;
  --c-bar: #a9d6f7;

  --ion-font-family: 'Plus Jakarta Sans Variable', system-ui, sans-serif;
  --ion-background-color: var(--c-bg);
  --ion-text-color: var(--c-ink);

  --ion-color-primary: #1a73c8;
  --ion-color-primary-rgb: 26, 115, 200;
  --ion-color-primary-contrast: #ffffff;
  --ion-color-primary-contrast-rgb: 255, 255, 255;
  --ion-color-primary-shade: #1764b0;
  --ion-color-primary-tint: #3180ce;
}
EOF

# ---------------------------------------------------------------------------
# 4. Entrée de l'app
# ---------------------------------------------------------------------------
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

import { initDb } from './services/db';

async function bootstrap() {
  // La base doit être prête AVANT le routeur (le guard lit le prénom dans SQLite)
  try {
    await initDb();
  } catch (e) {
    console.error('[SQLite] initialisation impossible, mode secours', e);
  }
  const app = createApp(App).use(IonicVue).use(router);
  await router.isReady();
  app.mount('#app');
}

bootstrap();
EOF

cat > src/App.vue <<'EOF'
<template>
  <ion-app>
    <ion-router-outlet />
  </ion-app>
</template>

<script setup lang="ts">
import { IonApp, IonRouterOutlet } from '@ionic/vue';
</script>
EOF

# ---------------------------------------------------------------------------
# 5. Routeur : si le prénom est vide dans SQLite -> page Bienvenue
# ---------------------------------------------------------------------------
cat > src/router/index.ts <<'EOF'
import { createRouter, createWebHistory } from '@ionic/vue-router';
import type { RouteLocationNormalized, RouteRecordRaw } from 'vue-router';
import { getPrenom } from '@/services/db';

const routes: Array<RouteRecordRaw> = [
  { path: '/', redirect: '/home' },
  { path: '/bienvenue', name: 'bienvenue', component: () => import('@/views/BienvenuePage.vue') },
  { path: '/home', name: 'home', component: () => import('@/views/HomePage.vue') },
];

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  routes,
});

router.beforeEach(async (to: RouteLocationNormalized) => {
  const prenom = await getPrenom();
  if (!prenom && to.name !== 'bienvenue') return { name: 'bienvenue' };
  if (prenom && to.name === 'bienvenue') return { name: 'home' };
  return true;
});

export default router;
EOF

# ---------------------------------------------------------------------------
# 6. SQLite (profil + cache) — natif sur Android, jeep-sqlite sur le web
# ---------------------------------------------------------------------------
cat > src/services/db.ts <<'EOF'
import { Capacitor } from '@capacitor/core';
import {
  CapacitorSQLite,
  SQLiteConnection,
  type SQLiteDBConnection,
} from '@capacitor-community/sqlite';

const DB_NAME = 'cap_lycee';
const FALLBACK_KEY = 'prenom_fallback';
const isWeb = Capacitor.getPlatform() === 'web';

const sqlite = new SQLiteConnection(CapacitorSQLite);
let db: SQLiteDBConnection | null = null;

const SCHEMA = `
CREATE TABLE IF NOT EXISTS profile (
  id INTEGER PRIMARY KEY CHECK (id = 1),
  prenom TEXT
);
INSERT OR IGNORE INTO profile (id, prenom) VALUES (1, NULL);

CREATE TABLE IF NOT EXISTS cache (
  key TEXT PRIMARY KEY NOT NULL,
  value TEXT NOT NULL,
  updated_at INTEGER NOT NULL
);
`;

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

  db =
    consistent && exists
      ? await sqlite.retrieveConnection(DB_NAME, false)
      : await sqlite.createConnection(DB_NAME, false, 'no-encryption', 1, false);

  await db.open();
  await db.execute(SCHEMA);
}

async function persist(): Promise<void> {
  if (isWeb) await sqlite.saveToStore(DB_NAME);
}

// --- Profil -----------------------------------------------------------------

export async function getPrenom(): Promise<string | null> {
  let value: unknown = null;
  if (db) {
    const res = await db.query('SELECT prenom FROM profile WHERE id = 1;');
    value = res.values?.[0]?.prenom ?? null;
  } else {
    value = localStorage.getItem(FALLBACK_KEY);
  }
  const prenom = typeof value === 'string' ? value.trim() : '';
  return prenom || null;
}

export async function setPrenom(prenom: string): Promise<void> {
  const clean = prenom.trim();
  if (db) {
    await db.run('UPDATE profile SET prenom = ? WHERE id = 1;', [clean]);
    await persist();
  } else {
    localStorage.setItem(FALLBACK_KEY, clean);
  }
}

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

# ---------------------------------------------------------------------------
# 7. Supabase (client + schéma SQL fictif) et données
# ---------------------------------------------------------------------------
cat > src/services/supabase.ts <<'EOF'
import { createClient } from '@supabase/supabase-js';

export const supabase = createClient(
  import.meta.env.VITE_SUPABASE_URL,
  import.meta.env.VITE_SUPABASE_ANON_KEY,
);
EOF

cat > supabase/schema.sql <<'EOF'
-- À coller dans Supabase > SQL Editor quand tu passeras aux vraies données.
create table if not exists public.subjects (
  id text primary key,
  name text not null,
  icon text not null check (icon in ('math', 'physics', 'history', 'french')),
  tint text not null check (tint in ('sky', 'green', 'violet')),
  chapters_total int not null default 0,
  chapters_done int not null default 0,
  position int not null default 0
);

alter table public.subjects enable row level security;

create policy "subjects lisibles par tous"
  on public.subjects for select using (true);

insert into public.subjects (id, name, icon, tint, chapters_total, chapters_done, position) values
  ('maths',   'Mathématiques',       'math',    'sky',    12, 5, 1),
  ('physique','Physique-Chimie',     'physics', 'green',   9, 3, 2),
  ('histoire','Histoire-Géographie', 'history', 'violet', 10, 4, 3),
  ('francais','Français',            'french',  'sky',    14, 6, 4)
on conflict (id) do nothing;
EOF

cat > src/data/types.ts <<'EOF'
export type SubjectIcon = 'math' | 'physics' | 'history' | 'french';
export type Tint = 'sky' | 'green' | 'violet';

export interface Subject {
  id: string;
  name: string;
  icon: SubjectIcon;
  tint: Tint;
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

cat > src/data/mock.ts <<'EOF'
import type { LastLesson, Subject } from './types';

export const MOCK_SUBJECTS: Subject[] = [
  { id: 'maths', name: 'Mathématiques', icon: 'math', tint: 'sky', chapters_total: 12, chapters_done: 5, position: 1 },
  { id: 'physique', name: 'Physique-Chimie', icon: 'physics', tint: 'green', chapters_total: 9, chapters_done: 3, position: 2 },
  { id: 'histoire', name: 'Histoire-Géographie', icon: 'history', tint: 'violet', chapters_total: 10, chapters_done: 4, position: 3 },
  { id: 'francais', name: 'Français', icon: 'french', tint: 'sky', chapters_total: 14, chapters_done: 6, position: 4 },
];

export const MOCK_LAST_LESSON: LastLesson = {
  id: 'maths-ch4',
  icon: 'math',
  subject: 'Mathématiques',
  chapter: 'Chapitre 4',
  title: 'Les fonctions affines',
  progress: 44,
};

export const MOCK_WEEK_MINUTES = [45, 70, 30, 85, 20, 50, 35];
export const MOCK_GOAL = { days_done: 4, days_target: 5 };
EOF

cat > src/services/dataService.ts <<'EOF'
import { supabase } from './supabase';
import { cacheGet, cacheSet } from './db';
import { MOCK_GOAL, MOCK_LAST_LESSON, MOCK_SUBJECTS, MOCK_WEEK_MINUTES } from '@/data/mock';
import type { HomeData, Subject } from '@/data/types';

const USE_MOCK = import.meta.env.VITE_USE_MOCK !== 'false';

async function fetchSubjects(): Promise<Subject[]> {
  if (USE_MOCK) return MOCK_SUBJECTS;
  try {
    const { data, error } = await supabase.from('subjects').select('*').order('position');
    if (error) throw error;
    await cacheSet('subjects', data); // copie locale pour le hors-ligne
    return data as Subject[];
  } catch (e) {
    console.warn('[Supabase] indisponible, lecture du cache SQLite', e);
    return (await cacheGet<Subject[]>('subjects')) ?? MOCK_SUBJECTS;
  }
}

export async function loadHome(): Promise<HomeData> {
  const subjects = await fetchSubjects();
  // TODO Supabase : remplacer ces trois blocs fictifs quand les tables existeront
  return {
    lastLesson: MOCK_LAST_LESSON,
    weekMinutes: MOCK_WEEK_MINUTES,
    goal: MOCK_GOAL,
    subjects,
  };
}
EOF

# ---------------------------------------------------------------------------
# 8. Composants : icônes + logo
# ---------------------------------------------------------------------------
cat > src/components/Icon.vue <<'EOF'
<script setup lang="ts">
const PATHS: Record<string, string> = {
  math: 'M18 5H6l6 7-6 7h12',
  physics: 'M10 3v6l-5 9a2 2 0 0 0 2 3h10a2 2 0 0 0 2-3l-5-9V3M8 3h8',
  history: 'M3 21h18M5 21V10M10 21V10M14 21V10M19 21V10M3 10l9-6 9 6',
  french: 'M4 5a2 2 0 0 1 2-2h13v16H6a2 2 0 0 0-2 2z',
  bell: 'M6 9a6 6 0 0 1 12 0c0 6 3 7 3 7H3s3-1 3-7M10 20a2 2 0 0 0 4 0',
  search: 'M21 21l-4.3-4.3M11 18a7 7 0 1 0 0-14 7 7 0 0 0 0 14z',
  home: 'M3 11l9-8 9 8v10H3z',
  course: 'M4 5a2 2 0 0 1 2-2h13v16H6a2 2 0 0 0-2 2z',
  practice: 'M12 20h9M16.5 3.5a2.1 2.1 0 0 1 3 3L7 19l-4 1 1-4z',
  user: 'M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM4 21c0-4 4-6 8-6s8 2 8 6',
  chevron: 'M9 6l6 6-6 6',
  play: 'M8 5l11 7-11 7z',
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

cat > src/components/AppLogo.vue <<'EOF'
<script setup lang="ts">
withDefaults(defineProps<{ size?: number }>(), { size: 88 });
</script>

<template>
  <svg :width="size" :height="size" viewBox="0 0 200 200" role="img" aria-label="Logo Cap Lycée">
    <rect width="200" height="200" rx="44" fill="#1a73c8" />
    <g transform="translate(30 30) scale(0.7)">
      <path d="M20 92C45 82 75 83 100 100V168C75 152 45 152 20 162Z" fill="#ffffff" />
      <path d="M180 92C155 82 125 83 100 100V168C125 152 155 152 180 162Z" fill="#dceefc" />
      <path d="M100 100V168" stroke="#6d4ae0" stroke-width="5" stroke-linecap="round" />
      <path d="M100 100V30M78 52L100 30L122 52" fill="none" stroke="#7be0ae" stroke-width="12" stroke-linecap="round" stroke-linejoin="round" />
    </g>
  </svg>
</template>
EOF

# Logo source pour l'icône Android + splash (fond transparent, symbole centré)
cat > assets/logo.svg <<'EOF'
<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024">
  <g transform="translate(212 212) scale(3)">
    <path d="M20 92C45 82 75 83 100 100V168C75 152 45 152 20 162Z" fill="#ffffff"/>
    <path d="M180 92C155 82 125 83 100 100V168C125 152 155 152 180 162Z" fill="#dceefc"/>
    <path d="M100 100V168" stroke="#6d4ae0" stroke-width="5" stroke-linecap="round"/>
    <path d="M100 100V30M78 52L100 30L122 52" fill="none" stroke="#7be0ae" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>
  </g>
</svg>
EOF

# ---------------------------------------------------------------------------
# 9. Page Bienvenue (prénom absent de SQLite)
# ---------------------------------------------------------------------------
cat > src/views/BienvenuePage.vue <<'EOF'
<template>
  <ion-page>
    <ion-content :fullscreen="true">
      <form class="welcome" @submit.prevent="submit">
        <AppLogo :size="88" />
        <h1>Bienvenue sur Cap Lycée</h1>
        <p class="lead">Révise tes cours, retrouve tes astuces et pratique à ton rythme.</p>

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

        <button type="submit" class="cta" :disabled="saving">
          {{ saving ? 'Enregistrement…' : 'Continuer' }}
        </button>
      </form>
    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import { computed, ref } from 'vue';
import { useRouter } from 'vue-router';
import { IonPage, IonContent } from '@ionic/vue';
import AppLogo from '@/components/AppLogo.vue';
import { setPrenom } from '@/services/db';

const router = useRouter();
const prenom = ref('');
const touched = ref(false);
const saving = ref(false);
const valid = computed(() => prenom.value.trim().length >= 2);

async function submit() {
  touched.value = true;
  if (!valid.value || saving.value) return;
  saving.value = true;
  try {
    await setPrenom(prenom.value);
    await router.replace('/home');
  } finally {
    saving.value = false;
  }
}
</script>

<style scoped>
.welcome {
  min-height: 100%;
  box-sizing: border-box;
  padding: calc(env(safe-area-inset-top, 0px) + 48px) 24px calc(env(safe-area-inset-bottom, 0px) + 24px);
  display: flex;
  flex-direction: column;
  justify-content: center;
  gap: 12px;
}
h1 { margin: 16px 0 0; font-size: 26px; font-weight: 700; }
.lead { margin: 0 0 16px; font-size: 15px; line-height: 1.5; color: var(--c-muted); }
.field { font-size: 14px; font-weight: 600; }
input {
  height: 52px;
  padding: 0 14px;
  font: inherit;
  font-size: 16px;
  color: var(--c-ink);
  background: #fff;
  border: 1px solid var(--c-border);
  border-radius: 12px;
  outline: none;
}
input:focus-visible { border-color: var(--c-sky); box-shadow: 0 0 0 3px var(--c-sky-tint); }
.error { margin: 0; font-size: 13px; color: #b3261e; }
.cta {
  margin-top: 8px;
  height: 52px;
  border: 0;
  border-radius: 12px;
  background: var(--c-sky);
  color: #fff;
  font: inherit;
  font-size: 16px;
  font-weight: 600;
  cursor: pointer;
}
.cta:disabled { opacity: 0.6; }
</style>
EOF

# ---------------------------------------------------------------------------
# 10. Page Accueil (Palette C) — boutons volontairement non fonctionnels
# ---------------------------------------------------------------------------
cat > src/views/HomePage.vue <<'EOF'
<template>
  <ion-page>
    <ion-content :fullscreen="true">
      <div class="wrap">
        <header class="top">
          <div>
            <div class="date">{{ today }}</div>
            <h1>Bonjour, {{ prenom }}</h1>
          </div>
          <button class="icon-btn" aria-label="Notifications" @click="soon('Notifications')">
            <Icon name="bell" />
          </button>
        </header>

        <label class="search">
          <Icon name="search" />
          <input
            type="search"
            placeholder="Rechercher une leçon ou une notion"
            @keyup.enter="soon('La recherche')"
          />
        </label>

        <template v-if="data">
          <section class="card resume">
            <div class="resume-row">
              <span class="badge badge-main"><Icon :name="data.lastLesson.icon" /></span>
              <div class="resume-text">
                <div class="label">REPRENDRE</div>
                <div class="resume-title">{{ data.lastLesson.title }}</div>
                <div class="meta">{{ data.lastLesson.subject }} · {{ data.lastLesson.chapter }}</div>
              </div>
              <button class="play" aria-label="Reprendre la leçon" @click="soon('La reprise de leçon')">
                <Icon name="play" />
              </button>
            </div>
            <div class="progress-row">
              <div class="track"><div class="fill" :style="{ width: data.lastLesson.progress + '%' }"></div></div>
              <span class="pct">{{ data.lastLesson.progress }} %</span>
            </div>
          </section>

          <section class="card">
            <div class="card-head">
              <h2>Temps d’étude</h2>
              <span class="chip">Objectif {{ data.goal.days_done }} j / {{ data.goal.days_target }}</span>
            </div>
            <div class="bars">
              <div v-for="(d, i) in week" :key="i" class="bar-col">
                <div class="bar" :class="{ today: d.today }" :style="{ height: d.height + 'px' }"></div>
                <span class="bar-label" :class="{ today: d.today }">{{ d.label }}</span>
              </div>
            </div>
          </section>

          <section>
            <h2>Matières</h2>
            <button v-for="s in data.subjects" :key="s.id" class="row" @click="soon(s.name)">
              <span class="badge" :style="{ background: TINT[s.tint].bg, color: TINT[s.tint].fg }">
                <Icon :name="s.icon" />
              </span>
              <span class="row-text">
                <span class="row-title">{{ s.name }}</span>
                <span class="meta">{{ s.chapters_total }} chapitres · {{ s.chapters_done }} terminés</span>
              </span>
              <Icon name="chevron" class="chev" />
            </button>
          </section>
        </template>
      </div>

      <nav class="tabs" slot="fixed" aria-label="Navigation principale">
        <button
          v-for="t in tabs"
          :key="t.id"
          :class="{ active: t.id === 'home' }"
          :aria-label="t.label"
          @click="t.id === 'home' || soon(t.label)"
        >
          <Icon :name="t.icon" />
          {{ t.label }}
        </button>
      </nav>
    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue';
import { IonPage, IonContent, toastController } from '@ionic/vue';
import Icon from '@/components/Icon.vue';
import { getPrenom } from '@/services/db';
import { loadHome } from '@/services/dataService';
import type { HomeData, Tint } from '@/data/types';

const TINT: Record<Tint, { bg: string; fg: string }> = {
  sky: { bg: '#dceefc', fg: '#1a73c8' },
  green: { bg: '#e3f6ec', fg: '#0e6b45' },
  violet: { bg: '#ece7fd', fg: '#6d4ae0' },
};

const tabs = [
  { id: 'home', label: 'Accueil', icon: 'home' },
  { id: 'courses', label: 'Cours', icon: 'course' },
  { id: 'practice', label: 'Pratique', icon: 'practice' },
  { id: 'profile', label: 'Profil', icon: 'user' },
];

const prenom = ref('');
const data = ref<HomeData | null>(null);

const today = computed(() =>
  new Date().toLocaleDateString('fr-FR', { weekday: 'long', day: 'numeric', month: 'long' }),
);

// 7 derniers jours, aujourd'hui en dernier
const week = computed(() => {
  const minutes = data.value?.weekMinutes ?? [];
  const max = Math.max(1, ...minutes);
  return minutes.map((m, i) => {
    const date = new Date();
    date.setDate(date.getDate() - (minutes.length - 1 - i));
    return {
      label: date.toLocaleDateString('fr-FR', { weekday: 'narrow' }).toUpperCase(),
      height: Math.max(6, Math.round((m / max) * 60)),
      today: i === minutes.length - 1,
    };
  });
});

// Tous les boutons sont des maquettes pour l'instant : un message "bientôt disponible"
async function soon(label: string) {
  const toast = await toastController.create({
    message: `${label} : bientôt disponible`,
    duration: 1800,
    position: 'top',
  });
  await toast.present();
}

onMounted(async () => {
  prenom.value = (await getPrenom()) ?? '';
  data.value = await loadHome();
});
</script>

<style scoped>
button { font-family: inherit; cursor: pointer; border: 0; background: none; padding: 0; color: inherit; }
button:focus-visible, input:focus-visible { outline: 2px solid var(--c-sky); outline-offset: 2px; }

.wrap {
  padding: calc(env(safe-area-inset-top, 0px) + 24px) 20px 104px;
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.top { display: flex; justify-content: space-between; align-items: center; }
.date { font-size: 12px; font-weight: 600; letter-spacing: 0.4px; color: var(--c-muted); text-transform: uppercase; }
h1 { margin: 2px 0 0; font-size: 24px; font-weight: 700; }
h2 { margin: 0; font-size: 14px; font-weight: 700; }

.icon-btn {
  width: 44px; height: 44px; border-radius: 12px; background: #fff;
  border: 1px solid var(--c-border); display: flex; align-items: center; justify-content: center;
}

.search {
  display: flex; align-items: center; gap: 10px; height: 48px; padding: 0 14px;
  background: #fff; border: 1px solid var(--c-border); border-radius: 12px; color: var(--c-muted);
}
.search input { flex: 1; border: 0; outline: 0; background: none; font: inherit; font-size: 14px; color: var(--c-ink); }

.card {
  background: #fff; border: 1px solid var(--c-border); border-radius: 14px; padding: 16px;
  display: flex; flex-direction: column; gap: 12px;
}
.card-head { display: flex; justify-content: space-between; align-items: baseline; }
.chip { font-size: 12px; font-weight: 600; color: var(--c-green); background: var(--c-green-tint); padding: 3px 8px; border-radius: 6px; }

.resume-row { display: flex; align-items: center; gap: 14px; }
.resume-text { flex: 1; }
.label { font-size: 12px; font-weight: 600; color: var(--c-sky); }
.resume-title { margin-top: 1px; font-size: 16px; font-weight: 700; }
.meta { display: block; margin-top: 2px; font-size: 12px; color: var(--c-muted); }
.play {
  width: 44px; height: 44px; border-radius: 22px; background: var(--c-violet); color: #fff;
  display: flex; align-items: center; justify-content: center;
}

.badge {
  width: 44px; height: 44px; border-radius: 12px; flex: none;
  display: flex; align-items: center; justify-content: center;
}
.badge-main { width: 48px; height: 48px; background: var(--c-sky); color: #fff; }

.progress-row { display: flex; align-items: center; gap: 10px; }
.track { flex: 1; height: 4px; border-radius: 2px; background: #e6edf6; }
.fill { height: 4px; border-radius: 2px; background: var(--c-sky); }
.pct { font-size: 12px; font-weight: 600; }

.bars { display: flex; gap: 10px; align-items: flex-end; height: 78px; }
.bar-col { flex: 1; display: flex; flex-direction: column; align-items: center; justify-content: flex-end; gap: 6px; }
.bar { width: 100%; border-radius: 6px; background: var(--c-bar); }
.bar.today { background: var(--c-violet); }
.bar-label { font-size: 11px; font-weight: 500; color: var(--c-muted); }
.bar-label.today { font-weight: 600; color: var(--c-ink); }

.row {
  display: flex; align-items: center; gap: 14px; width: 100%; min-height: 56px;
  padding: 12px 0; text-align: left; border-bottom: 1px solid var(--c-border);
}
.row-text { flex: 1; }
.row-title { display: block; font-size: 15px; font-weight: 600; }
.chev { color: var(--c-muted); }

.tabs {
  position: absolute; left: 0; right: 0; bottom: 0;
  display: flex; justify-content: space-around; align-items: center;
  background: #fff; border-top: 1px solid var(--c-border);
  padding: 8px 0 calc(env(safe-area-inset-bottom, 0px) + 8px);
}
.tabs button {
  min-width: 60px; min-height: 48px; display: flex; flex-direction: column;
  align-items: center; justify-content: center; gap: 3px;
  font-size: 11px; font-weight: 600; color: var(--c-muted);
}
.tabs button.active { color: var(--c-sky); }
</style>
EOF

echo ""
echo "Fichiers créés. Étape suivante : ionic serve"
