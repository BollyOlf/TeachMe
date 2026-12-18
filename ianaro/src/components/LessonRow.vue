<script setup lang="ts">
import { useIonRouter } from '@ionic/vue';
import AppIcon from './AppIcon.vue';
import { TINT } from '@/data/ui';
import type { LessonItem } from '@/data/types';

const props = defineProps<{ lesson: LessonItem; showSubject?: boolean }>();
const router = useIonRouter();
const open = () => router.navigate(`/lecon/${props.lesson.id}`, 'forward', 'push');
</script>

<template>
  <button class="row" @click="open">
    <span class="badge" :style="{ background: TINT[lesson.subject_tint].bg, color: TINT[lesson.subject_tint].fg }">
      <AppIcon :name="lesson.subject_icon" />
    </span>
    <span class="row-text">
      <span class="row-title">{{ lesson.title }}</span>
      <span class="meta">
        {{ showSubject ? lesson.subject_name + ' · ' : '' }}Chapitre {{ lesson.chapter }} · {{ lesson.duration_min }} min
      </span>
    </span>
    <span v-if="lesson.done" class="chip"><AppIcon name="check" :size="12" /> Terminé</span>
    <span v-else-if="lesson.progress > 0" class="chip sky">{{ lesson.progress }} %</span>
    <AppIcon v-else name="chevron" class="chev" />
  </button>
</template>
