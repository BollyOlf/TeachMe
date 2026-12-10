<script setup lang="ts">
import { useIonRouter } from '@ionic/vue';
import Icon from './Icon.vue';

const props = defineProps<{ title?: string; fallback?: string }>();
const router = useIonRouter();

function back() {
  if (router.canGoBack()) router.back();
  else router.navigate(props.fallback ?? '/tabs/home', 'back', 'replace');
}
</script>

<template>
  <header class="topbar">
    <button class="icon-btn" aria-label="Retour" @click="back"><Icon name="arrow-left" /></button>
    <div v-if="title" class="topbar-title">{{ title }}</div>
    <slot />
  </header>
</template>

<style scoped>
.topbar { display: flex; align-items: center; gap: 12px; }
.topbar-title { flex: 1; min-width: 0; font-size: 14px; font-weight: 600; color: var(--c-muted); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
</style>
