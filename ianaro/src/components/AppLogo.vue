<script setup lang="ts">
withDefaults(defineProps<{ size?: number }>(), { size: 88 });
</script>

<template>
  <svg :width="size" :height="size" viewBox="0 0 200 200" role="img" aria-label="Logo Cap Lycée">
    <rect width="200" height="200" rx="44" fill="#1a73c8" />
    <g transform="translate(30 30) scale(0.7)">
      <path d="M20 92C45 82 75 83 100 100V168C75 152 45 152 20 162Z" fill="#ffffff" />
      <path d="M180 92C155 82 125 83 100 100V168C125 152 155 152 180 162Z" fill="#dceefc" />
      <path d="M100 100V168" stroke="#6d4ae0" stroke-width="5" stroke-linecap="round" />
      <path d="M100 100V30M78 52L100 30L122 52" fill="none" stroke="#7be0ae" stroke-width="12" stroke-linecap="round" stroke-linejoin="round" />
    </g>
  </svg>
</template>
