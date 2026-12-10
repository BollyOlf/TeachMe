import { createRouter, createWebHistory } from '@ionic/vue-router';
import type { RouteLocationNormalized, RouteRecordRaw } from 'vue-router';
import { getProfile } from '@/services/repo';

const routes: Array<RouteRecordRaw> = [
  { path: '/', redirect: '/tabs/home' },
  { path: '/home', redirect: '/tabs/home' },
  { path: '/bienvenue', name: 'bienvenue', component: () => import('@/views/OnboardingPage.vue') },
  {
    path: '/tabs/',
    component: () => import('@/views/TabsPage.vue'),
    children: [
      { path: '', redirect: '/tabs/home' },
      { path: 'home', name: 'home', component: () => import('@/views/HomeTab.vue') },
      { path: 'cours', name: 'cours', component: () => import('@/views/CoursTab.vue') },
      { path: 'pratique', name: 'pratique', component: () => import('@/views/PratiqueTab.vue') },
      { path: 'profil', name: 'profil', component: () => import('@/views/ProfilTab.vue') },
    ],
  },
  { path: '/matiere/:id', name: 'matiere', component: () => import('@/views/SubjectPage.vue') },
  { path: '/lecon/:id', name: 'lecon', component: () => import('@/views/LessonPage.vue') },
  { path: '/quiz/:id', name: 'quiz', component: () => import('@/views/QuizPage.vue') },
];

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  routes,
});

router.beforeEach(async (to: RouteLocationNormalized) => {
  const p = await getProfile();
  const ready = p.onboarded && !!p.prenom && !!p.serie_id;
  if (!ready && to.name !== 'bienvenue') return { name: 'bienvenue' };
  if (ready && to.name === 'bienvenue') return { name: 'home' };
  return true;
});

export default router;
