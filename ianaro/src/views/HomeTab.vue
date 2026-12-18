<template>
  <ion-page>
    <ion-content :fullscreen="true">
      <div class="page">
        <header class="top">
          <div>
            <div class="eyebrow">{{ today }}</div>
            <h1 class="title">Bonjour, {{ profile?.prenom }}</h1>
          </div>
          <div class="streak" :class="{ off: streak === 0 }" :aria-label="`Série de ${streak} jours`">
            <AppIcon name="flame" :size="18" /> {{ streak }} j
          </div>
        </header>

        <form class="search" role="search" @submit.prevent="search">
          <AppIcon name="search" />
          <input v-model="q" type="search" placeholder="Rechercher une leçon ou une notion" aria-label="Rechercher une leçon" />
        </form>

        <button v-if="account && !account.activated" class="account-cta" type="button" @click="openProfil">
          <span class="account-cta-icon"><AppIcon name="shield" :size="20" /></span>
          <span class="account-cta-text">
            <strong>Active ton compte</strong>
            <span>Profite de toutes les fonctionnalités de Cap Lycée.</span>
          </span>
          <AppIcon name="chevron" class="chev" />
        </button>

        <section v-if="resume" class="card">
          <button class="resume-row" @click="openLesson(resume.id)">
            <span class="badge main"><AppIcon :name="resume.subject_icon" /></span>
            <span class="resume-text">
              <span class="label">{{ resume.progress > 0 ? 'REPRENDRE' : 'COMMENCER' }}</span>
              <span class="resume-title">{{ resume.title }}</span>
              <span class="meta">{{ resume.subject_name }} · Chapitre {{ resume.chapter }}</span>
            </span>
            <span class="play"><AppIcon name="play" /></span>
          </button>
          <div class="progress-row">
            <div class="track"><div class="fill" :style="{ width: resume.progress + '%' }"></div></div>
            <span class="pct">{{ resume.progress }} %</span>
          </div>
        </section>
        <section v-else-if="profile" class="card">
          <div class="sec">Bravo, tu as terminé toutes les leçons !</div>
          <span class="meta">Entraîne-toi avec les quiz de l’onglet Pratique.</span>
        </section>

        <section class="card">
          <div class="card-head">
            <h2 class="sec">Temps d’étude</h2>
            <span class="chip" :class="{ sky: today_min < (profile?.daily_goal ?? 30) }">
              Aujourd’hui {{ today_min }} / {{ profile?.daily_goal }} min
            </span>
          </div>
          <div class="bars">
            <div v-for="d in week" :key="d.day" class="bar-col">
              <div class="bar" :class="{ today: d.today }" :style="{ height: barHeight(d.minutes) + 'px' }"></div>
              <span class="bar-label" :class="{ today: d.today }">{{ d.label }}</span>
            </div>
          </div>
          <span v-if="!hasActivity" class="meta">Termine une leçon ou un quiz pour lancer ta série.</span>
        </section>

        <section>
          <div class="card-head">
            <h2 class="sec">Mes matières</h2>
            <span v-if="profile?.serie_id" class="chip sky">Série {{ profile.serie_id }}</span>
          </div>
          <button v-for="s in subjects" :key="s.id" class="row" @click="openSubject(s.id)">
            <span class="badge" :style="{ background: TINT[s.tint].bg, color: TINT[s.tint].fg }"><AppIcon :name="s.icon" /></span>
            <span class="row-text">
              <span class="row-title">{{ s.name }}</span>
              <span class="meta">{{ s.lessons_total }} leçons · {{ s.lessons_done }} terminées</span>
            </span>
            <AppIcon name="chevron" class="chev" />
          </button>
        </section>

        <section v-if="dailyTip" class="card tip">
          <div class="label">ASTUCE DU JOUR</div>
          <div class="tip-title">{{ dailyTip.title }}</div>
          <p class="tip-body">{{ dailyTip.body }}</p>
          <button class="more" @click="openTips">Voir toutes les astuces</button>
        </section>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import { computed, ref } from 'vue';
import { IonPage, IonContent, onIonViewWillEnter, useIonRouter } from '@ionic/vue';
import AppIcon from '@/components/AppIcon.vue';
import { TINT } from '@/data/ui';
import type { Account, DayStat, LessonItem, Profile, SubjectItem, Tip } from '@/data/types';
import { getAccount, getProfile, listTips, resumeLesson, streakDays, studyWeek, subjectsForSerie, todayMinutes } from '@/services/repo';
import { pratiqueTab } from '@/services/state';

const router = useIonRouter();
const profile = ref<Profile | null>(null);
const subjects = ref<SubjectItem[]>([]);
const resume = ref<LessonItem | null>(null);
const week = ref<DayStat[]>([]);
const streak = ref(0);
const today_min = ref(0);
const dailyTip = ref<Tip | null>(null);
const account = ref<Account | null>(null);
const q = ref('');

