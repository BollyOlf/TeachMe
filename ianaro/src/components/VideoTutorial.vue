<template>
  <section class="video-tutorial">
    <div class="video-head">
      <span class="video-icon"><AppIcon name="practice" :size="18" /></span>
      <div>
        <h2>{{ title }}</h2>
        <p>{{ subtitle }}</p>
      </div>
    </div>

    <video
      class="video"
      :src="src"
      controls
      playsinline
      preload="metadata"
      :aria-label="title"
    ></video>
  </section>
</template>

<script setup lang="ts">
import AppIcon from '@/components/AppIcon.vue';

withDefaults(
  defineProps<{
    title?: string;
    subtitle?: string;
    src?: string;
  }>(),
  {
    title: 'Tutoriel vidéo',
    subtitle: 'Regarde l’explication avant de continuer.',
    src: '/assets/lesson-tutorial.mp4',
  },
);
</script>

<style scoped>
.video-tutorial {
  display: flex;
  flex-direction: column;
  gap: 12px;
  padding: 14px;
  border: 1px solid var(--c-border);
  border-radius: 18px;
  background: #fff;
}
.video-head {
  display: flex;
  align-items: center;
  gap: 10px;
}
.video-head h2,
.video-head p {
  margin: 0;
}
.video-head h2 {
  font-size: 16px;
  line-height: 1.2;
}
.video-head p {
  margin-top: 3px;
  color: var(--c-muted);
  font-size: 12.5px;
}
.video-icon {
  width: 36px;
  height: 36px;
  flex: none;
  border-radius: 11px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: var(--c-sky);
  background: var(--c-sky-tint);
}
.video {
  width: 100%;
  max-height: 420px;
  display: block;
  border-radius: 12px;
  background: #111827;
  aspect-ratio: 4 / 5;
  object-fit: contain;
}
</style>
