#!/usr/bin/env bash
# À lancer à la racine du projet (là où se trouve package.json) :
#   bash projet-complet.sh
# Remplace les fichiers des scripts précédents par la version complète.
set -e

if [ ! -f package.json ] || [ ! -d src ]; then
  echo "Erreur : lance ce script à la racine du projet."
  exit 1
fi

# Anciens fichiers remplacés par cette version
rm -f src/views/HomePage.vue src/views/SeriePage.vue src/views/BienvenuePage.vue \
      src/data/mock.ts src/data/series.ts src/services/dataService.ts

mkdir -p src/{components,data,services,views,router,theme} supabase

# ===========================================================================
# 1. STYLES GLOBAUX (Palette C – Ciel)
# ===========================================================================
cat > src/theme/app.css <<'EOF'
:root {
  --safe-top: max(var(--ion-safe-area-top, 0px), var(--safe-area-inset-top, 0px));
  --safe-bottom: max(var(--ion-safe-area-bottom, 0px), var(--safe-area-inset-bottom, 0px));
}

button { font-family: inherit; cursor: pointer; border: 0; padding: 0; color: inherit; background: none; }
button:focus-visible, input:focus-visible { outline: 2px solid var(--c-sky); outline-offset: 2px; }

.page {
  box-sizing: border-box; min-height: 100%;
  padding: calc(var(--safe-top) + 20px) 20px calc(var(--safe-bottom) + 24px);
  display: flex; flex-direction: column; gap: 16px;
}
.eyebrow { font-size: 12px; font-weight: 600; letter-spacing: 0.4px; color: var(--c-muted); text-transform: uppercase; }
.title { margin: 2px 0 0; font-size: 24px; font-weight: 700; line-height: 1.25; }
.sec { margin: 0; font-size: 14px; font-weight: 700; }
.lead { margin: 6px 0 0; font-size: 15px; line-height: 1.5; color: var(--c-muted); }
.meta { display: block; margin-top: 2px; font-size: 12px; color: var(--c-muted); }
.empty { text-align: center; color: var(--c-muted); font-size: 14px; line-height: 1.5; padding: 32px 16px; }