const today = computed(() => new Date().toLocaleDateString('fr-FR', { weekday: 'long', day: 'numeric', month: 'long' }));
const hasActivity = computed(() => week.value.some((d) => d.minutes > 0));
const maxMin = computed(() => Math.max(profile.value?.daily_goal ?? 30, ...week.value.map((d) => d.minutes)));
const barHeight = (m: number) => Math.max(6, Math.round((m / maxMin.value) * 60));

onIonViewWillEnter(async () => {
  const [p, a] = await Promise.all([getProfile(), getAccount()]);
  profile.value = p;
  account.value = a;
  if (!p.serie_id) return;
  [subjects.value, resume.value, week.value, streak.value, today_min.value] = await Promise.all([
    subjectsForSerie(p.serie_id), resumeLesson(p.serie_id), studyWeek(), streakDays(), todayMinutes(),
  ]);
  const tips = await listTips();
  const dayIndex = Math.floor(Date.now() / 86400000);
  dailyTip.value = tips.length ? tips[dayIndex % tips.length] : null;
});

const openLesson = (id: string) => router.navigate(`/lecon/${id}`, 'forward', 'push');
const openSubject = (id: string) => router.navigate(`/matiere/${id}`, 'forward', 'push');
const openProfil = () => router.navigate('/tabs/profil', 'forward', 'push');
const openTips = () => {
  pratiqueTab.value = 'tips';
  router.navigate('/tabs/pratique', 'forward', 'push');
};
function search() {
  const term = q.value.trim();
  router.navigate(term ? `/tabs/cours?q=${encodeURIComponent(term)}` : '/tabs/cours', 'forward', 'push');
}
</script>

<style scoped>
.top { display: flex; justify-content: space-between; align-items: center; gap: 12px; }
.streak { display: flex; align-items: center; gap: 4px; height: 36px; padding: 0 12px; border-radius: 18px; background: #fff3e6; color: #b45309; font-size: 14px; font-weight: 700; }
.streak.off { background: #eef3fa; color: var(--c-muted); }

.account-cta {
  display: flex;
  align-items: center;
  gap: 12px;
  width: 100%;
  padding: 14px;
  text-align: left;
  border-radius: 16px;
  border: 1px solid #dbe7f5;
  background: linear-gradient(135deg, #eef6ff 0%, #f4efff 100%);
}
.account-cta-icon {
  flex: none;
  width: 42px;
  height: 42px;
  border-radius: 13px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: #fff;
  background: linear-gradient(140deg, #1a73c8 0%, #6d4ae0 100%);
}
.account-cta-text {
  flex: 1;
  min-width: 0;
  display: flex;
  flex-direction: column;
  gap: 2px;
}
.account-cta-text strong {
  font-size: 14.5px;
  font-weight: 700;
  color: var(--c-ink);
}
.account-cta-text span {
  font-size: 12.5px;
  line-height: 1.35;
  color: var(--c-muted);
}

.resume-row { display: flex; align-items: center; gap: 14px; width: 100%; text-align: left; }
.badge.main { width: 48px; height: 48px; background: var(--c-sky); color: #fff; }
.resume-text { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 4px; }
.label { font-size: 12px; font-weight: 600; letter-spacing: 0.4px; color: var(--c-sky); }
.resume-title { margin: 0; font-size: 16px; font-weight: 700; line-height: 1.3; }
.resume-text .meta { margin-top: 0; line-height: 1.45; }
.play { width: 44px; height: 44px; border-radius: 22px; background: var(--c-violet); color: #fff; display: flex; align-items: center; justify-content: center; flex: none; }
.progress-row { display: flex; align-items: center; gap: 10px; }

.bars { display: flex; gap: 10px; align-items: flex-end; height: 78px; }
.bar-col { flex: 1; display: flex; flex-direction: column; align-items: center; justify-content: flex-end; gap: 6px; }
.bar { width: 100%; border-radius: 6px; background: var(--c-bar); }
.bar.today { background: var(--c-violet); }
.bar-label { font-size: 11px; font-weight: 500; color: var(--c-muted); }
.bar-label.today { font-weight: 600; color: var(--c-ink); }

.tip { background: var(--c-ink); color: #fff; border-color: var(--c-ink); gap: 6px; }
.tip .label { color: #ffd166; }
.tip-title { font-size: 16px; font-weight: 700; }
.tip-body { margin: 0; font-size: 14px; line-height: 1.5; color: #d6e0f0; }
.more { align-self: flex-start; min-height: 44px; font-size: 14px; font-weight: 600; color: #8ec5f0; }
</style>
