<template>
  <ion-page>
    <ion-content :fullscreen="true">
      <div class="page profile">
        <header class="hero">
          <button class="avatar-btn" type="button" aria-label="Changer la photo de profil" @click="pickPhoto">
            <img v-if="photo" :src="photo" alt="Photo de profil" class="avatar-img" />
            <span v-else class="avatar-fallback">{{ initial }}</span>
            <span class="avatar-cam"><AppIcon name="camera" :size="15" /></span>
          </button>
          <input ref="fileInput" class="file-input" type="file" accept="image/*" @change="onPhotoChange" />

          <div class="hero-text">
            <h1 class="title">{{ profile?.prenom || 'Mon profil' }}</h1>
            <span v-if="profile?.serie_id" class="chip sky">Série {{ profile.serie_id }}</span>
            <button v-if="photo" class="link" type="button" @click="removePhoto">Retirer la photo</button>
          </div>
        </header>

        <section class="stats">
          <div class="stat">
            <span class="stat-icon sky"><AppIcon name="circle-check" :size="18" /></span>
            <strong>{{ stats.lessons_done }}</strong>
            <span class="stat-label">leçons terminées</span>
          </div>
          <div class="stat">
            <span class="stat-icon violet"><AppIcon name="practice" :size="18" /></span>
            <strong>{{ stats.quizzes_taken }}</strong>
            <span class="stat-label">quiz passés</span>
          </div>
        </section>

        <section class="card account" :class="{ 'is-on': account.activated }">
          <div class="card-head">
            <div class="head-with-icon">
              <span class="mini-icon"><AppIcon name="shield" :size="17" /></span>
              <h2 class="sec">Mon compte</h2>
            </div>
            <span class="chip" :class="account.activated ? '' : 'plain'">
              {{ account.activated ? 'Activé' : 'À activer' }}
            </span>
          </div>

          <template v-if="account.activated">
            <p class="note">
              Ton compte est activé avec <strong>{{ account.identifier }}</strong>. Tu profites de toutes les
              fonctionnalités de Cap Lycée.
            </p>
            <button class="cta ghost" type="button" @click="deactivate">Désactiver mon compte</button>
          </template>

          <template v-else>
            <p class="note">
              Active ton compte pour profiter de toutes les fonctionnalités : ton espace personnel, tes statistiques et
              tes astuces personnalisées.
            </p>

            <div class="seg-ctl" role="radiogroup" aria-label="Moyen d’activation">
              <button type="button" :class="{ on: method === 'email' }" @click="method = 'email'">
                <AppIcon name="mail" :size="16" /> Email
              </button>
              <button type="button" :class="{ on: method === 'phone' }" @click="method = 'phone'">
                <AppIcon name="phone" :size="16" /> Mobile
              </button>
            </div>

            <form class="account-form" @submit.prevent="activate">
              <label class="field-label" for="account-id">
                {{ method === 'email' ? 'Adresse email' : 'Numéro mobile' }}
              </label>
              <input
                id="account-id"
                v-model="identifier"
                class="field"
                :type="method === 'email' ? 'email' : 'tel'"
                :autocomplete="method === 'email' ? 'email' : 'tel'"
                :placeholder="method === 'email' ? 'lea@exemple.com' : '034 00 000 00'"
              />

              <label class="field-label" for="account-password">Mot de passe</label>
              <input
                id="account-password"
                v-model="password"
                class="field"
                type="password"
                autocomplete="new-password"
                placeholder="8 caractères minimum"
              />

              <p class="security">
                <AppIcon name="lock" :size="14" />
                Ton mot de passe n’est jamais enregistré sur cet appareil.
              </p>

              <button class="cta" type="submit" :disabled="!canActivate || activating">
                <AppIcon name="lock" :size="18" />
                {{ activating ? 'Activation…' : 'Activer mon compte' }}
              </button>
            </form>
          </template>
        </section>

        <section class="card">
          <h2 class="sec">Mon prénom</h2>
          <form class="inline" @submit.prevent="savePrenom">
            <input
              v-model="prenom"
              class="field"
              type="text"
              maxlength="30"
              autocomplete="given-name"
              aria-label="Prénom"
            />
            <button class="cta small" type="submit" :disabled="!prenomChanged">Enregistrer</button>
          </form>
        </section>

        <section class="card">
          <div class="card-head">
            <h2 class="sec">Ma série</h2>
            <span class="chip plain"><AppIcon name="lock" :size="12" /> Fixée</span>
          </div>

          <div v-if="currentSerie" class="serie">
            <span
              class="serie-icon"
              :style="{ background: TINT[currentSerie.tint].bg, color: TINT[currentSerie.tint].fg }"
            >
              <AppIcon :name="currentSerie.icon" :size="24" />
            </span>
            <div class="serie-text">
              <span class="serie-title">{{ currentSerie.label }}</span>
              <span class="meta">{{ currentSerie.subjects.join(' · ') }}</span>
            </div>
          </div>

          <p class="note">
            Ta série a été choisie à l’inscription. Elle détermine tes matières et tes cours : elle ne peut plus être
            modifiée.
          </p>
        </section>

        <section class="card">
          <h2 class="sec">Objectif quotidien</h2>
          <div class="seg-ctl" role="radiogroup" aria-label="Objectif quotidien">
            <button
              v-for="g in GOALS"
              :key="g.min"
              role="radio"
              :aria-checked="profile?.daily_goal === g.min"
              :class="{ on: profile?.daily_goal === g.min }"
              @click="changeGoal(g.min)"
            >
              {{ g.min }} min
            </button>
          </div>
        </section>

        <section class="card">
          <h2 class="sec">Données de l’application</h2>
          <p class="note">
            Tes données sont stockées sur ton téléphone. Réinitialiser efface ton profil, ton compte et ta progression.
          </p>
          <button class="cta danger" @click="reset"><AppIcon name="trash" :size="18" /> Réinitialiser l’application</button>
        </section>

        <p class="version">Cap Lycée · version 1.0</p>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import { computed, ref } from 'vue';
