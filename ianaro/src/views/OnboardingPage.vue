<template>
  <ion-page>
    <ion-content :fullscreen="true" class="ob-content">
      <div class="ob-shell">
        <span class="ob-glow ob-glow--sky" aria-hidden="true"></span>
        <span class="ob-glow ob-glow--violet" aria-hidden="true"></span>

        <div class="ob-frame">
          <header class="ob-top">
            <button
              v-if="step > 0"
              class="ob-back"
              type="button"
              aria-label="Revenir à l’étape précédente"
              @click="prev"
            >
              <AppIcon name="arrow-left" />
            </button>
            <div v-else class="ob-brand">
              <AppLogo :size="34" />
              <span>Cap Lycée</span>
            </div>

            <div v-if="step > 0" class="ob-progress">
              <OnboardingSteps :current="step" :total="3" />
              <span class="ob-count">{{ step }} / 3</span>
            </div>
            <span v-else class="ob-pill">3 étapes</span>
          </header>

          <main class="ob-main">
            <Transition :name="dir" mode="out-in">
              <section :key="step" class="ob-stage" :class="`is-step-${step}`">
                <template v-if="step === 0">
                  <div class="ob-hero">
                    <div class="ob-logo"><AppLogo :size="76" /></div>
                    <span class="ob-eyebrow">Ton bac, à ton rythme</span>
                    <h1 class="ob-title">Bienvenue sur<br /><span>Cap Lycée</span></h1>
                    <p class="ob-lead">Crée ton espace en quelques secondes : des cours, des quiz et des astuces pensés pour ta série, même sans connexion.</p>
                  </div>

                  <ul class="ob-features">
                    <li v-for="f in FEATS" :key="f.title" class="ob-feature">
                      <span class="ob-feature-icon" :style="{ background: TINT[f.tint].bg, color: TINT[f.tint].fg }">
                        <AppIcon :name="f.icon" :size="20" />
                      </span>
                      <span class="ob-feature-text">
                        <strong>{{ f.title }}</strong>
                        <span>{{ f.text }}</span>
                      </span>
                    </li>
                  </ul>

                  <div class="ob-chips ob-chips--center">
                    <span class="ob-chip">100 % hors ligne</span>
                    <span class="ob-chip">Ton espace local</span>
                    <span class="ob-chip">Ta série</span>
                  </div>
                </template>

                <template v-else-if="step === 1">
                  <div class="ob-head">
                    <span class="ob-eyebrow">Étape 1 sur 3</span>
                    <h1 class="ob-title ob-title--small">Quel est ton prénom ?</h1>
                    <p class="ob-lead">Ton prénom personnalise ton espace. Tu pourras activer ton compte plus tard depuis ton profil.</p>
                  </div>

                  <div class="ob-name">
                    <input
                      id="prenom"
                      ref="prenomInput"
                      v-model="prenom"
                      class="ob-name-input"
                      type="text"
                      autocomplete="given-name"
                      maxlength="30"
                      placeholder="Ton prénom"
                      aria-label="Ton prénom"
                      :aria-invalid="prenom.length > 0 && !validPrenom"
                      @keydown.enter.prevent="next"
                    />
                    <p v-if="prenom.length > 0 && !validPrenom" class="ob-error" role="alert">Entre au moins 2 lettres.</p>

                    <Transition name="fade">
                      <p v-if="validPrenom" class="ob-greeting">Enchanté, <strong>{{ prenom.trim() }}</strong> !</p>
                    </Transition>
                  </div>
                </template>

                <template v-else-if="step === 2">
                  <div class="ob-head">
                    <span class="ob-eyebrow">Étape 2 sur 3</span>
                    <h1 class="ob-title ob-title--small">Choisis ta série</h1>
                    <p class="ob-lead">Ta série est fixée maintenant : elle détermine tes matières et tes cours. Tu la retrouveras dans ton profil.</p>
                  </div>

                  <div class="ob-list" role="radiogroup" aria-label="Série du baccalauréat">
                    <button
                      v-for="s in series"
                      :key="s.id"
                      class="ob-option"
                      :class="{ 'is-selected': serie === s.id }"
                      type="button"
                      role="radio"
                      :aria-checked="serie === s.id"
                      @click="serie = s.id"
                    >
                      <span class="ob-option-badge" :style="{ background: TINT[s.tint].bg, color: TINT[s.tint].fg }">
                        <AppIcon :name="s.icon" :size="22" />
                      </span>
                      <span class="ob-option-text">
                        <span class="ob-option-title">{{ s.label }}</span>
                        <span class="ob-chips">
                          <span v-for="m in s.subjects" :key="m" class="ob-chip ob-chip--tiny">{{ m }}</span>
                        </span>
                      </span>
                      <span class="ob-check" :class="{ on: serie === s.id }">
                        <AppIcon v-if="serie === s.id" name="check" :size="15" />
                      </span>
                    </button>
                  </div>
                </template>

                <template v-else>
                  <div class="ob-head">
                    <span class="ob-eyebrow">Étape 3 sur 3</span>
                    <h1 class="ob-title ob-title--small">Ton objectif quotidien</h1>
                    <p class="ob-lead">Quelques minutes par jour suffisent pour progresser. Tu pourras ajuster ce rythme à tout moment dans ton profil.</p>
                  </div>

                  <div class="ob-goals" role="radiogroup" aria-label="Objectif quotidien">
                    <button
                      v-for="g in GOALS"
                      :key="g.min"
                      class="ob-goal"
                      :class="{ 'is-selected': goal === g.min }"
                      type="button"
                      role="radio"
                      :aria-checked="goal === g.min"
                      @click="goal = g.min"
                    >
                      <span class="ob-goal-min">{{ g.min }}<small>min</small></span>
                      <span class="ob-goal-label">{{ g.label }}</span>
                      <span class="ob-goal-check"><AppIcon v-if="goal === g.min" name="check" :size="13" /></span>
                    </button>
                  </div>

                  <p class="ob-summary">
                    <AppIcon name="target" :size="18" />
                    <span><strong>{{ goal }} minutes</strong> par jour · environ <strong>{{ weekly }}</strong> par semaine</span>
                  </p>
                </template>
              </section>
            </Transition>
          </main>

          <footer class="ob-footer">
            <button class="ob-cta" type="button" :disabled="!canNext || saving" @click="next">
              <span>{{ saving ? 'Enregistrement…' : LABELS[step] }}</span>
              <AppIcon v-if="!saving" :name="step === 3 ? 'check' : 'chevron'" :size="20" />
            </button>
            <p class="ob-safe"><AppIcon name="circle-check" :size="14" /> Ton espace reste sur cet appareil.</p>
          </footer>
        </div>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import { computed, nextTick, onMounted, ref, watch } from 'vue';
