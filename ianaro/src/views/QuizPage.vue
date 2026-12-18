<template>
  <ion-page>
    <ion-content :fullscreen="true">
      <div class="page">
        <TopBar :title="quiz ? quiz.subject_name + ' · ' + quiz.title : ''" fallback="/tabs/pratique" />

        <template v-if="quiz && total > 0 && !finished">
          <div class="progress-row">
            <div class="track"><div class="fill" :style="{ width: (index / total) * 100 + '%' }"></div></div>
            <span class="pct">{{ index + 1 }} / {{ total }}</span>
          </div>

          <h1 class="q">{{ current.prompt }}</h1>

          <div class="list" role="radiogroup" :aria-label="current.prompt">
            <button
              v-for="(o, i) in current.options" :key="i" class="opt"
              :class="{ sel: !validated && selected === i, ok: validated && i === current.answer_index, ko: validated && selected === i && i !== current.answer_index }"
              role="radio" :aria-checked="selected === i" :disabled="validated" @click="selected = i"
            >
              <span class="opt-text"><span class="opt-title o">{{ o }}</span></span>
              <span v-if="validated && i === current.answer_index" class="mark ok"><AppIcon name="check" :size="16" /></span>
              <span v-else-if="validated && selected === i" class="mark ko"><AppIcon name="x" :size="16" /></span>
              <span v-else class="radio" :class="{ on: selected === i }"><AppIcon v-if="selected === i" name="check" :size="16" /></span>
            </button>
          </div>

          <p v-if="validated" class="explain" role="status">
            <strong>{{ selected === current.answer_index ? 'Bonne réponse !' : 'Pas tout à fait.' }}</strong> {{ current.explanation }}
          </p>

          <button v-if="!validated" class="cta bottom" :disabled="selected === null" @click="validate">Valider</button>
          <button v-else class="cta bottom" @click="next">{{ index + 1 < total ? 'Question suivante' : 'Voir mon résultat' }}</button>
        </template>

        <section v-else-if="quiz && finished" class="result">
          <div class="score" :class="{ good: score / total >= 0.6 }">{{ score }} / {{ total }}</div>
          <h1 class="title">{{ message }}</h1>
          <p class="lead">Ton résultat est enregistré. +5 min d’étude ajoutées.</p>
          <div class="actions">
            <button class="cta" @click="restart"><AppIcon name="refresh" :size="18" /> Rejouer</button>
            <button class="cta ghost" @click="leave">Retour</button>
          </div>
        </section>

        <p v-else-if="loaded" class="empty">{{ quiz ? 'Ce quiz ne contient aucune question.' : 'Quiz introuvable.' }}</p>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import { computed, ref } from 'vue';
import { useRoute } from 'vue-router';
import { IonPage, IonContent, onIonViewWillEnter, onIonViewWillLeave, useIonRouter } from '@ionic/vue';
import AppIcon from '@/components/AppIcon.vue';
import TopBar from '@/components/TopBar.vue';
import type { QuizFull } from '@/data/types';
import { logStudy, quizById, saveQuizResult } from '@/services/repo';

const route = useRoute();
const router = useIonRouter();
const quiz = ref<QuizFull | null>(null);
const loaded = ref(false);
const index = ref(0);
const selected = ref<number | null>(null);
const validated = ref(false);
const score = ref(0);
const finished = ref(false);
let sessionStartedAt = 0;
let sessionLogged = false;

const total = computed(() => quiz.value?.questions.length ?? 0);
const current = computed(() => quiz.value!.questions[index.value]);
const message = computed(() => {
  const r = total.value ? score.value / total.value : 0;
  return r === 1 ? 'Parfait, 100 % de réussite !' : r >= 0.6 ? 'Bien joué, continue comme ça !' : 'Courage, relis la leçon et réessaie.';
});

function reset() {
  index.value = 0;
  selected.value = null;
  validated.value = false;
  score.value = 0;
  finished.value = false;
  sessionStartedAt = Date.now();
  sessionLogged = false;
}

onIonViewWillEnter(async () => {
  quiz.value = await quizById(String(route.params.id));
  loaded.value = true;
  reset();
});

onIonViewWillLeave(async () => {
  await flushStudySession();
});

function validate() {
  if (selected.value === null) return;
  validated.value = true;
  if (selected.value === current.value.answer_index) score.value++;
}

async function next() {
  if (index.value + 1 < total.value) {
    index.value++;
    selected.value = null;
    validated.value = false;
    return;
  }
  finished.value = true;
  if (quiz.value && !sessionLogged) {
    const minutes = Math.floor((Date.now() - sessionStartedAt) / 60000);
    sessionLogged = true;
    await saveQuizResult(quiz.value.id, score.value, total.value, minutes);
  }
}

async function flushStudySession() {
  if (sessionLogged || !sessionStartedAt) return;
  sessionLogged = true;
  const minutes = Math.floor((Date.now() - sessionStartedAt) / 60000);
  if (minutes > 0) await logStudy(minutes);
}

const restart = reset;
function leave() {
  if (router.canGoBack()) router.back();
  else router.navigate('/tabs/pratique', 'back', 'replace');
}
</script>

<style scoped>
.progress-row { display: flex; align-items: center; gap: 10px; }
.q { margin: 4px 0; font-size: 20px; font-weight: 700; line-height: 1.35; }
.list { display: flex; flex-direction: column; gap: 10px; }
.opt-title.o { font-size: 15px; font-weight: 600; }
.opt:disabled { cursor: default; }
.opt.ok { border-color: #2fb67c; box-shadow: 0 0 0 1px #2fb67c; background: var(--c-green-tint); }
.opt.ko { border-color: #d64545; box-shadow: 0 0 0 1px #d64545; background: #fdecec; }
.mark { width: 24px; height: 24px; border-radius: 12px; flex: none; display: flex; align-items: center; justify-content: center; color: #fff; }
.mark.ok { background: #2fb67c; }
.mark.ko { background: #d64545; }
.explain { margin: 0; padding: 14px; border-radius: 12px; background: #fff; border: 1px solid var(--c-border); font-size: 14px; line-height: 1.55; }
.cta.bottom { margin-top: auto; }

.result { flex: 1; display: flex; flex-direction: column; align-items: center; justify-content: center; text-align: center; gap: 8px; }
.score { width: 132px; height: 132px; border-radius: 66px; display: flex; align-items: center; justify-content: center; font-size: 32px; font-weight: 700; background: var(--c-sky-tint); color: var(--c-sky); margin-bottom: 12px; }
.score.good { background: var(--c-green-tint); color: var(--c-green); }
.actions { width: 100%; display: flex; flex-direction: column; gap: 12px; margin-top: 20px; }
.actions .cta { display: flex; align-items: center; justify-content: center; gap: 8px; }
</style>