import { IonPage, IonContent, onIonViewWillEnter, useIonRouter } from '@ionic/vue';
import AppIcon from '@/components/AppIcon.vue';
import { GOALS, TINT } from '@/data/ui';
import type { Account, AccountMethod, Profile, SerieItem, Stats } from '@/data/types';
import {
  getAccount,
  getProfile,
  getProfilePhoto,
  getStats,
  listSeries,
  resetAll,
  saveAccount,
  saveProfilePhoto,
  updateProfile,
} from '@/services/repo';
import { confirmAction, toast } from '@/services/ui';

const router = useIonRouter();
const profile = ref<Profile | null>(null);
const series = ref<SerieItem[]>([]);
const stats = ref<Stats>({ lessons_done: 0, quizzes_taken: 0, minutes: 0 });
const prenom = ref('');
const photo = ref<string | null>(null);
const fileInput = ref<HTMLInputElement | null>(null);

const account = ref<Account>({ activated: false, method: 'email', identifier: '' });
const method = ref<AccountMethod>('email');
const identifier = ref('');
const password = ref('');
const activating = ref(false);

const initial = computed(() => (profile.value?.prenom ?? '?').charAt(0).toUpperCase());
const prenomChanged = computed(() => prenom.value.trim().length >= 2 && prenom.value.trim() !== profile.value?.prenom);
const currentSerie = computed(() => series.value.find((s) => s.id === profile.value?.serie_id) ?? null);
const canActivate = computed(() => {
  const id = identifier.value.trim();
  const validId = method.value === 'email' ? /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(id) : /^[+0-9 ().-]{8,}$/.test(id);
  return validId && password.value.length >= 8;
});

async function load() {
  const [p, a, ph] = await Promise.all([getProfile(), getAccount(), getProfilePhoto()]);
  profile.value = p;
  prenom.value = p.prenom ?? '';
  photo.value = ph;
  account.value = a;
  method.value = a.method;
  identifier.value = a.identifier;
  [series.value, stats.value] = await Promise.all([listSeries(), getStats()]);
}
onIonViewWillEnter(load);

async function savePrenom() {
  if (!prenomChanged.value) return;
  await updateProfile({ prenom: prenom.value });
  await load();
  void toast('Prénom mis à jour');
}

function pickPhoto() {
  fileInput.value?.click();
}

async function onPhotoChange(event: Event) {
  const input = event.target as HTMLInputElement;
  const file = input.files?.[0];
  input.value = '';
  if (!file) return;
  try {
    const dataUrl = await squareThumbnail(file, 260);
    photo.value = dataUrl;
    await saveProfilePhoto(dataUrl);
    void toast('Photo mise à jour');
  } catch {
    void toast('Impossible de charger cette image');
  }
}

async function removePhoto() {
  photo.value = null;
  await saveProfilePhoto(null);
  void toast('Photo retirée');
}

function squareThumbnail(file: File, size: number): Promise<string> {
  return new Promise((resolve, reject) => {
    const url = URL.createObjectURL(file);
    const img = new Image();
    img.onload = () => {
      try {
        const side = Math.min(img.width, img.height);
        const sx = (img.width - side) / 2;
        const sy = (img.height - side) / 2;
        const canvas = document.createElement('canvas');
        canvas.width = size;
        canvas.height = size;
        const ctx = canvas.getContext('2d');
        if (!ctx) throw new Error('canvas indisponible');
        ctx.drawImage(img, sx, sy, side, side, 0, 0, size, size);
        resolve(canvas.toDataURL('image/jpeg', 0.85));
      } catch (e) {
        reject(e);
      } finally {
        URL.revokeObjectURL(url);
      }
    };
    img.onerror = () => {
      URL.revokeObjectURL(url);
      reject(new Error('image illisible'));
    };
    img.src = url;
  });
}

async function activate() {
  if (!canActivate.value || activating.value) return;
  activating.value = true;
  try {
    account.value = { activated: true, method: method.value, identifier: identifier.value.trim() };
    await saveAccount(account.value);
    password.value = '';
    void toast('Compte activé');
  } finally {
    activating.value = false;
  }
}

