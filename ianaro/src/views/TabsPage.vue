<template>
  <ion-page>
    <ion-tabs>
      <ion-router-outlet />
      <ion-tab-bar slot="bottom">
        <ion-tab-button v-for="t in TABS" :key="t.tab" :tab="t.tab" :href="t.href">
          <AppIcon :name="t.icon" />
          <ion-label>{{ t.label }}</ion-label>
        </ion-tab-button>
      </ion-tab-bar>
    </ion-tabs>
  </ion-page>
</template>

<script setup lang="ts">
import { IonTabs, IonTabBar, IonTabButton, IonLabel, IonRouterOutlet, IonPage } from '@ionic/vue';
import AppIcon from '@/components/AppIcon.vue';

const TABS = [
  { tab: 'home', href: '/tabs/home', icon: 'home', label: 'Accueil' },
  { tab: 'cours', href: '/tabs/cours', icon: 'course', label: 'Cours' },
  { tab: 'pratique', href: '/tabs/pratique', icon: 'practice', label: 'Pratique' },
  { tab: 'profil', href: '/tabs/profil', icon: 'user', label: 'Profil' },
];
</script>