.card { background: #fff; border: 1px solid var(--c-border); border-radius: 14px; padding: 16px; display: flex; flex-direction: column; gap: 12px; }
.card-head { display: flex; justify-content: space-between; align-items: center; gap: 8px; }
.chip { font-size: 12px; font-weight: 600; color: var(--c-green); background: var(--c-green-tint); padding: 3px 8px; border-radius: 6px; white-space: nowrap; }
.chip.sky { color: var(--c-sky); background: var(--c-sky-tint); }
.chip.violet { color: var(--c-violet); background: var(--c-violet-tint); }
.chip.plain { color: var(--c-muted); background: #eef3fa; font-weight: 500; }

.badge { width: 44px; height: 44px; border-radius: 12px; flex: none; display: flex; align-items: center; justify-content: center; }
.icon-btn { width: 44px; height: 44px; border-radius: 12px; flex: none; background: #fff; border: 1px solid var(--c-border); display: flex; align-items: center; justify-content: center; color: var(--c-ink); }

.row { display: flex; align-items: center; gap: 14px; width: 100%; min-height: 56px; padding: 12px 0; text-align: left; border-bottom: 1px solid var(--c-border); }
.row-text { flex: 1; min-width: 0; }
.row-title { display: block; font-size: 15px; font-weight: 600; }
.chev { color: var(--c-muted); flex: none; }

.cta { width: 100%; height: 52px; border-radius: 12px; background: var(--c-sky); color: #fff; font-size: 16px; font-weight: 600; }
.cta:disabled { opacity: 0.5; cursor: default; }
.cta.ghost { background: #fff; color: var(--c-sky); border: 1px solid var(--c-border); }
.cta.danger { background: #fff; color: #b3261e; border: 1px solid #f0c9c6; }

.track { flex: 1; height: 4px; border-radius: 2px; background: #e6edf6; }
.fill { height: 4px; border-radius: 2px; background: var(--c-sky); }
.fill.green { background: #2fb67c; }
.pct { font-size: 12px; font-weight: 600; }

.field { height: 52px; width: 100%; box-sizing: border-box; padding: 0 14px; font: inherit; font-size: 16px; color: var(--c-ink); background: #fff; border: 1px solid var(--c-border); border-radius: 12px; outline: none; }
.field:focus-visible { border-color: var(--c-sky); box-shadow: 0 0 0 3px var(--c-sky-tint); }
.search { display: flex; align-items: center; gap: 10px; height: 48px; padding: 0 14px; background: #fff; border: 1px solid var(--c-border); border-radius: 12px; color: var(--c-muted); }
.search input { flex: 1; border: 0; outline: 0; background: none; font: inherit; font-size: 14px; color: var(--c-ink); min-width: 0; }

.seg-ctl { display: flex; gap: 4px; padding: 4px; background: #e9eff7; border-radius: 12px; }
.seg-ctl button { flex: 1; height: 40px; border-radius: 9px; font-size: 14px; font-weight: 600; color: var(--c-muted); }
.seg-ctl button.on { background: #fff; color: var(--c-ink); box-shadow: 0 1px 3px rgba(20, 33, 61, 0.12); }

.opt { display: flex; align-items: center; gap: 14px; width: 100%; padding: 16px; text-align: left; background: #fff; color: var(--c-ink); border: 1px solid var(--c-border); border-radius: 14px; }
.opt.sel { border-color: var(--c-sky); box-shadow: 0 0 0 1px var(--c-sky); background: #f3f9fe; }
.opt-text { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 8px; }
.opt-title { font-size: 16px; font-weight: 700; }
.chips { display: flex; flex-wrap: wrap; gap: 6px; }
.radio { width: 24px; height: 24px; border-radius: 12px; flex: none; box-sizing: border-box; border: 2px solid #b8c6da; display: flex; align-items: center; justify-content: center; color: #fff; }
.radio.on { background: var(--c-sky); border-color: var(--c-sky); }

ion-tab-bar { --background: #fff; --border: 1px solid var(--c-border); }
ion-tab-button { --color: var(--c-muted); --color-selected: var(--c-sky); font-size: 11px; font-weight: 600; gap: 3px; }
EOF

# ===========================================================================
# 2. TYPES ET DONNÉES INITIALES (embarquées dans l'app, stockées dans SQLite)
# ===========================================================================
cat > src/data/types.ts <<'EOF'
export type Tint = 'sky' | 'green' | 'violet';

export interface Profile { prenom: string | null; serie_id: string | null; daily_goal: number; onboarded: boolean }
export interface SerieItem { id: string; label: string; icon: string; tint: Tint; subjects: string[] }
export interface SubjectItem { id: string; name: string; icon: string; tint: Tint; lessons_total: number; lessons_done: number }

export interface LessonItem {
  id: string; subject_id: string; subject_name: string; subject_icon: string; subject_tint: Tint;
  chapter: number; title: string; summary: string; duration_min: number; progress: number; done: boolean;
}
export type Block = { t: 'h' | 'p' | 'li' | 'tip'; text: string };
export interface LessonFull extends LessonItem { content: Block[] }

export interface QuizItem {
  id: string; subject_id: string; subject_name: string; subject_icon: string; subject_tint: Tint;
  title: string; questions_count: number; best_score: number | null;
}
export interface Question { id: string; prompt: string; options: string[]; answer_index: number; explanation: string }
export interface QuizFull { id: string; title: string; subject_name: string; questions: Question[] }

export interface Tip { id: string; title: string; body: string; category: string }
export interface DayStat { day: string; label: string; minutes: number; today: boolean }
export interface Stats { lessons_done: number; quizzes_taken: number; minutes: number }
EOF

cat > src/data/ui.ts <<'EOF'
import type { Tint } from './types';

export const TINT: Record<Tint, { bg: string; fg: string }> = {
  sky: { bg: '#dceefc', fg: '#1a73c8' },
  green: { bg: '#e3f6ec', fg: '#0e6b45' },
  violet: { bg: '#ece7fd', fg: '#6d4ae0' },
};

export const GOALS = [
  { min: 15, label: 'Léger' },
  { min: 30, label: 'Régulier' },
  { min: 45, label: 'Motivé' },
  { min: 60, label: 'Intensif' },
];
EOF

cat > src/data/seed.ts <<'EOF'
import type { Block, Tint } from './types';

// Incrémente cette valeur quand tu modifies le contenu ci-dessous :
// il sera rechargé dans SQLite au prochain lancement (la progression est conservée).
export const SEED_VERSION = 1;

const h = (text: string): Block => ({ t: 'h', text });
const p = (text: string): Block => ({ t: 'p', text });
const li = (text: string): Block => ({ t: 'li', text });
const tip = (text: string): Block => ({ t: 'tip', text });

export const SERIES: { id: string; label: string; icon: string; tint: Tint; position: number }[] = [
  { id: 'S', label: 'Série S', icon: 'physics', tint: 'sky', position: 1 },
  { id: 'L', label: 'Série L', icon: 'french', tint: 'violet', position: 2 },
  { id: 'OSE', label: 'Série OSE', icon: 'chart', tint: 'green', position: 3 },
];

export const SUBJECTS: { id: string; name: string; icon: string; tint: Tint; position: number }[] = [
  { id: 'maths', name: 'Mathématiques', icon: 'math', tint: 'sky', position: 1 },
  { id: 'physique', name: 'Physique-Chimie', icon: 'physics', tint: 'green', position: 2 },
  { id: 'svt', name: 'SVT', icon: 'leaf', tint: 'violet', position: 3 },
  { id: 'malagasy', name: 'Malagasy', icon: 'french', tint: 'green', position: 4 },
  { id: 'francais', name: 'Français', icon: 'french', tint: 'sky', position: 5 },
  { id: 'anglais', name: 'Anglais', icon: 'globe', tint: 'violet', position: 6 },
  { id: 'philo', name: 'Philosophie', icon: 'idea', tint: 'green', position: 7 },
  { id: 'ses', name: 'SES', icon: 'chart', tint: 'green', position: 8 },
  { id: 'histoire', name: 'Histoire-Géographie', icon: 'history', tint: 'violet', position: 9 },
];

// [série, matière, ordre d'affichage dans cette série]
export const SERIE_SUBJECTS: [string, string, number][] = [
  ['S', 'maths', 1], ['S', 'physique', 2], ['S', 'svt', 3],
  ['L', 'malagasy', 1], ['L', 'francais', 2], ['L', 'anglais', 3], ['L', 'philo', 4],
  ['OSE', 'ses', 1], ['OSE', 'maths', 2], ['OSE', 'histoire', 3],
];

const lesson = (subject: string, chapter: number, title: string, summary: string, duration: number, content: Block[]) => ({
  id: `${subject}-${chapter}`, subject_id: subject, chapter, title, summary, duration_min: duration, content,
});

export const LESSONS = [
  lesson('maths', 1, 'Les fonctions affines', 'Définition, pente et représentation graphique.', 10, [
    h('Définition'),
    p('Une fonction affine est une fonction f définie sur ℝ par f(x) = ax + b, où a et b sont deux nombres réels.'),
    li('a est le coefficient directeur (la pente de la droite).'),
    li('b est l’ordonnée à l’origine : f(0) = b.'),
    h('Représentation graphique'),
    p('La représentation graphique de f est une droite. Si a > 0, la fonction est croissante ; si a < 0, elle est décroissante ; si a = 0, elle est constante.'),
    h('Calculer le coefficient directeur'),
    p('Pour deux points A(x1 ; y1) et B(x2 ; y2) de la droite : a = (y2 − y1) / (x2 − x1).'),
    tip('Exemple : pour f(x) = 2x + 1, on a f(3) = 2 × 3 + 1 = 7.'),
  ]),
  lesson('maths', 2, 'Les équations du second degré', 'Discriminant et nombre de solutions.', 12, [
    h('Forme générale'),
    p('Une équation du second degré s’écrit ax² + bx + c = 0, avec a ≠ 0.'),
    h('Le discriminant'),
    p('On calcule Δ = b² − 4ac, puis on distingue trois cas :'),
    li('Δ > 0 : deux solutions x = (−b − √Δ) / 2a et x = (−b + √Δ) / 2a.'),
    li('Δ = 0 : une solution double x = −b / 2a.'),
    li('Δ < 0 : aucune solution réelle.'),
    tip('Exemple : x² − 5x + 6 = 0 donne Δ = 25 − 24 = 1, donc x = 2 ou x = 3.'),
  ]),
  lesson('physique', 1, 'Les forces et le mouvement', 'Poids, principe d’inertie et unités.', 10, [
    h('Qu’est-ce qu’une force ?'),
    p('Une force est une action mécanique exercée sur un objet. Elle se mesure en newtons (N) avec un dynamomètre.'),
    h('Le poids'),
    p('Le poids d’un objet est la force d’attraction de la Terre : P = m × g, avec g ≈ 9,8 N/kg.'),
    h('Principe d’inertie'),
    p('Si les forces qui s’exercent sur un objet se compensent, il reste au repos ou garde un mouvement rectiligne uniforme.'),
    tip('Exemple : un objet de 2 kg a un poids de 2 × 9,8 = 19,6 N.'),
  ]),
  lesson('physique', 2, 'La mole et la concentration', 'Quantité de matière et concentration molaire.', 12, [
    h('La quantité de matière'),
    p('La quantité de matière n s’exprime en moles (mol). Une mole contient 6,02 × 10²³ entités : c’est le nombre d’Avogadro.'),
    li('n = m / M, avec m la masse (g) et M la masse molaire (g/mol).'),
    h('La concentration molaire'),
    p('C = n / V, avec V le volume de solution en litres. Elle s’exprime en mol/L.'),
    tip('Exemple : 11,7 g de NaCl (M = 58,5 g/mol) correspondent à n = 11,7 / 58,5 = 0,2 mol.'),
  ]),
  lesson('svt', 1, 'La cellule, unité du vivant', 'Organisation d’une cellule animale et végétale.', 8, [
    h('Une unité commune'),
    p('Tous les êtres vivants sont constitués d’une ou de plusieurs cellules.'),
    li('La membrane plasmique délimite la cellule.'),
    li('Le cytoplasme contient les organites.'),
    li('Le noyau renferme l’ADN dans une cellule eucaryote.'),
    h('Cellule végétale'),
    p('Elle possède en plus une paroi, des chloroplastes et une grande vacuole.'),
  ]),
  lesson('svt', 2, 'La photosynthèse', 'Comment les plantes fabriquent leur matière.', 10, [
    h('Le principe'),
    p('Les plantes vertes produisent leur matière organique grâce à la lumière.'),
    p('6 CO₂ + 6 H₂O + énergie lumineuse → C₆H₁₂O₆ + 6 O₂'),
    h('Où et comment ?'),
    p('La photosynthèse se déroule dans les chloroplastes, grâce à la chlorophylle qui capte la lumière.'),
    tip('À retenir : la plante absorbe du dioxyde de carbone et rejette du dioxygène.'),
  ]),
  lesson('malagasy', 1, 'Le hainteny, poésie malgache', 'Une poésie traditionnelle faite d’images et de proverbes.', 8, [
    h('Qu’est-ce que le hainteny ?'),
    p('Le hainteny est une forme de poésie traditionnelle de Madagascar, riche en métaphores et en proverbes.'),
    li('Il s’exprime par des images et des sous-entendus.'),
    li('Il est souvent échangé comme un dialogue, par exemple entre amoureux.'),
    p('Au début du XXᵉ siècle, Jean Paulhan a publié un recueil de hainteny merina.'),
  ]),
  lesson('malagasy', 2, 'Le kabary et les ohabolana', 'L’art oratoire et les proverbes malgaches.', 8, [
    h('Le kabary'),
    p('Le kabary est un art oratoire traditionnel : un discours solennel prononcé lors des cérémonies et des événements familiaux.'),
    h('Les ohabolana'),
    p('Les ohabolana sont les proverbes malgaches. Ils transmettent des conseils et des valeurs, et ils nourrissent souvent le kabary.'),
    tip('Retiens : kabary = discours, ohabolana = proverbes.'),
  ]),
  lesson('francais', 1, 'Le commentaire composé', 'Structure et méthode du commentaire.', 12, [
    h('La structure'),
    li('Introduction : accroche, présentation du texte, problématique, annonce du plan.'),
    li('Développement : deux ou trois axes, chacun organisé en idée, citation, analyse.'),
    li('Conclusion : bilan de la démonstration et ouverture.'),
    h('Conseil de méthode'),
    p('Chaque axe répond à la problématique. Appuie toujours tes analyses sur des citations courtes et précises.'),
  ]),
  lesson('francais', 2, 'Les figures de style', 'Reconnaître et nommer les principales figures.', 10, [
    h('Les figures à connaître'),
    li('La comparaison rapproche deux éléments avec un outil (comme, tel).'),
    li('La métaphore le fait sans outil : « cet homme est un lion ».'),
    li('La personnification donne des traits humains à une chose.'),
    li('L’hyperbole exagère pour frapper l’esprit.'),
    li('L’antithèse oppose deux idées contraires.'),
    tip('Pour analyser une figure, nomme-la puis explique son effet sur le lecteur.'),
  ]),
  lesson('anglais', 1, 'Le present perfect', 'Former et utiliser le present perfect.', 10, [
    h('Formation'),
    p('have / has + participe passé : « She has lived here for five years. »'),
    h('Emplois'),
    li('Une action passée qui a un lien avec le présent.'),
    li('Une expérience de vie : « I have visited Paris. »'),
    li('Une durée avec for (pendant) ou since (depuis).'),
    tip('On ne l’emploie pas avec une date précise du passé (yesterday, in 2010).'),
  ]),
  lesson('anglais', 2, 'Les verbes modaux', 'Can, must, should, may.', 8, [
    h('Les modaux essentiels'),
    li('can : capacité ou permission.'),
    li('must : obligation forte.'),
    li('should : conseil.'),
    li('may : possibilité ou permission formelle.'),
    h('Règles'),
    p('Les modaux n’ont pas de « s » à la 3ᵉ personne et sont suivis du verbe à l’infinitif sans « to » : « He can swim. »'),
  ]),
  lesson('philo', 1, 'Qu’est-ce que la conscience ?', 'Conscience de soi et inconscient.', 12, [
    h('Définition'),
    p('La conscience est la connaissance que nous avons de nous-mêmes et du monde qui nous entoure.'),
    h('Deux repères'),
    li('Descartes : « Je pense, donc je suis » (le cogito) fait de la pensée la première certitude.'),
    li('Freud : l’inconscient limite le pouvoir de la conscience sur nos actes.'),
    tip('Question possible : sommes-nous toujours maîtres de nos pensées ?'),
  ]),
  lesson('philo', 2, 'La liberté', 'Libre arbitre, déterminisme et liberté.', 12, [
    h('Que veut dire être libre ?'),
    p('Être libre, c’est pouvoir choisir et agir sans contrainte extérieure. Mais nos choix sont-ils vraiment indépendants de tout déterminisme ?'),
    li('Sartre : l’homme est « condamné à être libre » et responsable de ses choix.'),
    li('Spinoza : la liberté est la connaissance de la nécessité.'),
    tip('Distingue bien libre arbitre (choisir) et déterminisme (tout a une cause).'),
  ]),
  lesson('ses', 1, 'Les facteurs de la croissance', 'Travail, capital et progrès technique.', 10, [
    h('La croissance économique'),
    p('C’est l’augmentation soutenue de la production d’un pays, mesurée par le PIB en volume (corrigé de l’inflation).'),
    h('Les facteurs'),
    li('Le travail : quantité et qualité de la main-d’œuvre.'),
    li('Le capital : machines, équipements, investissements.'),
    li('Le progrès technique, qui augmente la productivité.'),
  ]),
  lesson('ses', 2, 'Le marché et les prix', 'Offre, demande et prix d’équilibre.', 10, [
    h('Offre et demande'),
    p('Sur un marché, le prix d’équilibre est celui pour lequel l’offre est égale à la demande.'),
    li('Si la demande dépasse l’offre, le prix tend à augmenter.'),
    li('Si l’offre dépasse la demande, le prix tend à baisser.'),
    tip('Limite : en situation de monopole ou de concurrence imparfaite, les prix ne se forment pas ainsi.'),
  ]),
  lesson('histoire', 1, 'Madagascar, de la colonisation à l’indépendance', 'De 1896 à 1960.', 12, [
    h('La colonisation française'),
    p('En 1895, les troupes françaises prennent Antananarivo. Madagascar est annexé par la France en 1896 et Gallieni en devient le gouverneur général.'),
    h('Vers l’indépendance'),
    li('1947 : insurrection malgache, durement réprimée.'),
    li('26 juin 1960 : indépendance de Madagascar.'),
    li('Philibert Tsiranana devient le premier président.'),
  ]),
  lesson('histoire', 2, 'La Guerre froide', 'L’affrontement entre les deux blocs, 1947–1991.', 12, [
    h('Deux blocs'),
    p('Après 1945, le monde est dominé par deux superpuissances : les États-Unis (bloc de l’Ouest) et l’URSS (bloc de l’Est).'),
    h('Repères'),
    li('1961 : construction du mur de Berlin.'),
    li('1962 : crise des missiles de Cuba.'),
    li('1991 : dissolution de l’URSS.'),
    tip('Les deux superpuissances ne s’affrontent jamais directement : c’est un équilibre de la terreur.'),
  ]),
];

const quiz = (subject: string, title: string, qs: [string, string[], number, string][]) => ({
  id: `quiz-${subject}`, subject_id: subject, title,
  questions: qs.map(([prompt, options, answer_index, explanation], i) => ({
    id: `quiz-${subject}-q${i + 1}`, position: i + 1, prompt, options, answer_index, explanation,
  })),
});

export const QUIZZES = [
  quiz('maths', 'Fonctions et équations', [
    ['Si f(x) = 3x − 2, que vaut f(4) ?', ['10', '12', '14', '6'], 0, 'f(4) = 3 × 4 − 2 = 10.'],
    ['Quel est le discriminant de x² − 5x + 6 ?', ['25', '1', '−1', '49'], 1, 'Δ = (−5)² − 4 × 1 × 6 = 25 − 24 = 1.'],
    ['Si Δ < 0, combien l’équation a-t-elle de solutions réelles ?', ['2', '1', '0', 'Une infinité'], 2, 'Un discriminant négatif signifie aucune solution réelle.'],
  ]),
  quiz('physique', 'Forces et quantité de matière', [
    ['Quelle est l’unité de la force ?', ['Le joule', 'Le newton', 'Le watt', 'Le pascal'], 1, 'La force se mesure en newtons (N).'],
    ['Quel est le poids d’un objet de 5 kg (g = 9,8 N/kg) ?', ['5 N', '14,8 N', '49 N', '0,51 N'], 2, 'P = m × g = 5 × 9,8 = 49 N.'],
    ['Combien d’entités contient une mole ?', ['6,02 × 10²²', '6,02 × 10²³', '3 × 10⁸', '1 000'], 1, 'C’est le nombre d’Avogadro : 6,02 × 10²³.'],
  ]),
  quiz('svt', 'Cellule et photosynthèse', [
    ['Quel organite contient la chlorophylle ?', ['Le noyau', 'La mitochondrie', 'Le chloroplaste', 'La vacuole'], 2, 'La chlorophylle se trouve dans les chloroplastes.'],
    ['Quel gaz les plantes absorbent-elles pour la photosynthèse ?', ['Le dioxygène', 'Le dioxyde de carbone', 'Le diazote', 'L’hydrogène'], 1, 'Elles absorbent du CO₂ et rejettent du dioxygène.'],
    ['Quelle structure contient l’ADN dans une cellule eucaryote ?', ['La paroi', 'Le cytoplasme', 'La membrane', 'Le noyau'], 3, 'L’ADN est dans le noyau.'],
  ]),
  quiz('malagasy', 'Culture et littérature malgaches', [
    ['Que sont les ohabolana ?', ['Des danses', 'Des proverbes', 'Des instruments', 'Des plats'], 1, 'Les ohabolana sont les proverbes malgaches.'],
    ['Le kabary est surtout…', ['Un sport', 'Une monnaie', 'Un art oratoire', 'Un calendrier'], 2, 'C’est un discours solennel prononcé lors des cérémonies.'],
    ['Le hainteny est…', ['Un roman', 'Une poésie traditionnelle', 'Une loi', 'Une carte'], 1, 'Le hainteny est une poésie traditionnelle malgache.'],
  ]),
  quiz('francais', 'Méthode et figures de style', [
    ['« Cet homme est un lion » est…', ['Une comparaison', 'Une métaphore', 'Une hyperbole', 'Une antithèse'], 1, 'Pas d’outil de comparaison : c’est une métaphore.'],
    ['Où place-t-on la problématique dans un commentaire composé ?', ['En conclusion', 'Dans le 2ᵉ axe', 'Dans l’introduction', 'Nulle part'], 2, 'La problématique se pose dans l’introduction.'],
    ['Quelle figure oppose deux idées contraires ?', ['L’antithèse', 'La personnification', 'La litote', 'L’anaphore'], 0, 'C’est l’antithèse.'],
  ]),
  quiz('anglais', 'Grammaire anglaise', [
    ['Complète : She ___ lived here for five years.', ['have', 'has', 'is', 'was'], 1, 'À la 3ᵉ personne du singulier : has + participe passé.'],
    ['Quel modal exprime un conseil ?', ['must', 'can', 'may', 'should'], 3, '« Should » exprime un conseil.'],
    ['Quelle phrase est correcte ?', ['He cans swim.', 'He can swims.', 'He can to swim.', 'He can swim.'], 3, 'Après un modal : verbe à l’infinitif sans « to », sans « s ».'],
  ]),
  quiz('philo', 'Conscience et liberté', [
    ['Qui a écrit « Je pense, donc je suis » ?', ['Platon', 'Descartes', 'Sartre', 'Freud'], 1, 'C’est le cogito de Descartes.'],
    ['Selon Sartre, l’homme est…', ['Déterminé par sa nature', 'Né bon', 'Condamné à être libre', 'Toujours inconscient'], 2, 'Pour Sartre, nous sommes condamnés à être libres.'],
    ['Quel penseur met en avant le rôle de l’inconscient ?', ['Kant', 'Freud', 'Spinoza', 'Descartes'], 1, 'Freud a placé l’inconscient au cœur de sa théorie.'],
  ]),
  quiz('ses', 'Croissance et marché', [
    ['Que mesure le PIB en volume ?', ['Les prix', 'Le chômage', 'La production corrigée de l’inflation', 'Les impôts'], 2, 'Le PIB en volume mesure la production, hors effet des prix.'],
    ['Si la demande dépasse l’offre, le prix tend à…', ['Baisser', 'Rester fixe', 'Augmenter', 'Disparaître'], 2, 'Une demande forte pousse le prix à la hausse.'],
    ['Quels sont les deux principaux facteurs de production ?', ['Le prix et la monnaie', 'Le travail et le capital', 'L’impôt et la dette', 'L’offre et la demande'], 1, 'Le travail et le capital sont les facteurs de production.'],
  ]),
  quiz('histoire', 'Madagascar et Guerre froide', [
    ['En quelle année Madagascar devient-il indépendant ?', ['1896', '1947', '1960', '1975'], 2, 'L’indépendance a été proclamée le 26 juin 1960.'],
    ['Qui fut le premier président de la République malgache ?', ['Didier Ratsiraka', 'Philibert Tsiranana', 'Albert Zafy', 'Marc Ravalomanana'], 1, 'Philibert Tsiranana dirige le pays de 1960 à 1972.'],
    ['Quelle construction symbolise la division de l’Allemagne pendant la Guerre froide ?', ['La muraille de Chine', 'Le canal de Suez', 'La ligne Maginot', 'Le mur de Berlin'], 3, 'Le mur de Berlin est construit en 1961.'],
  ]),
];

export const TIPS = [
  { id: 'tip-pomodoro', title: 'La méthode Pomodoro', category: 'Méthode', body: 'Travaille 25 minutes sans distraction, puis fais 5 minutes de pause. Après 4 cycles, prends une pause plus longue de 20 minutes.' },
  { id: 'tip-voix', title: 'Révise à voix haute', category: 'Mémoire', body: 'Expliquer une leçon à voix haute, comme si tu l’enseignais, te montre tout de suite ce que tu n’as pas compris.' },
  { id: 'tip-espacer', title: 'Espace tes révisions', category: 'Mémoire', body: 'Relis une leçon le lendemain, puis 3 jours après, puis une semaine après. Tu retiens bien plus longtemps.' },
  { id: 'tip-fiches', title: 'Fais des fiches', category: 'Méthode', body: 'Une fiche = une notion : définition, formule ou idée clé, et un exemple. Garde-les courtes.' },
  { id: 'tip-annales', title: 'Entraîne-toi avec des annales', category: 'Examen', body: 'Fais des sujets d’examen en temps limité, puis corrige-toi. C’est le meilleur moyen de repérer tes points faibles.' },
  { id: 'tip-sommeil', title: 'Dors avant l’examen', category: 'Examen', body: 'Le sommeil consolide la mémoire. Mieux vaut une bonne nuit qu’une révision de dernière minute.' },
];
EOF

# ===========================================================================
# 3. BASE SQLITE : schéma, remplissage initial, accès
# ===========================================================================
cat > src/services/db.ts <<'EOF'
import { Capacitor } from '@capacitor/core';
import {
  CapacitorSQLite,
  SQLiteConnection,
  type SQLiteDBConnection,
} from '@capacitor-community/sqlite';
import { LESSONS, QUIZZES, SEED_VERSION, SERIES, SERIE_SUBJECTS, SUBJECTS, TIPS } from '@/data/seed';

// Nouveau nom = base neuve (l'ancienne base de test n'est plus utilisée)
const DB_NAME = 'cap_lycee_v2';
const isWeb = Capacitor.getPlatform() === 'web';

const sqlite = new SQLiteConnection(CapacitorSQLite);
let db: SQLiteDBConnection | null = null;

export type Stmt = { statement: string; values: unknown[] };

const SCHEMA = `
CREATE TABLE IF NOT EXISTS meta (key TEXT PRIMARY KEY NOT NULL, value TEXT);

CREATE TABLE IF NOT EXISTS profile (
  id INTEGER PRIMARY KEY CHECK (id = 1),
  prenom TEXT,
  serie_id TEXT,
  daily_goal INTEGER NOT NULL DEFAULT 30,
  onboarded INTEGER NOT NULL DEFAULT 0
);
INSERT OR IGNORE INTO profile (id) VALUES (1);

-- Contenu (identique à Supabase, rechargé par la synchronisation)
CREATE TABLE IF NOT EXISTS series (id TEXT PRIMARY KEY NOT NULL, label TEXT NOT NULL, icon TEXT NOT NULL, tint TEXT NOT NULL, position INTEGER NOT NULL DEFAULT 0);
CREATE TABLE IF NOT EXISTS subjects (id TEXT PRIMARY KEY NOT NULL, name TEXT NOT NULL, icon TEXT NOT NULL, tint TEXT NOT NULL, position INTEGER NOT NULL DEFAULT 0);
CREATE TABLE IF NOT EXISTS serie_subjects (serie_id TEXT NOT NULL, subject_id TEXT NOT NULL, position INTEGER NOT NULL DEFAULT 0, PRIMARY KEY (serie_id, subject_id));
CREATE TABLE IF NOT EXISTS lessons (id TEXT PRIMARY KEY NOT NULL, subject_id TEXT NOT NULL, chapter INTEGER NOT NULL, title TEXT NOT NULL, summary TEXT NOT NULL DEFAULT '', duration_min INTEGER NOT NULL DEFAULT 10, content TEXT NOT NULL DEFAULT '[]');
CREATE TABLE IF NOT EXISTS quizzes (id TEXT PRIMARY KEY NOT NULL, subject_id TEXT NOT NULL, title TEXT NOT NULL);
CREATE TABLE IF NOT EXISTS questions (id TEXT PRIMARY KEY NOT NULL, quiz_id TEXT NOT NULL, position INTEGER NOT NULL DEFAULT 0, prompt TEXT NOT NULL, options TEXT NOT NULL, answer_index INTEGER NOT NULL, explanation TEXT NOT NULL DEFAULT '');
CREATE TABLE IF NOT EXISTS tips (id TEXT PRIMARY KEY NOT NULL, title TEXT NOT NULL, body TEXT NOT NULL, category TEXT NOT NULL DEFAULT '');

-- Données de l'élève (jamais écrasées par la synchronisation)
CREATE TABLE IF NOT EXISTS lesson_progress (lesson_id TEXT PRIMARY KEY NOT NULL, progress INTEGER NOT NULL DEFAULT 0, done INTEGER NOT NULL DEFAULT 0, updated_at INTEGER NOT NULL);
CREATE TABLE IF NOT EXISTS quiz_results (id INTEGER PRIMARY KEY AUTOINCREMENT, quiz_id TEXT NOT NULL, score INTEGER NOT NULL, total INTEGER NOT NULL, taken_at INTEGER NOT NULL);
CREATE TABLE IF NOT EXISTS study_log (day TEXT PRIMARY KEY NOT NULL, minutes INTEGER NOT NULL DEFAULT 0);

CREATE TABLE IF NOT EXISTS cache (key TEXT PRIMARY KEY NOT NULL, value TEXT NOT NULL, updated_at INTEGER NOT NULL);
`;

export const CONTENT_TABLES = ['series', 'subjects', 'serie_subjects', 'lessons', 'quizzes', 'questions', 'tips'] as const;

function seedStatements(): Stmt[] {
  const s: Stmt[] = CONTENT_TABLES.map((t) => ({ statement: `DELETE FROM ${t};`, values: [] }));
  for (const x of SERIES)
    s.push({ statement: 'INSERT INTO series (id, label, icon, tint, position) VALUES (?, ?, ?, ?, ?);', values: [x.id, x.label, x.icon, x.tint, x.position] });
  for (const x of SUBJECTS)
    s.push({ statement: 'INSERT INTO subjects (id, name, icon, tint, position) VALUES (?, ?, ?, ?, ?);', values: [x.id, x.name, x.icon, x.tint, x.position] });
  for (const [serie, subject, position] of SERIE_SUBJECTS)
    s.push({ statement: 'INSERT INTO serie_subjects (serie_id, subject_id, position) VALUES (?, ?, ?);', values: [serie, subject, position] });
  for (const l of LESSONS)
    s.push({
      statement: 'INSERT INTO lessons (id, subject_id, chapter, title, summary, duration_min, content) VALUES (?, ?, ?, ?, ?, ?, ?);',
      values: [l.id, l.subject_id, l.chapter, l.title, l.summary, l.duration_min, JSON.stringify(l.content)],
    });
  for (const q of QUIZZES) {
    s.push({ statement: 'INSERT INTO quizzes (id, subject_id, title) VALUES (?, ?, ?);', values: [q.id, q.subject_id, q.title] });
    for (const x of q.questions)
      s.push({
        statement: 'INSERT INTO questions (id, quiz_id, position, prompt, options, answer_index, explanation) VALUES (?, ?, ?, ?, ?, ?, ?);',
        values: [x.id, q.id, x.position, x.prompt, JSON.stringify(x.options), x.answer_index, x.explanation],
      });
  }
  for (const t of TIPS)
    s.push({ statement: 'INSERT INTO tips (id, title, body, category) VALUES (?, ?, ?, ?);', values: [t.id, t.title, t.body, t.category] });
  s.push({ statement: 'INSERT OR REPLACE INTO meta (key, value) VALUES (?, ?);', values: ['content_source', `seed:${SEED_VERSION}`] });
  return s;
}

export async function initDb(): Promise<void> {
  if (db) return;

  if (isWeb) {
    const { defineCustomElements } = await import('jeep-sqlite/loader');
    defineCustomElements(window);
    document.body.appendChild(document.createElement('jeep-sqlite'));
    await customElements.whenDefined('jeep-sqlite');
    await sqlite.initWebStore();
  }

  const consistent = (await sqlite.checkConnectionsConsistency()).result;
  const exists = (await sqlite.isConnection(DB_NAME, false)).result;
  const conn =
    consistent && exists
      ? await sqlite.retrieveConnection(DB_NAME, false)
      : await sqlite.createConnection(DB_NAME, false, 'no-encryption', 1, false);

  await conn.open();
  await conn.execute(SCHEMA);
  db = conn;

  // Premier lancement (ou nouvelle version du contenu embarqué) : on remplit la base.
  // Si le contenu vient de Supabase ('remote'), on n'y touche pas.
  const source = await metaGet('content_source');
  if (!source || (source.startsWith('seed:') && source !== `seed:${SEED_VERSION}`)) {
    await batch(seedStatements());
  }
}

function need(): SQLiteDBConnection {
  if (!db) throw new Error('Base SQLite non initialisée');
  return db;
}

async function persist(): Promise<void> {
  if (isWeb) await sqlite.saveToStore(DB_NAME);
}

export async function all<T = Record<string, any>>(sql: string, params: unknown[] = []): Promise<T[]> {
  const res = await need().query(sql, params);
  return (res.values ?? []) as T[];
}

export async function run(sql: string, params: unknown[] = []): Promise<void> {
  await need().run(sql, params);
  await persist();
}

export async function batch(statements: Stmt[]): Promise<void> {
  await need().executeSet(statements, true);
  await persist();
}

export async function metaGet(key: string): Promise<string | null> {
  const rows = await all<{ value: string | null }>('SELECT value FROM meta WHERE key = ?;', [key]);
  return rows[0]?.value ?? null;
}

// --- Cache clé/valeur --------------------------------------------------------

export async function cacheSet(key: string, value: unknown): Promise<void> {
  await run('INSERT OR REPLACE INTO cache (key, value, updated_at) VALUES (?, ?, ?);', [key, JSON.stringify(value), Date.now()]);
}

export async function cacheGet<T>(key: string): Promise<T | null> {
  const rows = await all<{ value: string }>('SELECT value FROM cache WHERE key = ?;', [key]);
  return rows[0] ? (JSON.parse(rows[0].value) as T) : null;
}
EOF

cat > src/services/repo.ts <<'EOF'
import { all, batch, run } from './db';
import type {
  DayStat, LessonFull, LessonItem, Profile, QuizFull, QuizItem, SerieItem, Stats, SubjectItem, Tip,
} from '@/data/types';

// --- Dates ------------------------------------------------------------------

export function dayKey(d: Date = new Date()): string {
  const m = String(d.getMonth() + 1).padStart(2, '0');
  const day = String(d.getDate()).padStart(2, '0');
  return `${d.getFullYear()}-${m}-${day}`;
}

// --- Profil -----------------------------------------------------------------

export async function getProfile(): Promise<Profile> {
  const r = (await all('SELECT prenom, serie_id, daily_goal, onboarded FROM profile WHERE id = 1;'))[0];
  return {
    prenom: r?.prenom?.trim() || null,
    serie_id: r?.serie_id || null,
    daily_goal: r?.daily_goal ?? 30,
    onboarded: !!r?.onboarded,
  };
}

export async function updateProfile(patch: Partial<Profile>): Promise<void> {
  const sets: string[] = [];
  const values: unknown[] = [];
  if (patch.prenom !== undefined) { sets.push('prenom = ?'); values.push(patch.prenom?.trim() ?? null); }
  if (patch.serie_id !== undefined) { sets.push('serie_id = ?'); values.push(patch.serie_id); }
  if (patch.daily_goal !== undefined) { sets.push('daily_goal = ?'); values.push(patch.daily_goal); }
  if (patch.onboarded !== undefined) { sets.push('onboarded = ?'); values.push(patch.onboarded ? 1 : 0); }
  if (!sets.length) return;
  await run(`UPDATE profile SET ${sets.join(', ')} WHERE id = 1;`, values);
}

/** Efface la progression et le profil (le contenu des cours est conservé). */
export async function resetAll(): Promise<void> {
  await batch([
    { statement: 'DELETE FROM lesson_progress;', values: [] },
    { statement: 'DELETE FROM quiz_results;', values: [] },
    { statement: 'DELETE FROM study_log;', values: [] },
    { statement: 'DELETE FROM cache;', values: [] },
    { statement: 'UPDATE profile SET prenom = NULL, serie_id = NULL, daily_goal = 30, onboarded = 0 WHERE id = 1;', values: [] },
  ]);
}

// --- Séries et matières -------------------------------------------------------

export async function listSeries(): Promise<SerieItem[]> {
  const series = await all<Omit<SerieItem, 'subjects'>>('SELECT id, label, icon, tint FROM series ORDER BY position;');
  const out: SerieItem[] = [];
  for (const s of series) {
    const names = await all<{ name: string }>(
      'SELECT sub.name FROM serie_subjects ss JOIN subjects sub ON sub.id = ss.subject_id WHERE ss.serie_id = ? ORDER BY ss.position;',
      [s.id],
    );
    out.push({ ...s, subjects: names.map((n) => n.name) });
  }
  return out;
}

const SUBJECT_COLS = `s.id, s.name, s.icon, s.tint,
  (SELECT COUNT(*) FROM lessons l WHERE l.subject_id = s.id) AS lessons_total,
  (SELECT COUNT(*) FROM lessons l JOIN lesson_progress p ON p.lesson_id = l.id WHERE l.subject_id = s.id AND p.done = 1) AS lessons_done`;

/** Seulement les matières de la série de l'élève. */
export async function subjectsForSerie(serieId: string): Promise<SubjectItem[]> {
  return all<SubjectItem>(
    `SELECT ${SUBJECT_COLS} FROM serie_subjects ss JOIN subjects s ON s.id = ss.subject_id WHERE ss.serie_id = ? ORDER BY ss.position;`,
    [serieId],
  );
}

export async function subjectById(id: string): Promise<SubjectItem | null> {
  return (await all<SubjectItem>(`SELECT ${SUBJECT_COLS} FROM subjects s WHERE s.id = ?;`, [id]))[0] ?? null;
}

// --- Leçons -------------------------------------------------------------------

const LESSON_COLS = `l.id, l.subject_id, s.name AS subject_name, s.icon AS subject_icon, s.tint AS subject_tint,
  l.chapter, l.title, l.summary, l.duration_min, COALESCE(p.progress, 0) AS progress, COALESCE(p.done, 0) AS done`;
const LESSON_FROM = `FROM lessons l JOIN subjects s ON s.id = l.subject_id LEFT JOIN lesson_progress p ON p.lesson_id = l.id`;
const mapLesson = (r: any): LessonItem => ({ ...r, done: !!r.done });

export async function lessonsForSerie(serieId: string): Promise<LessonItem[]> {
  const rows = await all(
    `SELECT ${LESSON_COLS} ${LESSON_FROM} JOIN serie_subjects ss ON ss.subject_id = s.id AND ss.serie_id = ? ORDER BY ss.position, l.chapter;`,
    [serieId],
  );
  return rows.map(mapLesson);
}

export async function lessonsBySubject(subjectId: string): Promise<LessonItem[]> {
  const rows = await all(`SELECT ${LESSON_COLS} ${LESSON_FROM} WHERE l.subject_id = ? ORDER BY l.chapter;`, [subjectId]);
  return rows.map(mapLesson);
}

export async function lessonById(id: string): Promise<LessonFull | null> {
  const r = (await all(`SELECT ${LESSON_COLS}, l.content ${LESSON_FROM} WHERE l.id = ?;`, [id]))[0];
  return r ? { ...mapLesson(r), content: JSON.parse(r.content || '[]') } : null;
}

/** Leçon à reprendre : la dernière commencée, sinon la première non terminée. */
export async function resumeLesson(serieId: string): Promise<LessonItem | null> {
  const r = (
    await all(
      `SELECT ${LESSON_COLS} ${LESSON_FROM} JOIN serie_subjects ss ON ss.subject_id = s.id AND ss.serie_id = ?
       WHERE COALESCE(p.done, 0) = 0
       ORDER BY (COALESCE(p.progress, 0) > 0) DESC, p.updated_at DESC, ss.position, l.chapter LIMIT 1;`,
      [serieId],
    )
  )[0];
  return r ? mapLesson(r) : null;
}

export async function saveProgress(lessonId: string, progress: number, done = false): Promise<void> {
  await run(
    `INSERT INTO lesson_progress (lesson_id, progress, done, updated_at) VALUES (?, ?, ?, ?)
     ON CONFLICT(lesson_id) DO UPDATE SET progress = MAX(progress, excluded.progress), done = MAX(done, excluded.done), updated_at = excluded.updated_at;`,
    [lessonId, Math.min(100, Math.round(progress)), done ? 1 : 0, Date.now()],
  );
}

// --- Suivi d'étude ------------------------------------------------------------

export async function logStudy(minutes: number): Promise<void> {
  await run(
    'INSERT INTO study_log (day, minutes) VALUES (?, ?) ON CONFLICT(day) DO UPDATE SET minutes = minutes + excluded.minutes;',
    [dayKey(), minutes],
  );
}

export async function todayMinutes(): Promise<number> {
  const r = await all<{ minutes: number }>('SELECT minutes FROM study_log WHERE day = ?;', [dayKey()]);
  return r[0]?.minutes ?? 0;
}

export async function studyWeek(): Promise<DayStat[]> {
  const dates: Date[] = [];
  for (let i = 6; i >= 0; i--) {
    const d = new Date();
    d.setDate(d.getDate() - i);
    dates.push(d);
  }
  const rows = await all<{ day: string; minutes: number }>('SELECT day, minutes FROM study_log WHERE day >= ?;', [dayKey(dates[0])]);
  const byDay = new Map(rows.map((r) => [r.day, r.minutes]));
  return dates.map((d, i) => ({
    day: dayKey(d),
    label: d.toLocaleDateString('fr-FR', { weekday: 'narrow' }).toUpperCase(),
    minutes: byDay.get(dayKey(d)) ?? 0,
    today: i === dates.length - 1,
  }));
}

/** Nombre de jours consécutifs d'étude (aujourd'hui compte s'il y a de l'activité). */
export async function streakDays(): Promise<number> {
  const rows = await all<{ day: string }>('SELECT day FROM study_log WHERE minutes > 0 ORDER BY day DESC LIMIT 400;');
  const days = new Set(rows.map((r) => r.day));
  const d = new Date();
  if (!days.has(dayKey(d))) d.setDate(d.getDate() - 1);
  let n = 0;
  while (days.has(dayKey(d))) { n++; d.setDate(d.getDate() - 1); }
  return n;
}

export async function getStats(): Promise<Stats> {
  const lessons = (await all<{ n: number }>('SELECT COUNT(*) AS n FROM lesson_progress WHERE done = 1;'))[0]?.n ?? 0;
  const quizzes = (await all<{ n: number }>('SELECT COUNT(*) AS n FROM quiz_results;'))[0]?.n ?? 0;
  const minutes = (await all<{ n: number }>('SELECT COALESCE(SUM(minutes), 0) AS n FROM study_log;'))[0]?.n ?? 0;
  return { lessons_done: lessons, quizzes_taken: quizzes, minutes };
}

// --- Quiz et astuces -------------------------------------------------------------

const QUIZ_SELECT = `SELECT q.id, q.subject_id, s.name AS subject_name, s.icon AS subject_icon, s.tint AS subject_tint, q.title,
  (SELECT COUNT(*) FROM questions x WHERE x.quiz_id = q.id) AS questions_count,
  (SELECT MAX(score) FROM quiz_results r WHERE r.quiz_id = q.id) AS best_score
  FROM quizzes q JOIN subjects s ON s.id = q.subject_id`;

export async function quizzesForSerie(serieId: string): Promise<QuizItem[]> {
  return all<QuizItem>(`${QUIZ_SELECT} JOIN serie_subjects ss ON ss.subject_id = s.id AND ss.serie_id = ? ORDER BY ss.position;`, [serieId]);
}

export async function quizForSubject(subjectId: string): Promise<QuizItem | null> {
  return (await all<QuizItem>(`${QUIZ_SELECT} WHERE q.subject_id = ? LIMIT 1;`, [subjectId]))[0] ?? null;
}

export async function quizById(id: string): Promise<QuizFull | null> {
  const q = (await all<{ id: string; title: string; subject_name: string }>(
    'SELECT q.id, q.title, s.name AS subject_name FROM quizzes q JOIN subjects s ON s.id = q.subject_id WHERE q.id = ?;',
    [id],
  ))[0];
  if (!q) return null;
  const rows = await all('SELECT id, prompt, options, answer_index, explanation FROM questions WHERE quiz_id = ? ORDER BY position;', [id]);
  return { ...q, questions: rows.map((r) => ({ ...r, options: JSON.parse(r.options) })) };
}

export async function saveQuizResult(quizId: string, score: number, total: number): Promise<void> {
  await run('INSERT INTO quiz_results (quiz_id, score, total, taken_at) VALUES (?, ?, ?, ?);', [quizId, score, total, Date.now()]);
  await logStudy(5);
}

export async function listTips(): Promise<Tip[]> {
  return all<Tip>('SELECT id, title, body, category FROM tips ORDER BY id;');
}
EOF

# ===========================================================================
# 4. SUPABASE : client, synchronisation optionnelle, schéma SQL
# ===========================================================================
cat > src/services/supabase.ts <<'EOF'
import { createClient } from '@supabase/supabase-js';

export const supabase = createClient(
  import.meta.env.VITE_SUPABASE_URL,
  import.meta.env.VITE_SUPABASE_ANON_KEY,
);
EOF

cat > src/services/sync.ts <<'EOF'
import { supabase } from './supabase';
import { batch, CONTENT_TABLES, type Stmt } from './db';

// Désactivée tant que VITE_USE_MOCK=true (contenu embarqué dans l'app).
const REMOTE = import.meta.env.VITE_USE_MOCK === 'false';

const COLUMNS: Record<(typeof CONTENT_TABLES)[number], string[]> = {
  series: ['id', 'label', 'icon', 'tint', 'position'],
  subjects: ['id', 'name', 'icon', 'tint', 'position'],
  serie_subjects: ['serie_id', 'subject_id', 'position'],
  lessons: ['id', 'subject_id', 'chapter', 'title', 'summary', 'duration_min', 'content'],
  quizzes: ['id', 'subject_id', 'title'],
  questions: ['id', 'quiz_id', 'position', 'prompt', 'options', 'answer_index', 'explanation'],
  tips: ['id', 'title', 'body', 'category'],
};

const val = (v: unknown) => (v !== null && typeof v === 'object' ? JSON.stringify(v) : v);

/** Télécharge le contenu depuis Supabase et remplace la copie locale (progression conservée). */
export async function syncContent(): Promise<void> {
  if (!REMOTE) return;
  try {
    const stmts: Stmt[] = CONTENT_TABLES.map((t) => ({ statement: `DELETE FROM ${t};`, values: [] }));
    for (const t of CONTENT_TABLES) {
      const { data, error } = await supabase.from(t).select('*');
      if (error) throw error;
      const cols = COLUMNS[t];
      for (const row of data ?? []) {
        stmts.push({
          statement: `INSERT INTO ${t} (${cols.join(', ')}) VALUES (${cols.map(() => '?').join(', ')});`,
          values: cols.map((c) => val((row as Record<string, unknown>)[c])),
        });
      }
    }
    stmts.push({ statement: 'INSERT OR REPLACE INTO meta (key, value) VALUES (?, ?);', values: ['content_source', 'remote'] });
    await batch(stmts);
  } catch (e) {
    console.warn('[Supabase] synchronisation impossible, contenu local conservé', e);
  }
}
EOF

cat > supabase/schema.sql <<'EOF'
-- À coller dans Supabase > SQL Editor. Même structure que la base SQLite de l'app.
create table public.series (id text primary key, label text not null, icon text not null, tint text not null, position int not null default 0);
create table public.subjects (id text primary key, name text not null, icon text not null, tint text not null, position int not null default 0);
create table public.serie_subjects (
  serie_id text not null references public.series(id) on delete cascade,
  subject_id text not null references public.subjects(id) on delete cascade,
  position int not null default 0,
  primary key (serie_id, subject_id)
);
create table public.lessons (
  id text primary key, subject_id text not null references public.subjects(id) on delete cascade,
  chapter int not null, title text not null, summary text not null default '',
  duration_min int not null default 10,
  content jsonb not null default '[]'  -- [{"t":"h|p|li|tip","text":"..."}]
);
create table public.quizzes (id text primary key, subject_id text not null references public.subjects(id) on delete cascade, title text not null);
create table public.questions (
  id text primary key, quiz_id text not null references public.quizzes(id) on delete cascade,
  position int not null default 0, prompt text not null,
  options jsonb not null,            -- ["A","B","C","D"]
  answer_index int not null, explanation text not null default ''
);
create table public.tips (id text primary key, title text not null, body text not null, category text not null default '');

-- Lecture publique du contenu
do $$
declare t text;
begin
  foreach t in array array['series','subjects','serie_subjects','lessons','quizzes','questions','tips'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('create policy "lecture publique" on public.%I for select using (true)', t);
  end loop;
end $$;
EOF

# ===========================================================================
# 5. COMPOSANTS PARTAGÉS
# ===========================================================================
cat > src/components/Icon.vue <<'EOF'
<script setup lang="ts">
const PATHS: Record<string, string> = {
  math: 'M18 5H6l6 7-6 7h12',
  physics: 'M10 3v6l-5 9a2 2 0 0 0 2 3h10a2 2 0 0 0 2-3l-5-9V3M8 3h8',
  history: 'M3 21h18M5 21V10M10 21V10M14 21V10M19 21V10M3 10l9-6 9 6',
  french: 'M4 5a2 2 0 0 1 2-2h13v16H6a2 2 0 0 0-2 2z',
  leaf: 'M5 19c0-8 5-13 14-14 0 9-5 14-13 14M5 19l7-7',
  globe: 'M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18zM3 12h18M12 3c3 3.5 3 14.5 0 18M12 3c-3 3.5-3 14.5 0 18',
  chart: 'M4 20V10M10 20V4M16 20v-7M22 20H2',
  idea: 'M9 18h6M10 21h4M12 3a6 6 0 0 0-4 10c1 1 1 2 1 3h6c0-1 0-2 1-3a6 6 0 0 0-4-10z',
  search: 'M21 21l-4.3-4.3M11 18a7 7 0 1 0 0-14 7 7 0 0 0 0 14z',
  home: 'M3 11l9-8 9 8v10H3z',
  course: 'M4 5a2 2 0 0 1 2-2h13v16H6a2 2 0 0 0-2 2z',
  practice: 'M12 20h9M16.5 3.5a2.1 2.1 0 0 1 3 3L7 19l-4 1 1-4z',
  user: 'M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM4 21c0-4 4-6 8-6s8 2 8 6',
  chevron: 'M9 6l6 6-6 6',
  'arrow-left': 'M19 12H5M12 19l-7-7 7-7',
  play: 'M8 5l11 7-11 7z',
  check: 'M5 12l5 5 9-10',
  'circle-check': 'M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18zM8 12l3 3 5-6',
  x: 'M6 6l12 12M18 6L6 18',
  flame: 'M8.5 14.5A2.5 2.5 0 0 0 11 12c0-1.38-.5-2-1-3-1.072-2.143-.224-4.054 2-6 .5 2.5 2 4.9 4 6.5 2 1.6 3 3.5 3 5.5a7 7 0 1 1-14 0c0-1.153.433-2.294 1-3a2.5 2.5 0 0 0 2.5 2.5z',
  clock: 'M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18zM12 7v5l3 2',
  target: 'M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18zM12 16a4 4 0 1 0 0-8 4 4 0 0 0 0 8z',
  trash: 'M3 6h18M8 6V4h8v2M6 6l1 14h10l1-14M10 10v6M14 10v6',
  refresh: 'M21 12a9 9 0 1 1-3-6.7L21 8M21 3v5h-5',
};

withDefaults(defineProps<{ name: string; size?: number }>(), { size: 22 });
</script>

<template>
  <svg :width="size" :height="size" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
    <path :d="PATHS[name]" />
  </svg>
</template>
EOF

cat > src/components/TopBar.vue <<'EOF'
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
EOF

cat > src/components/LessonRow.vue <<'EOF'
<script setup lang="ts">
import { useIonRouter } from '@ionic/vue';
import Icon from './Icon.vue';
import { TINT } from '@/data/ui';
import type { LessonItem } from '@/data/types';

const props = defineProps<{ lesson: LessonItem; showSubject?: boolean }>();
const router = useIonRouter();
const open = () => router.navigate(`/lecon/${props.lesson.id}`, 'forward', 'push');
</script>

<template>
  <button class="row" @click="open">
    <span class="badge" :style="{ background: TINT[lesson.subject_tint].bg, color: TINT[lesson.subject_tint].fg }">
      <Icon :name="lesson.subject_icon" />
    </span>
    <span class="row-text">
      <span class="row-title">{{ lesson.title }}</span>
      <span class="meta">
        {{ showSubject ? lesson.subject_name + ' · ' : '' }}Chapitre {{ lesson.chapter }} · {{ lesson.duration_min }} min
      </span>
    </span>
    <span v-if="lesson.done" class="chip"><Icon name="check" :size="12" /> Terminé</span>
    <span v-else-if="lesson.progress > 0" class="chip sky">{{ lesson.progress }} %</span>
    <Icon v-else name="chevron" class="chev" />
  </button>
</template>
EOF

cat > src/services/ui.ts <<'EOF'
import { alertController, toastController } from '@ionic/vue';

export async function toast(message: string): Promise<void> {
  const t = await toastController.create({ message, duration: 1800, position: 'top' });
  await t.present();
}

export async function confirmAction(header: string, message: string, confirmText: string): Promise<boolean> {
  const a = await alertController.create({
    header,
    message,
    buttons: [{ text: 'Annuler', role: 'cancel' }, { text: confirmText, role: 'confirm' }],
  });
  await a.present();
  const { role } = await a.onDidDismiss();
  return role === 'confirm';
}
EOF

# ===========================================================================
# 6. ENTRÉE, ROUTEUR, THÈME
# ===========================================================================
cat > src/main.ts <<'EOF'
import { createApp } from 'vue';
import App from './App.vue';
import router from './router';
import { IonicVue } from '@ionic/vue';

import '@ionic/vue/css/core.css';
import '@ionic/vue/css/normalize.css';
import '@ionic/vue/css/structure.css';
import '@ionic/vue/css/typography.css';

import '@fontsource-variable/plus-jakarta-sans';
import './theme/variables.css';
import './theme/app.css';

import { initDb } from './services/db';
import { syncContent } from './services/sync';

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
    await withTimeout(initDb(), 10000);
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
EOF

cat > src/router/index.ts <<'EOF'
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
EOF

# ===========================================================================
# 7. PARCOURS D'ACCUEIL (4 étapes) — remplace Bienvenue + Série
# ===========================================================================
cat > src/views/OnboardingPage.vue <<'EOF'
<template>
  <ion-page>
    <ion-content :fullscreen="true">
      <div class="page ob">
        <header v-if="step > 0" class="bar">
          <button class="icon-btn" aria-label="Retour" @click="prev"><Icon name="arrow-left" /></button>
          <Steps :current="step" :total="3" />
          <span class="pct">{{ step }} / 3</span>
        </header>

        <Transition :name="dir" mode="out-in">
          <section :key="step" class="stage">
            <template v-if="step === 0">
              <div class="hero">
                <AppLogo :size="88" />
                <h1 class="title big">Bienvenue sur Cap Lycée</h1>
                <p class="lead">Ton espace pour préparer le bac à ton rythme, même sans connexion.</p>
              </div>
              <ul class="feats">
                <li v-for="f in FEATS" :key="f.title">
                  <span class="badge" :style="{ background: TINT[f.tint].bg, color: TINT[f.tint].fg }"><Icon :name="f.icon" /></span>
                  <span><strong>{{ f.title }}</strong><span class="meta">{{ f.text }}</span></span>
                </li>
              </ul>
            </template>

            <template v-else-if="step === 1">
              <div>
                <h1 class="title">Comment t’appelles-tu ?</h1>
                <p class="lead">Ton prénom s’affichera sur ton accueil. Tu pourras le modifier plus tard.</p>
              </div>
              <div class="group">
                <label class="lbl" for="prenom">Ton prénom</label>
                <input
                  id="prenom" ref="prenomInput" v-model="prenom" class="field" type="text"
                  autocomplete="given-name" maxlength="30" placeholder="Ex. Léa"
                  :aria-invalid="prenom.length > 0 && !validPrenom" @keydown.enter.prevent="next"
                />
                <p v-if="prenom.length > 0 && !validPrenom" class="error" role="alert">Entre au moins 2 lettres.</p>
              </div>
            </template>

            <template v-else-if="step === 2">
              <div>
                <h1 class="title">Quelle est ta série, {{ prenom.trim() }} ?</h1>
                <p class="lead">Tu ne verras que les matières de ta série.</p>
              </div>
              <div class="list" role="radiogroup" aria-label="Série du baccalauréat">
                <button
                  v-for="s in series" :key="s.id" class="opt" :class="{ sel: serie === s.id }"
                  role="radio" :aria-checked="serie === s.id" @click="serie = s.id"
                >
                  <span class="badge" :style="{ background: TINT[s.tint].bg, color: TINT[s.tint].fg }"><Icon :name="s.icon" /></span>
                  <span class="opt-text">
                    <span class="opt-title">{{ s.label }}</span>
                    <span class="chips"><span v-for="m in s.subjects" :key="m" class="chip plain">{{ m }}</span></span>
                  </span>
                  <span class="radio" :class="{ on: serie === s.id }"><Icon v-if="serie === s.id" name="check" :size="16" /></span>
                </button>
              </div>
            </template>

            <template v-else>
              <div>
                <h1 class="title">Ton objectif quotidien</h1>
                <p class="lead">Combien de temps veux-tu réviser chaque jour ? Tu pourras le changer dans ton profil.</p>
              </div>
              <div class="list" role="radiogroup" aria-label="Objectif quotidien">
                <button
                  v-for="g in GOALS" :key="g.min" class="opt goal" :class="{ sel: goal === g.min }"
                  role="radio" :aria-checked="goal === g.min" @click="goal = g.min"
                >
                  <span class="opt-text">
                    <span class="opt-title">{{ g.min }} minutes par jour</span>
                    <span class="meta">{{ g.label }}</span>
                  </span>
                  <span class="radio" :class="{ on: goal === g.min }"><Icon v-if="goal === g.min" name="check" :size="16" /></span>
                </button>
              </div>
            </template>
          </section>
        </Transition>

        <button class="cta" :disabled="!canNext || saving" @click="next">{{ LABELS[step] }}</button>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import { computed, nextTick, onMounted, ref, watch } from 'vue';
import { IonPage, IonContent, useIonRouter } from '@ionic/vue';
import AppLogo from '@/components/AppLogo.vue';
import Icon from '@/components/Icon.vue';
import Steps from '@/components/Steps.vue';
import { GOALS, TINT } from '@/data/ui';
import type { SerieItem, Tint } from '@/data/types';
import { listSeries, updateProfile } from '@/services/repo';
import { toast } from '@/services/ui';

const FEATS: { icon: string; tint: Tint; title: string; text: string }[] = [
  { icon: 'course', tint: 'sky', title: 'Des cours pour ta série', text: 'Seulement les matières de ton bac.' },
  { icon: 'practice', tint: 'violet', title: 'Quiz et astuces', text: 'Pour t’entraîner et mieux réviser.' },
  { icon: 'target', tint: 'green', title: 'Un suivi clair', text: 'Ta progression et ta série de jours.' },
];
const LABELS = ['Commencer', 'Continuer', 'Continuer', 'C’est parti'];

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

onMounted(async () => { series.value = await listSeries(); });

watch(step, async (s) => {
  if (s === 1) { await nextTick(); setTimeout(() => prenomInput.value?.focus(), 250); }
});

function prev() { dir.value = 'back'; step.value--; }

async function next() {
  if (!canNext.value || saving.value) return;
  dir.value = 'fwd';
  if (step.value < 3) { step.value++; return; }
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
.bar { display: flex; align-items: center; gap: 12px; }
.stage { flex: 1; display: flex; flex-direction: column; gap: 20px; }
.hero { display: flex; flex-direction: column; gap: 10px; margin-top: 24px; }
.title.big { margin-top: 12px; font-size: 28px; }
.feats { list-style: none; margin: 8px 0 0; padding: 0; display: flex; flex-direction: column; gap: 16px; }
.feats li { display: flex; align-items: center; gap: 14px; }
.feats strong { display: block; font-size: 15px; }
.group { display: flex; flex-direction: column; gap: 8px; }
.lbl { font-size: 14px; font-weight: 600; }
.error { margin: 0; font-size: 13px; color: #b3261e; }
.list { display: flex; flex-direction: column; gap: 12px; }
.opt.goal { padding: 18px 16px; }

.fwd-enter-active, .fwd-leave-active, .back-enter-active, .back-leave-active { transition: opacity 0.18s ease, transform 0.18s ease; }
.fwd-enter-from, .back-leave-to { opacity: 0; transform: translateX(18px); }
.fwd-leave-to, .back-enter-from { opacity: 0; transform: translateX(-18px); }
</style>
EOF

# ===========================================================================
# 8. ONGLETS : conteneur + Accueil, Cours, Pratique, Profil
# ===========================================================================
cat > src/views/TabsPage.vue <<'EOF'
<template>
  <ion-tabs>
    <ion-router-outlet />
    <ion-tab-bar slot="bottom">
      <ion-tab-button v-for="t in TABS" :key="t.tab" :tab="t.tab" :href="t.href">
        <Icon :name="t.icon" />
        <ion-label>{{ t.label }}</ion-label>
      </ion-tab-button>
    </ion-tab-bar>
  </ion-tabs>
</template>

<script setup lang="ts">
import { IonTabs, IonTabBar, IonTabButton, IonLabel, IonRouterOutlet } from '@ionic/vue';
import Icon from '@/components/Icon.vue';

const TABS = [
  { tab: 'home', href: '/tabs/home', icon: 'home', label: 'Accueil' },
  { tab: 'cours', href: '/tabs/cours', icon: 'course', label: 'Cours' },
  { tab: 'pratique', href: '/tabs/pratique', icon: 'practice', label: 'Pratique' },
  { tab: 'profil', href: '/tabs/profil', icon: 'user', label: 'Profil' },
];
</script>
EOF

cat > src/views/HomeTab.vue <<'EOF'
<template>
  <ion-page>
    <ion-content :fullscreen="true">
      <div class="page">
        <header class="top">
          <div>
            <div class="eyebrow">{{ today }}</div>
            <h1 class="title">Bonjour, {{ profile?.prenom }}</h1>
          </div>
          <div class="streak" :class="{ off: streak === 0 }" :aria-label="`Série de ${streak} jours`">
            <Icon name="flame" :size="18" /> {{ streak }} j
          </div>
        </header>

        <form class="search" role="search" @submit.prevent="search">
          <Icon name="search" />
          <input v-model="q" type="search" placeholder="Rechercher une leçon ou une notion" aria-label="Rechercher une leçon" />
        </form>

        <section v-if="resume" class="card">
          <button class="resume-row" @click="openLesson(resume.id)">
            <span class="badge main"><Icon :name="resume.subject_icon" /></span>
            <span class="resume-text">
              <span class="label">{{ resume.progress > 0 ? 'REPRENDRE' : 'COMMENCER' }}</span>
              <span class="resume-title">{{ resume.title }}</span>
              <span class="meta">{{ resume.subject_name }} · Chapitre {{ resume.chapter }}</span>
            </span>
            <span class="play"><Icon name="play" /></span>
          </button>
          <div class="progress-row">
            <div class="track"><div class="fill" :style="{ width: resume.progress + '%' }"></div></div>
            <span class="pct">{{ resume.progress }} %</span>
          </div>
        </section>
        <section v-else-if="profile" class="card">
          <div class="sec">Bravo, tu as terminé toutes les leçons !</div>
          <span class="meta">Entraîne-toi avec les quiz de l’onglet Pratique.</span>
        </section>

        <section class="card">
          <div class="card-head">
            <h2 class="sec">Temps d’étude</h2>
            <span class="chip" :class="{ sky: today_min < (profile?.daily_goal ?? 30) }">
              Aujourd’hui {{ today_min }} / {{ profile?.daily_goal }} min
            </span>
          </div>
          <div class="bars">
            <div v-for="d in week" :key="d.day" class="bar-col">
              <div class="bar" :class="{ today: d.today }" :style="{ height: barHeight(d.minutes) + 'px' }"></div>
              <span class="bar-label" :class="{ today: d.today }">{{ d.label }}</span>
            </div>
          </div>
          <span v-if="!hasActivity" class="meta">Termine une leçon ou un quiz pour lancer ta série.</span>
        </section>

        <section>
          <div class="card-head">
            <h2 class="sec">Mes matières</h2>
            <span v-if="profile?.serie_id" class="chip sky">Série {{ profile.serie_id }}</span>
          </div>
          <button v-for="s in subjects" :key="s.id" class="row" @click="openSubject(s.id)">
            <span class="badge" :style="{ background: TINT[s.tint].bg, color: TINT[s.tint].fg }"><Icon :name="s.icon" /></span>
            <span class="row-text">
              <span class="row-title">{{ s.name }}</span>
              <span class="meta">{{ s.lessons_total }} leçons · {{ s.lessons_done }} terminées</span>
            </span>
            <Icon name="chevron" class="chev" />
          </button>
        </section>

        <section v-if="dailyTip" class="card tip">
          <div class="label">ASTUCE DU JOUR</div>
          <div class="tip-title">{{ dailyTip.title }}</div>
          <p class="tip-body">{{ dailyTip.body }}</p>
          <button class="more" @click="router.navigate('/tabs/pratique', 'root', 'push')">Voir toutes les astuces</button>
        </section>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import { computed, ref } from 'vue';
import { IonPage, IonContent, onIonViewWillEnter, useIonRouter } from '@ionic/vue';
import Icon from '@/components/Icon.vue';
import { TINT } from '@/data/ui';
import type { DayStat, LessonItem, Profile, SubjectItem, Tip } from '@/data/types';
import { getProfile, listTips, resumeLesson, streakDays, studyWeek, subjectsForSerie, todayMinutes } from '@/services/repo';

const router = useIonRouter();
const profile = ref<Profile | null>(null);
const subjects = ref<SubjectItem[]>([]);
const resume = ref<LessonItem | null>(null);
const week = ref<DayStat[]>([]);
const streak = ref(0);
const today_min = ref(0);
const dailyTip = ref<Tip | null>(null);
const q = ref('');

const today = computed(() => new Date().toLocaleDateString('fr-FR', { weekday: 'long', day: 'numeric', month: 'long' }));
const hasActivity = computed(() => week.value.some((d) => d.minutes > 0));
const maxMin = computed(() => Math.max(profile.value?.daily_goal ?? 30, ...week.value.map((d) => d.minutes)));
const barHeight = (m: number) => Math.max(6, Math.round((m / maxMin.value) * 60));

onIonViewWillEnter(async () => {
  const p = await getProfile();
  profile.value = p;
  if (!p.serie_id) return;
  [subjects.value, resume.value, week.value, streak.value, today_min.value] = await Promise.all([
    subjectsForSerie(p.serie_id), resumeLesson(p.serie_id), studyWeek(), streakDays(), todayMinutes(),
  ]);
  const tips = await listTips();
  const dayIndex = Math.floor(Date.now() / 86400000);
  dailyTip.value = tips.length ? tips[dayIndex % tips.length] : null;
});

const openLesson = (id: string) => router.navigate(`/lecon/${id}`, 'forward', 'push');
const openSubject = (id: string) => router.navigate(`/matiere/${id}`, 'forward', 'push');
function search() {
  const term = q.value.trim();
  router.navigate(term ? `/tabs/cours?q=${encodeURIComponent(term)}` : '/tabs/cours', 'root', 'push');
}
</script>

<style scoped>
.top { display: flex; justify-content: space-between; align-items: center; gap: 12px; }
.streak { display: flex; align-items: center; gap: 4px; height: 36px; padding: 0 12px; border-radius: 18px; background: #fff3e6; color: #b45309; font-size: 14px; font-weight: 700; }
.streak.off { background: #eef3fa; color: var(--c-muted); }

.resume-row { display: flex; align-items: center; gap: 14px; width: 100%; text-align: left; }
.badge.main { width: 48px; height: 48px; background: var(--c-sky); color: #fff; }
.resume-text { flex: 1; min-width: 0; display: flex; flex-direction: column; }
.label { font-size: 12px; font-weight: 600; letter-spacing: 0.4px; color: var(--c-sky); }
.resume-title { margin-top: 1px; font-size: 16px; font-weight: 700; }
.play { width: 44px; height: 44px; border-radius: 22px; background: var(--c-violet); color: #fff; display: flex; align-items: center; justify-content: center; flex: none; }
.progress-row { display: flex; align-items: center; gap: 10px; }

.bars { display: flex; gap: 10px; align-items: flex-end; height: 78px; }
.bar-col { flex: 1; display: flex; flex-direction: column; align-items: center; justify-content: flex-end; gap: 6px; }
.bar { width: 100%; border-radius: 6px; background: var(--c-bar); }
.bar.today { background: var(--c-violet); }
.bar-label { font-size: 11px; font-weight: 500; color: var(--c-muted); }
.bar-label.today { font-weight: 600; color: var(--c-ink); }

.tip { background: var(--c-ink); color: #fff; border-color: var(--c-ink); gap: 6px; }
.tip .label { color: #ffd166; }
.tip-title { font-size: 16px; font-weight: 700; }
.tip-body { margin: 0; font-size: 14px; line-height: 1.5; color: #d6e0f0; }
.more { align-self: flex-start; min-height: 44px; font-size: 14px; font-weight: 600; color: #8ec5f0; }
</style>
EOF

cat > src/views/CoursTab.vue <<'EOF'
<template>
  <ion-page>
    <ion-content :fullscreen="true">
      <div class="page">
        <header>
          <div class="eyebrow">Série {{ serie }}</div>
          <h1 class="title">Cours</h1>
        </header>

        <label class="search">
          <Icon name="search" />
          <input v-model="search" type="search" placeholder="Rechercher une leçon" aria-label="Rechercher une leçon" />
        </label>

        <div class="filters" role="group" aria-label="Filtrer par matière">
          <button class="pill" :class="{ on: subject === null }" @click="subject = null">Toutes</button>
          <button v-for="s in subjects" :key="s.id" class="pill" :class="{ on: subject === s.id }" @click="subject = s.id">{{ s.name }}</button>
        </div>

        <div v-if="filtered.length">
          <LessonRow v-for="l in filtered" :key="l.id" :lesson="l" show-subject />
        </div>
        <p v-else class="empty">Aucune leçon ne correspond à ta recherche.</p>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import { computed, ref } from 'vue';
import { useRoute } from 'vue-router';
import { IonPage, IonContent, onIonViewWillEnter } from '@ionic/vue';
import Icon from '@/components/Icon.vue';
import LessonRow from '@/components/LessonRow.vue';
import type { LessonItem, SubjectItem } from '@/data/types';
import { getProfile, lessonsForSerie, subjectsForSerie } from '@/services/repo';

const route = useRoute();
const serie = ref('');
const subjects = ref<SubjectItem[]>([]);
const lessons = ref<LessonItem[]>([]);
const subject = ref<string | null>(null);
const search = ref('');

const norm = (s: string) => s.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase();

const filtered = computed(() => {
  const term = norm(search.value.trim());
  return lessons.value.filter(
    (l) => (!subject.value || l.subject_id === subject.value) &&
      (!term || norm(`${l.title} ${l.summary} ${l.subject_name}`).includes(term)),
  );
});

onIonViewWillEnter(async () => {
  const p = await getProfile();
  if (!p.serie_id) return;
  serie.value = p.serie_id;
  [subjects.value, lessons.value] = await Promise.all([subjectsForSerie(p.serie_id), lessonsForSerie(p.serie_id)]);
  if (subject.value && !subjects.value.some((s) => s.id === subject.value)) subject.value = null;
  search.value = typeof route.query.q === 'string' ? route.query.q : '';
});
</script>

<style scoped>
.filters { display: flex; gap: 8px; overflow-x: auto; margin: 0 -20px; padding: 0 20px 4px; scrollbar-width: none; }
.filters::-webkit-scrollbar { display: none; }
.pill { flex: none; height: 40px; padding: 0 14px; border-radius: 20px; background: #fff; border: 1px solid var(--c-border); font-size: 14px; font-weight: 600; color: var(--c-muted); white-space: nowrap; }
.pill.on { background: var(--c-sky); border-color: var(--c-sky); color: #fff; }
</style>
EOF

cat > src/views/PratiqueTab.vue <<'EOF'
<template>
  <ion-page>
    <ion-content :fullscreen="true">
      <div class="page">
        <header>
          <div class="eyebrow">Série {{ serie }}</div>
          <h1 class="title">Pratique</h1>
        </header>

        <div class="seg-ctl" role="tablist" aria-label="Pratique">
          <button role="tab" :aria-selected="tab === 'quiz'" :class="{ on: tab === 'quiz' }" @click="tab = 'quiz'">Quiz</button>
          <button role="tab" :aria-selected="tab === 'tips'" :class="{ on: tab === 'tips' }" @click="tab = 'tips'">Astuces</button>
        </div>

        <div v-if="tab === 'quiz'">
          <button v-for="z in quizzes" :key="z.id" class="row" @click="router.navigate(`/quiz/${z.id}`, 'forward', 'push')">
            <span class="badge" :style="{ background: TINT[z.subject_tint].bg, color: TINT[z.subject_tint].fg }"><Icon :name="z.subject_icon" /></span>
            <span class="row-text">
              <span class="row-title">{{ z.subject_name }} · {{ z.title }}</span>
              <span class="meta">
                {{ z.questions_count }} questions<template v-if="z.best_score !== null"> · Meilleur score : {{ z.best_score }}/{{ z.questions_count }}</template>
              </span>
            </span>
            <Icon name="chevron" class="chev" />
          </button>
          <p v-if="!quizzes.length" class="empty">Aucun quiz pour le moment.</p>
        </div>

        <div v-else class="tips">
          <article v-for="t in tips" :key="t.id" class="card">
            <div class="card-head">
              <h2 class="sec">{{ t.title }}</h2>
              <span class="chip violet">{{ t.category }}</span>
            </div>
            <p class="body">{{ t.body }}</p>
          </article>
        </div>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import { ref } from 'vue';
import { IonPage, IonContent, onIonViewWillEnter, useIonRouter } from '@ionic/vue';
import Icon from '@/components/Icon.vue';
import { TINT } from '@/data/ui';
import type { QuizItem, Tip } from '@/data/types';
import { getProfile, listTips, quizzesForSerie } from '@/services/repo';

const router = useIonRouter();
const tab = ref<'quiz' | 'tips'>('quiz');
const serie = ref('');
const quizzes = ref<QuizItem[]>([]);
const tips = ref<Tip[]>([]);

onIonViewWillEnter(async () => {
  const p = await getProfile();
  if (!p.serie_id) return;
  serie.value = p.serie_id;
  [quizzes.value, tips.value] = await Promise.all([quizzesForSerie(p.serie_id), listTips()]);
});
</script>

<style scoped>
.tips { display: flex; flex-direction: column; gap: 12px; }
.body { margin: 0; font-size: 14px; line-height: 1.55; color: var(--c-muted); }
</style>
EOF

cat > src/views/ProfilTab.vue <<'EOF'
<template>
  <ion-page>
    <ion-content :fullscreen="true">
      <div class="page">
        <header class="head">
          <div class="avatar" aria-hidden="true">{{ initial }}</div>
          <div>
            <h1 class="title">{{ profile?.prenom }}</h1>
            <span v-if="profile?.serie_id" class="chip sky">Série {{ profile.serie_id }}</span>
          </div>
        </header>

        <section class="stats">
          <div class="stat"><Icon name="circle-check" :size="20" /><strong>{{ stats.lessons_done }}</strong><span class="meta">leçons terminées</span></div>
          <div class="stat"><Icon name="practice" :size="20" /><strong>{{ stats.quizzes_taken }}</strong><span class="meta">quiz passés</span></div>
          <div class="stat"><Icon name="clock" :size="20" /><strong>{{ duration }}</strong><span class="meta">d’étude</span></div>
        </section>

        <section class="card">
          <h2 class="sec">Mon prénom</h2>
          <form class="inline" @submit.prevent="savePrenom">
            <input v-model="prenom" class="field" type="text" maxlength="30" autocomplete="given-name" aria-label="Prénom" />
            <button class="cta small" type="submit" :disabled="!prenomChanged">Enregistrer</button>
          </form>
        </section>

        <section class="card">
          <h2 class="sec">Ma série</h2>
          <div class="list" role="radiogroup" aria-label="Série du baccalauréat">
            <button v-for="s in series" :key="s.id" class="opt compact" :class="{ sel: profile?.serie_id === s.id }" role="radio" :aria-checked="profile?.serie_id === s.id" @click="changeSerie(s.id)">
              <span class="opt-text">
                <span class="opt-title">{{ s.label }}</span>
                <span class="meta">{{ s.subjects.join(' · ') }}</span>
              </span>
              <span class="radio" :class="{ on: profile?.serie_id === s.id }"><Icon v-if="profile?.serie_id === s.id" name="check" :size="16" /></span>
            </button>
          </div>
        </section>

        <section class="card">
          <h2 class="sec">Objectif quotidien</h2>
          <div class="seg-ctl" role="radiogroup" aria-label="Objectif quotidien">
            <button v-for="g in GOALS" :key="g.min" role="radio" :aria-checked="profile?.daily_goal === g.min" :class="{ on: profile?.daily_goal === g.min }" @click="changeGoal(g.min)">{{ g.min }} min</button>
          </div>
        </section>

        <section class="card">
          <h2 class="sec">Données de l’application</h2>
          <p class="note">Tes données sont stockées sur ton téléphone. Réinitialiser efface ton profil et ta progression.</p>
          <button class="cta danger" @click="reset"><Icon name="trash" :size="18" /> Réinitialiser l’application</button>
        </section>

        <p class="version">Cap Lycée · version 1.0</p>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import { computed, ref } from 'vue';
import { IonPage, IonContent, onIonViewWillEnter, useIonRouter } from '@ionic/vue';
import Icon from '@/components/Icon.vue';
import { GOALS } from '@/data/ui';
import type { Profile, SerieItem, Stats } from '@/data/types';
import { getProfile, getStats, listSeries, resetAll, updateProfile } from '@/services/repo';
import { confirmAction, toast } from '@/services/ui';

const router = useIonRouter();
const profile = ref<Profile | null>(null);
const series = ref<SerieItem[]>([]);
const stats = ref<Stats>({ lessons_done: 0, quizzes_taken: 0, minutes: 0 });
const prenom = ref('');

const initial = computed(() => (profile.value?.prenom ?? '?').charAt(0).toUpperCase());
const prenomChanged = computed(() => prenom.value.trim().length >= 2 && prenom.value.trim() !== profile.value?.prenom);
const duration = computed(() => {
  const m = stats.value.minutes;
  return m >= 60 ? `${Math.floor(m / 60)} h ${String(m % 60).padStart(2, '0')}` : `${m} min`;
});

async function load() {
  profile.value = await getProfile();
  prenom.value = profile.value.prenom ?? '';
  [series.value, stats.value] = await Promise.all([listSeries(), getStats()]);
}
onIonViewWillEnter(load);

async function savePrenom() {
  if (!prenomChanged.value) return;
  await updateProfile({ prenom: prenom.value });
  await load();
  void toast('Prénom mis à jour');
}

async function changeSerie(id: string) {
  if (profile.value?.serie_id === id) return;
  await updateProfile({ serie_id: id });
  await load();
  void toast('Matières mises à jour pour la série ' + id);
}

async function changeGoal(min: number) {
  await updateProfile({ daily_goal: min });
  await load();
}

async function reset() {
  const ok = await confirmAction('Tout réinitialiser ?', 'Ton prénom, ta série et ta progression seront effacés. Cette action est définitive.', 'Réinitialiser');
  if (!ok) return;
  await resetAll();
  router.navigate('/bienvenue', 'root', 'replace');
}
</script>

<style scoped>
.head { display: flex; align-items: center; gap: 16px; }
.avatar { width: 64px; height: 64px; border-radius: 32px; background: var(--c-violet); color: #fff; display: flex; align-items: center; justify-content: center; font-size: 26px; font-weight: 700; }
.head .title { margin: 0 0 4px; }

.stats { display: grid; grid-template-columns: repeat(3, 1fr); gap: 10px; }
.stat { display: flex; flex-direction: column; align-items: flex-start; gap: 2px; padding: 14px 12px; background: #fff; border: 1px solid var(--c-border); border-radius: 14px; color: var(--c-sky); }
.stat strong { font-size: 20px; color: var(--c-ink); margin-top: 4px; }
.stat .meta { margin: 0; }

.inline { display: flex; gap: 10px; }
.cta.small { width: auto; flex: none; padding: 0 16px; font-size: 14px; }
.list { display: flex; flex-direction: column; gap: 10px; }
.opt.compact { padding: 12px 14px; }
.opt.compact .opt-text { gap: 2px; }
.note { margin: 0; font-size: 14px; line-height: 1.5; color: var(--c-muted); }
.cta.danger { display: flex; align-items: center; justify-content: center; gap: 8px; }
.version { margin: 0; text-align: center; font-size: 12px; color: var(--c-muted); }
</style>
EOF

# ===========================================================================
# 9. PAGES DÉTAIL : matière, leçon, quiz
# ===========================================================================
cat > src/views/SubjectPage.vue <<'EOF'
<template>
  <ion-page>
    <ion-content :fullscreen="true">
      <div class="page">
        <TopBar title="Matière" />

        <template v-if="subject">
          <header class="intro">
            <span class="badge big" :style="{ background: TINT[subject.tint].bg, color: TINT[subject.tint].fg }"><Icon :name="subject.icon" :size="28" /></span>
            <div>
              <h1 class="title">{{ subject.name }}</h1>
              <span class="meta">{{ subject.lessons_done }} / {{ subject.lessons_total }} leçons terminées</span>
            </div>
          </header>
          <div class="progress-row">
            <div class="track"><div class="fill green" :style="{ width: percent + '%' }"></div></div>
            <span class="pct">{{ percent }} %</span>
          </div>

          <section>
            <h2 class="sec">Leçons</h2>
            <LessonRow v-for="l in lessons" :key="l.id" :lesson="l" />
          </section>

          <section v-if="quiz" class="card">
            <div class="card-head"><h2 class="sec">Quiz</h2><span class="chip violet">{{ quiz.questions_count }} questions</span></div>
            <span class="meta">{{ quiz.title }}<template v-if="quiz.best_score !== null"> · Meilleur score : {{ quiz.best_score }}/{{ quiz.questions_count }}</template></span>
            <button class="cta" @click="router.navigate(`/quiz/${quiz.id}`, 'forward', 'push')">Commencer le quiz</button>
          </section>
        </template>
        <p v-else-if="loaded" class="empty">Matière introuvable.</p>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import { computed, ref } from 'vue';
import { useRoute } from 'vue-router';
import { IonPage, IonContent, onIonViewWillEnter, useIonRouter } from '@ionic/vue';
import Icon from '@/components/Icon.vue';
import LessonRow from '@/components/LessonRow.vue';
import TopBar from '@/components/TopBar.vue';
import { TINT } from '@/data/ui';
import type { LessonItem, QuizItem, SubjectItem } from '@/data/types';
import { lessonsBySubject, quizForSubject, subjectById } from '@/services/repo';

const route = useRoute();
const router = useIonRouter();
const subject = ref<SubjectItem | null>(null);
const lessons = ref<LessonItem[]>([]);
const quiz = ref<QuizItem | null>(null);
const loaded = ref(false);

const percent = computed(() => (subject.value && subject.value.lessons_total ? Math.round((subject.value.lessons_done / subject.value.lessons_total) * 100) : 0));

onIonViewWillEnter(async () => {
  const id = String(route.params.id);
  [subject.value, lessons.value, quiz.value] = await Promise.all([subjectById(id), lessonsBySubject(id), quizForSubject(id)]);
  loaded.value = true;
});
</script>

<style scoped>
.intro { display: flex; align-items: center; gap: 16px; }
.badge.big { width: 56px; height: 56px; border-radius: 16px; }
.progress-row { display: flex; align-items: center; gap: 10px; }
</style>
EOF

cat > src/views/LessonPage.vue <<'EOF'
<template>
  <ion-page>
    <ion-content ref="content" :fullscreen="true" :scroll-events="true" @ionScroll="onScroll">
      <div class="page">
        <TopBar :title="lesson?.subject_name" />

        <template v-if="lesson">
          <header>
            <div class="eyebrow">Chapitre {{ lesson.chapter }} · {{ lesson.duration_min }} min</div>
            <h1 class="title">{{ lesson.title }}</h1>
            <div class="progress-row">
              <div class="track"><div class="fill" :class="{ green: done }" :style="{ width: progress + '%' }"></div></div>
              <span class="pct">{{ progress }} %</span>
            </div>
          </header>

          <article class="body">
            <template v-for="(g, i) in groups" :key="i">
              <h2 v-if="g.k === 'h'" class="sec h">{{ g.text }}</h2>
              <p v-else-if="g.k === 'p'">{{ g.text }}</p>
              <aside v-else-if="g.k === 'tip'" class="callout"><Icon name="idea" :size="18" /><span>{{ g.text }}</span></aside>
              <ul v-else><li v-for="(it, j) in g.items" :key="j">{{ it }}</li></ul>
            </template>
          </article>

          <div class="actions">
            <button v-if="!done" class="cta" @click="finish">Marquer comme terminée</button>
            <template v-else>
              <p class="done-msg"><Icon name="circle-check" :size="20" /> Leçon terminée, bravo !</p>
              <button class="cta" @click="toQuiz">Faire le quiz de la matière</button>
            </template>
          </div>
        </template>
        <p v-else-if="loaded" class="empty">Leçon introuvable.</p>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import { computed, ref } from 'vue';
import { useRoute } from 'vue-router';
import { IonPage, IonContent, onIonViewWillEnter, onIonViewWillLeave, useIonRouter } from '@ionic/vue';
import Icon from '@/components/Icon.vue';
import TopBar from '@/components/TopBar.vue';
import type { LessonFull } from '@/data/types';
import { lessonById, logStudy, quizForSubject, saveProgress } from '@/services/repo';
import { toast } from '@/services/ui';

type Group = { k: 'h' | 'p' | 'tip'; text: string } | { k: 'ul'; items: string[] };

const route = useRoute();
const router = useIonRouter();
const content = ref<InstanceType<typeof IonContent> | null>(null);
const lesson = ref<LessonFull | null>(null);
const loaded = ref(false);
const progress = ref(0);
const done = ref(false);
let scrollEl: HTMLElement | null = null;

const groups = computed<Group[]>(() => {
  const out: Group[] = [];
  for (const b of lesson.value?.content ?? []) {
    if (b.t === 'li') {
      const last = out[out.length - 1];
      if (last && last.k === 'ul') last.items.push(b.text);
      else out.push({ k: 'ul', items: [b.text] });
    } else out.push({ k: b.t, text: b.text });
  }
  return out;
});

onIonViewWillEnter(async () => {
  lesson.value = await lessonById(String(route.params.id));
  loaded.value = true;
  if (!lesson.value) return;
  done.value = lesson.value.done;
  progress.value = Math.max(lesson.value.progress, 10);
  scrollEl = (await content.value?.$el.getScrollElement()) ?? null;
});

onIonViewWillLeave(save);

function onScroll(ev: CustomEvent) {
  if (!scrollEl || done.value) return;
  const max = scrollEl.scrollHeight - scrollEl.clientHeight;
  const pct = max <= 0 ? 90 : Math.round((ev.detail.scrollTop / max) * 90);
  progress.value = Math.max(progress.value, Math.min(90, pct));
}

async function save() {
  if (lesson.value && !done.value) await saveProgress(lesson.value.id, progress.value);
}

async function finish() {
  if (!lesson.value) return;
  await saveProgress(lesson.value.id, 100, true);
  await logStudy(lesson.value.duration_min);
  done.value = true;
  progress.value = 100;
  void toast(`+${lesson.value.duration_min} min d’étude ajoutées`);
}

async function toQuiz() {
  if (!lesson.value) return;
  const quiz = await quizForSubject(lesson.value.subject_id);
  if (quiz) router.navigate(`/quiz/${quiz.id}`, 'forward', 'push');
  else void toast('Pas encore de quiz pour cette matière');
}
</script>

<style scoped>
.progress-row { display: flex; align-items: center; gap: 10px; margin-top: 12px; }
.body { display: flex; flex-direction: column; gap: 12px; font-size: 16px; line-height: 1.65; }
.body p { margin: 0; }
.body ul { margin: 0; padding-left: 22px; display: flex; flex-direction: column; gap: 6px; }
.sec.h { margin-top: 8px; font-size: 18px; }
.callout { display: flex; gap: 10px; padding: 14px; border-radius: 12px; background: var(--c-violet-tint); color: #3b2a8f; font-size: 15px; line-height: 1.5; }
.callout :deep(svg) { flex: none; margin-top: 2px; }
.actions { display: flex; flex-direction: column; gap: 12px; margin-top: 8px; }
.done-msg { display: flex; align-items: center; gap: 8px; margin: 0; font-weight: 600; color: var(--c-green); }
</style>
EOF

cat > src/views/QuizPage.vue <<'EOF'
<template>
  <ion-page>
    <ion-content :fullscreen="true">
      <div class="page">
        <TopBar :title="quiz ? quiz.subject_name + ' · ' + quiz.title : ''" fallback="/tabs/pratique" />

        <template v-if="quiz && !finished">
          <div class="progress-row">
            <div class="track"><div class="fill" :style="{ width: (index / total) * 100 + '%' }"></div></div>
            <span class="pct">{{ index + 1 }} / {{ total }}</span>
          </div>

          <h1 class="q">{{ current.prompt }}</h1>

          <div class="list" role="radiogroup" :aria-label="current.prompt">
            <button
              v-for="(o, i) in current.options" :key="i" class="opt"
              :class="{ sel: !validated && selected === i, ok: validated && i === current.answer_index, ko: validated && selected === i && i !== current.answer_index }"
              role="radio" :aria-checked="selected === i" :disabled="validated" @click="selected = i"
            >
              <span class="opt-text"><span class="opt-title o">{{ o }}</span></span>
              <span v-if="validated && i === current.answer_index" class="mark ok"><Icon name="check" :size="16" /></span>
              <span v-else-if="validated && selected === i" class="mark ko"><Icon name="x" :size="16" /></span>
              <span v-else class="radio" :class="{ on: selected === i }"><Icon v-if="selected === i" name="check" :size="16" /></span>
            </button>
          </div>

          <p v-if="validated" class="explain" role="status">
            <strong>{{ selected === current.answer_index ? 'Bonne réponse !' : 'Pas tout à fait.' }}</strong> {{ current.explanation }}
          </p>

          <button v-if="!validated" class="cta bottom" :disabled="selected === null" @click="validate">Valider</button>
          <button v-else class="cta bottom" @click="next">{{ index + 1 < total ? 'Question suivante' : 'Voir mon résultat' }}</button>
        </template>

        <section v-else-if="quiz && finished" class="result">
          <div class="score" :class="{ good: score / total >= 0.6 }">{{ score }} / {{ total }}</div>
          <h1 class="title">{{ message }}</h1>
          <p class="lead">Ton résultat est enregistré. +5 min d’étude ajoutées.</p>
          <div class="actions">
            <button class="cta" @click="restart"><Icon name="refresh" :size="18" /> Rejouer</button>
            <button class="cta ghost" @click="leave">Retour</button>
          </div>
        </section>

        <p v-else-if="loaded" class="empty">Quiz introuvable.</p>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import { computed, ref } from 'vue';
import { useRoute } from 'vue-router';
import { IonPage, IonContent, onIonViewWillEnter, useIonRouter } from '@ionic/vue';
import Icon from '@/components/Icon.vue';
import TopBar from '@/components/TopBar.vue';
import type { QuizFull } from '@/data/types';
import { quizById, saveQuizResult } from '@/services/repo';

const route = useRoute();
const router = useIonRouter();
const quiz = ref<QuizFull | null>(null);
const loaded = ref(false);
const index = ref(0);
const selected = ref<number | null>(null);
const validated = ref(false);
const score = ref(0);
const finished = ref(false);

const total = computed(() => quiz.value?.questions.length ?? 0);
const current = computed(() => quiz.value!.questions[index.value]);
const message = computed(() => {
  const r = total.value ? score.value / total.value : 0;
  return r === 1 ? 'Parfait, 100 % de réussite !' : r >= 0.6 ? 'Bien joué, continue comme ça !' : 'Courage, relis la leçon et réessaie.';
});

function reset() { index.value = 0; selected.value = null; validated.value = false; score.value = 0; finished.value = false; }

onIonViewWillEnter(async () => {
  quiz.value = await quizById(String(route.params.id));
  loaded.value = true;
  reset();
});

function validate() {
  if (selected.value === null) return;
  validated.value = true;
  if (selected.value === current.value.answer_index) score.value++;
}

async function next() {
  if (index.value + 1 < total.value) {
    index.value++;
    selected.value = null;
    validated.value = false;
    return;
  }
  finished.value = true;
  if (quiz.value) await saveQuizResult(quiz.value.id, score.value, total.value);
}

const restart = reset;
function leave() {
  if (router.canGoBack()) router.back();
  else router.navigate('/tabs/pratique', 'back', 'replace');
}
</script>

<style scoped>
.progress-row { display: flex; align-items: center; gap: 10px; }
.q { margin: 4px 0; font-size: 20px; font-weight: 700; line-height: 1.35; }
.list { display: flex; flex-direction: column; gap: 10px; }
.opt-title.o { font-size: 15px; font-weight: 600; }
.opt:disabled { cursor: default; }
.opt.ok { border-color: #2fb67c; box-shadow: 0 0 0 1px #2fb67c; background: var(--c-green-tint); }
.opt.ko { border-color: #d64545; box-shadow: 0 0 0 1px #d64545; background: #fdecec; }
.mark { width: 24px; height: 24px; border-radius: 12px; flex: none; display: flex; align-items: center; justify-content: center; color: #fff; }
.mark.ok { background: #2fb67c; }
.mark.ko { background: #d64545; }
.explain { margin: 0; padding: 14px; border-radius: 12px; background: #fff; border: 1px solid var(--c-border); font-size: 14px; line-height: 1.55; }
.cta.bottom { margin-top: auto; }

.result { flex: 1; display: flex; flex-direction: column; align-items: center; justify-content: center; text-align: center; gap: 8px; }
.score { width: 132px; height: 132px; border-radius: 66px; display: flex; align-items: center; justify-content: center; font-size: 32px; font-weight: 700; background: var(--c-sky-tint); color: var(--c-sky); margin-bottom: 12px; }
.score.good { background: var(--c-green-tint); color: var(--c-green); }
.actions { width: 100%; display: flex; flex-direction: column; gap: 12px; margin-top: 20px; }
.actions .cta { display: flex; align-items: center; justify-content: center; gap: 8px; }
</style>
EOF

# ===========================================================================
# 10. Nettoyage : le thème app.css doit être importé (déjà dans main.ts)
# ===========================================================================
echo ""
echo "Projet complet créé. Lance : ionic serve"
