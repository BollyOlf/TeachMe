<template>
  <ion-page>
    <ion-content :fullscreen="true">
      <div class="page">
        <header>
          <div class="eyebrow">Série {{ serie }}</div>
          <h1 class="title">Cours</h1>
        </header>

        <label class="search">
          <AppIcon name="search" />
          <input v-model="search" type="search" placeholder="Rechercher une leçon" aria-label="Rechercher une leçon" />
        </label>

        <div class="filters" role="group" aria-label="Filtrer par matière">
          <button class="pill" :class="{ on: subject === null }" @click="subject = null">Toutes</button>
          <button v-for="s in subjects" :key="s.id" class="pill" :class="{ on: subject === s.id }" @click="subject = s.id">{{ s.name }}</button>
        </div>

        <div v-if="filtered.length">
          <LessonRow v-for="l in filtered" :key="l.id" :lesson="l" show-subject />
        </div>
        <p v-else class="empty">Aucune leçon ne correspond à ta recherche.</p>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import { computed, ref } from 'vue';
import { useRoute } from 'vue-router';
import { IonPage, IonContent, onIonViewWillEnter } from '@ionic/vue';
import AppIcon from '@/components/AppIcon.vue';
import LessonRow from '@/components/LessonRow.vue';
import type { LessonItem, SubjectItem } from '@/data/types';
import { getProfile, lessonsForSerie, subjectsForSerie } from '@/services/repo';

const route = useRoute();
const serie = ref('');
const subjects = ref<SubjectItem[]>([]);
const lessons = ref<LessonItem[]>([]);
const subject = ref<string | null>(null);
const search = ref('');

const norm = (s: string) => s.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase();

const filtered = computed(() => {
  const term = norm(search.value.trim());
  return lessons.value.filter(
    (l) => (!subject.value || l.subject_id === subject.value) &&
      (!term || norm(`${l.title} ${l.summary} ${l.subject_name}`).includes(term)),
  );
});

onIonViewWillEnter(async () => {
  const p = await getProfile();
  if (!p.serie_id) return;
  serie.value = p.serie_id;
  [subjects.value, lessons.value] = await Promise.all([subjectsForSerie(p.serie_id), lessonsForSerie(p.serie_id)]);
  if (subject.value && !subjects.value.some((s) => s.id === subject.value)) subject.value = null;
  search.value = typeof route.query.q === 'string' ? route.query.q : '';
});
</script>

<style scoped>
.filters { display: flex; gap: 8px; overflow-x: auto; margin: 0 -20px; padding: 0 20px 4px; scrollbar-width: none; }
.filters::-webkit-scrollbar { display: none; }
.pill { flex: none; height: 40px; padding: 0 14px; border-radius: 20px; background: #fff; border: 1px solid var(--c-border); font-size: 14px; font-weight: 600; color: var(--c-muted); white-space: nowrap; }
.pill.on { background: var(--c-sky); border-color: var(--c-sky); color: #fff; }
</style>
