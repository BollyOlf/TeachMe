import { ref } from 'vue';

/** Onglet à afficher quand on ouvre la Pratique depuis une autre page. */
export const pratiqueTab = ref<'quiz' | 'tips'>('quiz');
