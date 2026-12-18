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
