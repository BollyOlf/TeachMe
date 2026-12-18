import { IonicVue } from '@ionic/vue';
import { createApp } from 'vue';

import App from './App.vue';
import router from './router';
import { initDb } from './services/db';
import { syncContent } from './services/sync';

import '@ionic/vue/css/core.css';
import '@ionic/vue/css/normalize.css';
import '@ionic/vue/css/structure.css';
import '@ionic/vue/css/typography.css';

import '@fontsource-variable/plus-jakarta-sans';
import './theme/variables.css';
import './theme/app.css';

function withTimeout<T>(promise: Promise<T>, ms: number): Promise<T> {
  return Promise.race([
    promise,
    new Promise<T>((_, reject) => setTimeout(() => reject(new Error('délai dépassé')), ms)),
  ]);
}

function showFatal(e: unknown) {
  const msg = String(e).replace(/</g, '&lt;');
  const root = document.getElementById('app');
  if (!root) return;
  root.innerHTML =
    '<div style="padding:32px 24px;font-family:system-ui,sans-serif;color:#14213d">' +
    '<h1 style="font-size:20px">Base de données indisponible</h1>' +
    '<p style="color:#5a6b85;line-height:1.5">L’application n’a pas pu ouvrir sa base locale.</p>' +
    `<pre style="white-space:pre-wrap;font-size:12px;color:#b3261e">${msg}</pre>` +
    '<button onclick="location.reload()" style="height:48px;padding:0 20px;border-radius:12px;border:0;background:#1a73c8;color:#fff;font-size:16px">Réessayer</button></div>';
}

async function bootstrap() {
  try {
    await withTimeout(initDb(), 30000);
  } catch (e) {
    console.error('[SQLite] initialisation impossible', e);
    showFatal(e);
    return;
  }
  const app = createApp(App).use(IonicVue).use(router);
  await router.isReady();
  app.mount('#app');
  void syncContent(); // sans effet tant que VITE_USE_MOCK=true
}

bootstrap();
