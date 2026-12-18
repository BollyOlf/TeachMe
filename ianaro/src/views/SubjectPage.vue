<template>
  <ion-page>
    <ion-content :fullscreen="true">
      <div class="page">
        <TopBar title="Matière" />

        <template v-if="subject">
          <header class="intro">
            <span class="badge big" :style="{ background: TINT[subject.tint].bg, color: TINT[subject.tint].fg }"><AppIcon :name="subject.icon" :size="28" /></span>
            <div>
              <h1 class="title">{{ subject.name }}</h1>
              <span class="meta">{{ subject.lessons_done }} / {{ subject.lessons_total }} leçons terminées</span>
            </div>
          </header>
          <div class="progress-row">
            <div class="track"><div class="fill green" :style="{ width: percent + '%' }"></div></div>
            <span class="pct">{{ percent }} %</span>
          </div>

          <section>
            <h2 class="sec">Leçons</h2>
            <LessonRow v-for="l in lessons" :key="l.id" :lesson="l" />
          </section>

          <section v-if="quiz" class="card">
            <div class="card-head"><h2 class="sec">Quiz</h2><span class="chip violet">{{ quiz.questions_count }} questions</span></div>
            <span class="meta">{{ quiz.title }}<template v-if="quiz.best_score !== null"> · Meilleur score : {{ quiz.best_score }}/{{ quiz.questions_count }}</template></span>
            <button class="cta" @click="router.navigate(`/quiz/${quiz.id}`, 'forward', 'push')">Commencer le quiz</button>
          </section>
        </template>
        <p v-else-if="loaded" class="empty">Matière introuvable.</p>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import { computed, ref } from 'vue';
import { useRoute } from 'vue-router';
import { IonPage, IonContent, onIonViewWillEnter, useIonRouter } from '@ionic/vue';
import AppIcon from '@/components/AppIcon.vue';
import LessonRow from '@/components/LessonRow.vue';
import TopBar from '@/components/TopBar.vue';
import { TINT } from '@/data/ui';
import type { LessonItem, QuizItem, SubjectItem } from '@/data/types';
import { lessonsBySubject, quizForSubject, subjectById } from '@/services/repo';

const route = useRoute();
const router = useIonRouter();
const subject = ref<SubjectItem | null>(null);
const lessons = ref<LessonItem[]>([]);
const quiz = ref<QuizItem | null>(null);
const loaded = ref(false);

const percent = computed(() => (subject.value && subject.value.lessons_total ? Math.round((subject.value.lessons_done / subject.value.lessons_total) * 100) : 0));

onIonViewWillEnter(async () => {
  const id = String(route.params.id);
  [subject.value, lessons.value, quiz.value] = await Promise.all([subjectById(id), lessonsBySubject(id), quizForSubject(id)]);
  loaded.value = true;
});
</script>

<style scoped>
.intro { display: flex; align-items: center; gap: 16px; }
.badge.big { width: 56px; height: 56px; border-radius: 16px; }
.progress-row { display: flex; align-items: center; gap: 10px; }
</style>