import { IonPage, IonContent, useIonRouter } from '@ionic/vue';
import AppLogo from '@/components/AppLogo.vue';
import AppIcon from '@/components/AppIcon.vue';
import OnboardingSteps from '@/components/OnboardingSteps.vue';
import { GOALS, TINT } from '@/data/ui';
import type { SerieItem, Tint } from '@/data/types';
import { listSeries, updateProfile } from '@/services/repo';
import { toast } from '@/services/ui';

const FEATS: { icon: string; tint: Tint; title: string; text: string }[] = [
  { icon: 'course', tint: 'sky', title: 'Des cours pour ta série', text: 'Seulement les matières de ton bac.' },
  { icon: 'practice', tint: 'violet', title: 'Quiz et astuces', text: 'Pour t’entraîner et mieux réviser.' },
  { icon: 'target', tint: 'green', title: 'Un suivi clair', text: 'Ta progression et ta série de jours.' },
];
const LABELS = ['Créer mon espace', 'Continuer', 'Continuer', 'C’est parti'];

const router = useIonRouter();
const step = ref(0);
const dir = ref<'fwd' | 'back'>('fwd');
const prenom = ref('');
const serie = ref<string | null>(null);
const goal = ref(30);
const series = ref<SerieItem[]>([]);
const saving = ref(false);
const prenomInput = ref<HTMLInputElement | null>(null);

const validPrenom = computed(() => prenom.value.trim().length >= 2);
const canNext = computed(() => (step.value === 1 ? validPrenom.value : step.value === 2 ? !!serie.value : true));
const weekly = computed(() => {
  const minutes = goal.value * 7;
  const h = Math.floor(minutes / 60);
  const m = minutes % 60;
  return m ? `${h} h ${String(m).padStart(2, '0')}` : `${h} h`;
});

onMounted(async () => {
  series.value = await listSeries();
});