async function deactivate() {
  const ok = await confirmAction(
    'Désactiver ton compte ?',
    'Tu pourras le réactiver à tout moment depuis ton profil.',
    'Désactiver',
  );
  if (!ok) return;
  account.value = { ...account.value, activated: false };
  await saveAccount(account.value);
  void toast('Compte désactivé');
}

async function changeGoal(min: number) {
  await updateProfile({ daily_goal: min });
  await load();
}

async function reset() {
  const ok = await confirmAction(
    'Tout réinitialiser ?',
    'Ton prénom, ta série, ton compte et ta progression seront effacés. Cette action est définitive.',
    'Réinitialiser',
  );
  if (!ok) return;
  await resetAll();
  router.navigate('/bienvenue', 'root', 'replace');
}
</script>

<style scoped>
.profile {
  gap: 18px;
}

.hero {
  display: flex;
  align-items: center;
  gap: 16px;
}
.avatar-btn {
  position: relative;
  flex: none;
  width: 84px;
  height: 84px;
  border: 0;
  padding: 0;
  border-radius: 50%;
  background: linear-gradient(140deg, #1a73c8 0%, #6d4ae0 100%);
  box-shadow: 0 16px 32px -18px rgba(26, 115, 200, 0.9);
}
.avatar-img,
.avatar-fallback {
  border-radius: 50%;
}
.avatar-img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  display: block;
}
.avatar-fallback {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 100%;
  height: 100%;
  color: #fff;
  font-size: 32px;
  font-weight: 800;
}
.avatar-cam {
  position: absolute;
  right: -2px;
  bottom: -2px;
  z-index: 2;
  width: 30px;
  height: 30px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  color: var(--c-ink);
  background: #fff;
  border: 2px solid #fff;
  box-shadow: 0 4px 10px -4px rgba(20, 33, 61, 0.6);
}
.file-input {
  display: none;
}
.hero-text {
  flex: 1;
  min-width: 0;
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  gap: 6px;
}
.hero-text .title {
  margin: 0;
}
.link {
  font-size: 12.5px;
  font-weight: 600;
  color: var(--c-sky);
}

.stats {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 12px;
}
.stat {
  display: flex;
  flex-direction: column;
  gap: 6px;
  padding: 14px;
  background: #fff;
  border: 1px solid var(--c-border);
  border-radius: 18px;
  box-shadow: 0 16px 32px -30px rgba(20, 33, 61, 0.75);
}
.stat-icon {
  width: 34px;
  height: 34px;
  border-radius: 11px;
  display: flex;
  align-items: center;
  justify-content: center;
}
.stat-icon.sky {
  color: var(--c-sky);
  background: var(--c-sky-tint);
}
.stat-icon.violet {
  color: var(--c-violet);
  background: var(--c-violet-tint);
}
.stat-icon.green {
  color: var(--c-green);
  background: var(--c-green-tint);
}
.stat strong {
  font-size: 21px;
  line-height: 1;
}
.stat-label {
  font-size: 11.5px;
  font-weight: 600;
  line-height: 1.3;
  color: var(--c-muted);
}

.card.account {
  border-color: #dbe7f5;
  background: linear-gradient(180deg, #fbfdff 0%, #f2f7fd 100%);
}
.card.account.is-on {
  border-color: #bfe6d3;
  background: linear-gradient(180deg, #f7fdfa 0%, #eefaf3 100%);
}
.head-with-icon {
  display: flex;
  align-items: center;
  gap: 8px;
  min-width: 0;
}
.mini-icon {
  width: 28px;
  height: 28px;
  flex: none;
  border-radius: 9px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: var(--c-sky);
  background: var(--c-sky-tint);
}
.card.account.is-on .mini-icon {
  color: var(--c-green);
  background: var(--c-green-tint);
}

.seg-ctl button {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 6px;
}

.account-form {
  display: flex;
  flex-direction: column;
  gap: 8px;
}
.field-label {
  margin-top: 2px;
  font-size: 12px;
  font-weight: 700;
  color: var(--c-muted);
}
.security {
  display: flex;
  align-items: center;
  gap: 6px;
  margin: 2px 0 4px;
  font-size: 11.5px;
  line-height: 1.4;
  color: var(--c-muted);
}
.security :deep(svg) {
  flex: none;
}
.cta {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
}

.serie {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 12px 14px;
  border-radius: 14px;
  background: #f7fafd;
  border: 1px solid var(--c-border);
}
.serie-icon {
  flex: none;
  width: 46px;
  height: 46px;
  border-radius: 14px;
  display: flex;
  align-items: center;
  justify-content: center;
}
.serie-text {
  min-width: 0;
  display: flex;
  flex-direction: column;
  gap: 4px;
}
.serie-title {
  font-size: 15px;
  font-weight: 700;
}

.inline {
  display: flex;
  gap: 10px;
}
.cta.small {
  width: auto;
  flex: none;
  padding: 0 16px;
  font-size: 14px;
}
.note {
  margin: 0;
  font-size: 14px;
  line-height: 1.5;
  color: var(--c-muted);
}
.cta.danger {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
}
.version {
  margin: 0;
  text-align: center;
  font-size: 12px;
  color: var(--c-muted);
}
</style>
