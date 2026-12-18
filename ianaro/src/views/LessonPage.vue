<template>
  <ion-page>
    <ion-content ref="content" :fullscreen="true" :scroll-events="true" @ionScroll="onScroll">
      <div class="page">
        <TopBar :title="lesson?.subject_name" />

        <template v-if="lesson">
          <header>
            <div class="eyebrow">Chapitre {{ lesson.chapter }} · {{ lesson.duration_min }} min</div>
            <h1 class="title">{{ lesson.title }}</h1>
            <div class="progress-row">
              <div class="track"><div class="fill" :class="{ green: done }" :style="{ width: progress + '%' }"></div></div>
              <span class="pct">{{ progress }} %</span>
            </div>
          </header>

          <button class="video-trigger" type="button" @click="showTutorial = true">
            <span class="video-trigger-icon"><AppIcon name="practice" :size="18" /></span>
            <span>
              <strong>Voir le tutoriel vidéo</strong>
              <small>Optionnel · pour compléter la leçon</small>
            </span>
            <AppIcon name="chevron" :size="18" />
          </button>

          <div v-if="showTutorial" class="video-modal" role="dialog" aria-modal="true" aria-label="Tutoriel vidéo">
            <div class="video-backdrop" @click="showTutorial = false"></div>
            <div class="video-dialog">
              <div class="video-dialog-head">
                <h2>Tutoriel vidéo</h2>
                <button type="button" aria-label="Fermer la vidéo" @click="showTutorial = false">
                  <AppIcon name="x" :size="20" />
                </button>
              </div>
              <VideoTutorial
                title="Vidéo du cours"
                subtitle="Tutoriel associé à cette leçon"
              />
            </div>
          </div>

          <article class="body">
            <template v-for="(g, i) in groups" :key="i">
              <h2 v-if="g.k === 'h'" class="sec h">{{ g.text }}</h2>
              <p v-else-if="g.k === 'p'">{{ g.text }}</p>
              <aside v-else-if="g.k === 'tip'" class="callout"><AppIcon name="idea" :size="18" /><span>{{ g.text }}</span></aside>
              <ul v-else-if="g.k === 'ul'"><li v-for="(it, j) in g.items" :key="j">{{ it }}</li></ul>
            </template>
          </article>

          <div class="actions">
            <button v-if="!done" class="cta" @click="finish">Marquer comme terminée</button>
            <template v-else>
              <p class="done-msg"><AppIcon name="circle-check" :size="20" /> Leçon terminée, bravo !</p>
              <button class="cta" @click="toQuiz">Faire le quiz de la matière</button>
            </template>
          </div>
        </template>
        <p v-else-if="loaded" class="empty">Leçon introuvable.</p>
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
import VideoTutorial from '@/components/VideoTutorial.vue';
import type { LessonFull } from '@/data/types';
import { lessonById, logStudy, quizForSubject, saveProgress } from '@/services/repo';
import { toast } from '@/services/ui';

type Group = { k: 'h' | 'p' | 'tip'; text: string } | { k: 'ul'; items: string[] };

const route = useRoute();
const router = useIonRouter();
const content = ref<InstanceType<typeof IonContent> | null>(null);
const lesson = ref<LessonFull | null>(null);
const loaded = ref(false);
const progress = ref(0);
const done = ref(false);
const showTutorial = ref(false);
let scrollEl: HTMLElement | null = null;
let sessionStartedAt = 0;
let sessionLogged = false;

const groups = computed<Group[]>(() => {
  const out: Group[] = [];
  for (const b of lesson.value?.content ?? []) {
    if (b.t === 'li') {
      const last = out[out.length - 1];
      if (last && last.k === 'ul') last.items.push(b.text);
      else out.push({ k: 'ul', items: [b.text] });
    } else out.push({ k: b.t, text: b.text });
  }
  return out;
});