watch(step, async (s) => {
  if (s === 1) {
    await nextTick();
    setTimeout(() => prenomInput.value?.focus(), 250);
  }
});

function prev() {
  if (step.value === 0) return;
  dir.value = 'back';
  step.value--;
}

async function next() {
  if (!canNext.value || saving.value) return;
  dir.value = 'fwd';
  if (step.value < 3) {
    step.value++;
    return;
  }
  saving.value = true;
  try {
    await updateProfile({ prenom: prenom.value.trim(), serie_id: serie.value, daily_goal: goal.value, onboarded: true });
    router.navigate('/tabs/home', 'root', 'replace');
    void toast(`Bienvenue, ${prenom.value.trim()} !`);
  } finally {
    saving.value = false;
  }
}
</script>

<style scoped>
.ob-content {
  --background: #eef4fb;
}

.ob-shell {
  position: relative;
  min-height: 100%;
  overflow: hidden;
  background:
    radial-gradient(circle at 8% 4%, rgba(26, 115, 200, 0.16), transparent 34%),
    radial-gradient(circle at 94% 12%, rgba(109, 74, 224, 0.14), transparent 32%),
    linear-gradient(180deg, #f9fcff 0%, #edf3fa 100%);
}

.ob-glow {
  position: absolute;
  width: 220px;
  height: 220px;
  border-radius: 50%;
  filter: blur(42px);
  opacity: 0.45;
  pointer-events: none;
}
.ob-glow--sky {
  top: -90px;
  left: -80px;
  background: #a9d6f7;
}
.ob-glow--violet {
  top: 18%;
  right: -110px;
  background: #d9cffb;
}

.ob-frame {
  position: relative;
  z-index: 1;
  box-sizing: border-box;
  width: 100%;
  max-width: 520px;
  min-height: 100vh;
  margin: 0 auto;
  padding: calc(var(--safe-top) + 16px) 20px calc(var(--safe-bottom) + 18px);
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.ob-top {
  display: flex;
  align-items: center;
  gap: 12px;
  min-height: 44px;
}
.ob-back,
.ob-brand {
  flex: none;
}
.ob-back {
  width: 44px;
  height: 44px;
  border-radius: 14px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: var(--c-ink);
  background: rgba(255, 255, 255, 0.82);
  border: 1px solid var(--c-border);
  backdrop-filter: blur(8px);
}
.ob-brand {
  display: flex;
  align-items: center;
  gap: 10px;
  font-size: 15px;
  font-weight: 800;
  letter-spacing: -0.2px;
}
.ob-brand :deep(svg) {
  border-radius: 10px;
  box-shadow: 0 6px 16px -6px rgba(26, 115, 200, 0.6);
}
.ob-progress {
  flex: 1;
  display: flex;
  align-items: center;
  gap: 10px;
}
.ob-count {
  flex: none;
  font-size: 12px;
  font-weight: 700;
  color: var(--c-muted);
}
.ob-pill {
  margin-left: auto;
  padding: 7px 11px;
  border-radius: 999px;
  font-size: 12px;
  font-weight: 700;
  color: var(--c-sky);
  background: var(--c-sky-tint);
}

.ob-main {
  flex: 1;
  display: flex;
  width: 100%;
}
.ob-stage {
  width: 100%;
  margin: auto 0;
  padding: 10px 0;
  display: flex;
  flex-direction: column;
  gap: 22px;
}

.ob-hero {
  display: flex;
  flex-direction: column;
  align-items: center;
  text-align: center;
}
.ob-logo {
  width: 104px;
  height: 104px;
  margin-bottom: 18px;
  border-radius: 32px;
  display: flex;
  align-items: center;
  justify-content: center;
  background: rgba(255, 255, 255, 0.72);
  border: 1px solid #fff;
  box-shadow: 0 24px 55px -24px rgba(26, 115, 200, 0.75), inset 0 0 0 8px rgba(255, 255, 255, 0.65);
}
.ob-logo :deep(svg) {
  border-radius: 22px;
}

.ob-eyebrow {
  font-size: 11px;
  font-weight: 800;
  letter-spacing: 1.4px;
  text-transform: uppercase;
  color: var(--c-sky);
}
.ob-title {
  margin: 8px 0 0;
  font-size: clamp(30px, 8.4vw, 38px);
  line-height: 1.08;
  letter-spacing: -1px;
  font-weight: 800;
  color: var(--c-ink);
}
.ob-title span {
  color: var(--c-sky);
}
.ob-title--small {
  font-size: clamp(25px, 6.6vw, 31px);
}
.ob-lead {
  margin: 10px 0 0;
  max-width: 420px;
  font-size: 15px;
  line-height: 1.55;
  color: var(--c-muted);
}
.is-step-0 .ob-lead {
  margin-inline: auto;
}

.ob-features {
  list-style: none;
  margin: 0;
  padding: 0;
  display: flex;
  flex-direction: column;
  gap: 10px;
}
.ob-feature {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 12px 14px;
  border-radius: 16px;
  background: rgba(255, 255, 255, 0.72);
  border: 1px solid rgba(255, 255, 255, 0.95);
  box-shadow: 0 12px 30px -26px rgba(20, 33, 61, 0.7);
  backdrop-filter: blur(6px);
}
.ob-feature-icon {
  flex: none;
  width: 42px;
  height: 42px;
  border-radius: 13px;
  display: flex;
  align-items: center;
  justify-content: center;
}
.ob-feature-text {
  display: flex;
  flex-direction: column;
  gap: 2px;
  min-width: 0;
}
.ob-feature-text strong {
  font-size: 14px;
  font-weight: 700;
}
.ob-feature-text > span {
  font-size: 12.5px;
  line-height: 1.4;
  color: var(--c-muted);
}

.ob-chips {
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
}
.ob-chips--center {
  justify-content: center;
}
.ob-chip {
  padding: 5px 9px;
  border-radius: 999px;
  background: #eef4fb;
  color: var(--c-muted);
  font-size: 11.5px;
  font-weight: 600;
}
.ob-chip--tiny {
  padding: 3px 7px;
  font-size: 11px;
  background: #f2f6fb;
}

.ob-head {
  display: flex;
  flex-direction: column;
}

.ob-name {
  display: flex;
  flex-direction: column;
  gap: 12px;
}
.ob-name-input {
  box-sizing: border-box;
  width: 100%;
  padding: 4px 2px 14px;
  border: 0;
  border-bottom: 2px solid #cfdbea;
  border-radius: 0;
  background: transparent;
  color: var(--c-ink);
  font: inherit;
  font-size: clamp(26px, 7.4vw, 32px);
  font-weight: 800;
  letter-spacing: -0.6px;
  outline: none;
  transition: border-color 0.18s ease;
}
.ob-name-input::placeholder {
  font-weight: 600;
  color: #b7c4d6;
}
.ob-name-input:focus {
  border-color: var(--c-sky);
}
.ob-name-input[aria-invalid='true'] {
  border-color: #d64545;
}
.ob-error {
  margin: 0;
  font-size: 12px;
  font-weight: 600;
  color: #b3261e;
}
.ob-greeting {
  align-self: flex-start;
  margin: 0;
  padding: 8px 12px;
  border-radius: 12px;
  font-size: 13px;
  font-weight: 600;
  color: var(--c-green);
  background: var(--c-green-tint);
}

.ob-list {
  display: flex;
  flex-direction: column;
  gap: 10px;
}
.ob-option {
  display: flex;
  align-items: center;
  gap: 12px;
  width: 100%;
  padding: 14px;
  border-radius: 18px;
  border: 1.5px solid var(--c-border);
  background: rgba(255, 255, 255, 0.8);
  color: var(--c-ink);
  text-align: left;
  transition: transform 0.15s ease, border-color 0.15s ease, box-shadow 0.15s ease, background 0.15s ease;
}
.ob-option:active {
  transform: scale(0.99);
}
.ob-option.is-selected {
  border-color: var(--c-sky);
  background: #fff;
  box-shadow: 0 0 0 2px var(--c-sky-tint), 0 16px 34px -26px rgba(26, 115, 200, 0.85);
}
.ob-option-badge {
  flex: none;
  width: 46px;
  height: 46px;
  border-radius: 14px;
  display: flex;
  align-items: center;
  justify-content: center;
}
.ob-option-text {
  flex: 1;
  min-width: 0;
  display: flex;
  flex-direction: column;
  gap: 6px;
}
.ob-option-title {
  font-size: 15px;
  font-weight: 800;
}
.ob-check {
  flex: none;
  box-sizing: border-box;
  width: 24px;
  height: 24px;
  border-radius: 50%;
  border: 2px solid #c3d0e0;
  display: flex;
  align-items: center;
  justify-content: center;
  color: #fff;
  transition: background 0.15s ease, border-color 0.15s ease;
}
.ob-check.on {
  background: var(--c-sky);
  border-color: var(--c-sky);
}

.ob-goals {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 10px;
}
.ob-goal {
  position: relative;
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  padding: 16px;
  border-radius: 18px;
  border: 1.5px solid var(--c-border);
  background: rgba(255, 255, 255, 0.8);
  color: var(--c-ink);
  text-align: left;
  transition: transform 0.15s ease, border-color 0.15s ease, box-shadow 0.15s ease, background 0.15s ease;
}
.ob-goal:active {
  transform: scale(0.99);
}
.ob-goal.is-selected {
  border-color: var(--c-violet);
  background: #fff;
  box-shadow: 0 0 0 2px var(--c-violet-tint), 0 16px 34px -26px rgba(109, 74, 224, 0.8);
}
.ob-goal-min {
  font-size: 29px;
  font-weight: 800;
  line-height: 1;
  letter-spacing: -1px;
}
.ob-goal-min small {
  margin-left: 3px;
  font-size: 12px;
  font-weight: 700;
  letter-spacing: 0;
  color: var(--c-muted);
}
.ob-goal-label {
  margin-top: 5px;
  font-size: 11.5px;
  font-weight: 700;
  letter-spacing: 0.5px;
  text-transform: uppercase;
  color: var(--c-muted);
}
.ob-goal-check {
  position: absolute;
  top: 12px;
  right: 12px;
  width: 20px;
  height: 20px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  color: #fff;
  background: var(--c-violet);
  opacity: 0;
  transform: scale(0.6);
  transition: opacity 0.15s ease, transform 0.15s ease;
}
.ob-goal.is-selected .ob-goal-check {
  opacity: 1;
  transform: scale(1);
}
.ob-summary {
  display: flex;
  align-items: center;
  gap: 10px;
  margin: 0;
  padding: 12px 14px;
  border-radius: 14px;
  background: var(--c-violet-tint);
  color: #3b2a8f;
  font-size: 13px;
  line-height: 1.4;
}
.ob-summary :deep(svg) {
  flex: none;
}

.ob-footer {
  display: flex;
  flex-direction: column;
  gap: 10px;
  padding-top: 6px;
}
.ob-cta {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  width: 100%;
  height: 56px;
  border-radius: 16px;
  color: #fff;
  background: linear-gradient(135deg, #1a73c8 0%, #6d4ae0 100%);
  font-size: 16px;
  font-weight: 700;
  box-shadow: 0 18px 34px -18px rgba(26, 115, 200, 0.85);
  transition: transform 0.15s ease, box-shadow 0.15s ease, opacity 0.2s ease;
}
.ob-cta:not(:disabled):active {
  transform: translateY(1px) scale(0.995);
}
.ob-cta:disabled {
  opacity: 0.45;
  box-shadow: none;
  cursor: default;
}
.ob-safe {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 5px;
  margin: 0;
  text-align: center;
  font-size: 11.5px;
  color: var(--c-muted);
}

.fwd-enter-active,
.fwd-leave-active,
.back-enter-active,
.back-leave-active {
  transition: opacity 0.22s ease, transform 0.22s ease;
}
.fwd-enter-from {
  opacity: 0;
  transform: translateX(22px);
}
.fwd-leave-to {
  opacity: 0;
  transform: translateX(-22px);
}
.back-enter-from {
  opacity: 0;
  transform: translateX(-22px);
}
.back-leave-to {
  opacity: 0;
  transform: translateX(22px);
}
.fade-enter-active,
.fade-leave-active {
  transition: opacity 0.18s ease;
}
.fade-enter-from,
.fade-leave-to {
  opacity: 0;
}

@media (max-width: 380px) {
  .ob-frame {
    padding-inline: 16px;
  }
  .ob-stage {
    gap: 18px;
  }
  .ob-goal {
    padding: 14px;
  }
}

@media (prefers-reduced-motion: reduce) {
  .fwd-enter-active,
  .fwd-leave-active,
  .back-enter-active,
  .back-leave-active,
  .fade-enter-active,
  .fade-leave-active,
  .ob-option,
  .ob-goal,
  .ob-cta {
    transition: none;
  }
}
</style>
