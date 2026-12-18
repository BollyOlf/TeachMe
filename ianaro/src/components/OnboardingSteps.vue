<script setup lang="ts">
defineProps<{ current: number; total: number }>();
</script>

<template>
  <div
    class="steps"
    role="progressbar"
    :aria-valuemin="0"
    :aria-valuemax="total"
    :aria-valuenow="current"
    :aria-label="`Étape ${current} sur ${total}`"
  >
    <span v-for="n in total" :key="n" class="seg" :class="{ on: n <= current, current: n === current }"></span>
  </div>
</template>

<style scoped>
.steps {
  display: flex;
  gap: 6px;
  flex: 1;
  height: 6px;
}
.seg {
  flex: 1;
  height: 100%;
  border-radius: 999px;
  background: #e2eaf4;
  transition: background 0.25s ease;
}
.seg.on {
  background: var(--c-sky);
}
.seg.current {
  background: linear-gradient(90deg, var(--c-sky), var(--c-violet));
}
</style>
