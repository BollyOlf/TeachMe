<template>
  <ion-page>
    <ion-content :fullscreen="true">
      <div class="page">
        <header>
          <div class="eyebrow">Série {{ serie }}</div>
          <h1 class="title">Pratique</h1>
        </header>

        <div class="seg-ctl" role="tablist" aria-label="Pratique">
          <button role="tab" :aria-selected="tab === 'quiz'" :class="{ on: tab === 'quiz' }" @click="selectTab('quiz')">Quiz</button>
          <button role="tab" :aria-selected="tab === 'tips'" :class="{ on: tab === 'tips' }" @click="selectTab('tips')">Astuces</button>
        </div>

        <div v-if="tab === 'quiz'">
          <button v-for="z in quizzes" :key="z.id" class="row" @click="router.navigate(`/quiz/${z.id}`, 'forward', 'push')">
            <span class="badge" :style="{ background: TINT[z.subject_tint].bg, color: TINT[z.subject_tint].fg }"><AppIcon :name="z.subject_icon" /></span>
            <span class="row-text">
              <span class="row-title">{{ z.subject_name }} · {{ z.title }}</span>
              <span class="meta">
                {{ z.questions_count }} questions<template v-if="z.best_score !== null"> · Meilleur score : {{ z.best_score }}/{{ z.questions_count }}</template>
              </span>
            </span>
            <AppIcon name="chevron" class="chev" />
          </button>
          <p v-if="!quizzes.length" class="empty">Aucun quiz pour le moment.</p>
        </div>

        <div v-else class="tips">
          <article v-for="t in tips" :key="t.id" class="card">
            <div class="card-head">
              <h2 class="sec">{{ t.title }}</h2>
              <span class="chip violet">{{ t.category }}</span>
            </div>
            <p class="body">{{ t.body }}</p>
          </article>
        </div>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import { ref } from 'vue';
import { IonPage, IonContent, onIonViewWillEnter, useIonRouter } from '@ionic/vue';
import AppIcon from '@/components/AppIcon.vue';
import { TINT } from '@/data/ui';
import type { QuizItem, Tip } from '@/data/types';
import { getProfile, listTips, quizzesForSerie } from '@/services/repo';
import { pratiqueTab } from '@/services/state';

const router = useIonRouter();
const tab = ref<'quiz' | 'tips'>(pratiqueTab.value);
const serie = ref('');
const quizzes = ref<QuizItem[]>([]);
const tips = ref<Tip[]>([]);

function selectTab(next: 'quiz' | 'tips') {
  tab.value = next;
  pratiqueTab.value = next;
}

onIonViewWillEnter(async () => {
  tab.value = pratiqueTab.value;

  const p = await getProfile();
  if (!p.serie_id) return;
  serie.value = p.serie_id;
  [quizzes.value, tips.value] = await Promise.all([quizzesForSerie(p.serie_id), listTips()]);
});
</script>

<style scoped>
.tips { display: flex; flex-direction: column; gap: 12px; }
.body { margin: 0; font-size: 14px; line-height: 1.55; color: var(--c-muted); }
</style>