onIonViewWillEnter(async () => {
  sessionStartedAt = Date.now();
  sessionLogged = false;
  lesson.value = await lessonById(String(route.params.id));
  loaded.value = true;
  if (!lesson.value) return;
  done.value = lesson.value.done;
  progress.value = Math.max(lesson.value.progress, 10);
  scrollEl = (await content.value?.$el.getScrollElement()) ?? null;
});

onIonViewWillLeave(async () => {
  showTutorial.value = false;
  await save();
  await flushStudySession();
});

function onScroll(ev: CustomEvent) {
  if (!scrollEl || done.value) return;
  const max = scrollEl.scrollHeight - scrollEl.clientHeight;
  const pct = max <= 0 ? 90 : Math.round((ev.detail.scrollTop / max) * 90);
  progress.value = Math.max(progress.value, Math.min(90, pct));
}

async function save() {
  if (lesson.value && !done.value) await saveProgress(lesson.value.id, progress.value);
}

async function finish() {
  if (!lesson.value) return;
  await saveProgress(lesson.value.id, 100, true);
  await flushStudySession();
  done.value = true;
  progress.value = 100;
  void toast('Temps d’étude enregistré');
}

async function flushStudySession() {
  if (sessionLogged || !sessionStartedAt) return;
  sessionLogged = true;
  const minutes = Math.floor((Date.now() - sessionStartedAt) / 60000);
  if (minutes > 0) await logStudy(minutes);
}

async function toQuiz() {
  if (!lesson.value) return;
  const quiz = await quizForSubject(lesson.value.subject_id);
  if (quiz) router.navigate(`/quiz/${quiz.id}`, 'forward', 'push');
  else void toast('Pas encore de quiz pour cette matière');
}
</script>

<style scoped>
.progress-row { display: flex; align-items: center; gap: 10px; margin-top: 12px; }
.body { display: flex; flex-direction: column; gap: 12px; font-size: 16px; line-height: 1.65; }
.body p { margin: 0; }
.body ul { margin: 0; padding-left: 22px; display: flex; flex-direction: column; gap: 6px; }
.sec.h { margin-top: 8px; font-size: 18px; }
.callout { display: flex; gap: 10px; padding: 14px; border-radius: 12px; background: var(--c-violet-tint); color: #3b2a8f; font-size: 15px; line-height: 1.5; }
.callout :deep(svg) { flex: none; margin-top: 2px; }
.video-trigger {
  width: 100%;
  display: grid;
  grid-template-columns: 36px minmax(0, 1fr) 18px;
  align-items: center;
  gap: 10px;
  padding: 12px;
  border: 1px solid var(--c-border);
  border-radius: 14px;
  background: #fff;
  text-align: left;
  color: var(--c-ink);
}
.video-trigger > span:nth-child(2) { display: flex; flex-direction: column; gap: 3px; }
.video-trigger strong { font-size: 14px; }
.video-trigger small { color: var(--c-muted); font-size: 12px; }
.video-trigger-icon {
  width: 36px;
  height: 36px;
  border-radius: 11px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: var(--c-sky);
  background: var(--c-sky-tint);
}
.video-modal { position: fixed; inset: 0; z-index: 1000; display: flex; align-items: center; justify-content: center; padding: 18px; }
.video-backdrop { position: absolute; inset: 0; background: rgba(15, 23, 42, 0.72); }
.video-dialog { position: relative; z-index: 1; width: min(520px, 100%); max-height: 90vh; overflow-y: auto; border-radius: 18px; background: #fff; padding: 12px; }
.video-dialog-head { display: flex; align-items: center; justify-content: space-between; gap: 12px; padding: 2px 2px 10px; }
.video-dialog-head h2 { margin: 0; font-size: 17px; }
.video-dialog-head button { width: 36px; height: 36px; border: 0; border-radius: 50%; display: flex; align-items: center; justify-content: center; background: #f1f5f9; }
.actions { display: flex; flex-direction: column; gap: 12px; margin-top: 8px; }
.done-msg { display: flex; align-items: center; gap: 8px; margin: 0; font-weight: 600; color: var(--c-green); }
</style>
