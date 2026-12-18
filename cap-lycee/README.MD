# TeachMe – Cap Lycée

**Application mobile d'accompagnement scolaire et d'orientation des élèves de Terminale à Madagascar.**

TeachMe est une solution éducative conçue pour accompagner les élèves de Terminale dans leur préparation au baccalauréat, suivre leur évolution scolaire et, à terme, les aider à identifier leurs perspectives d'orientation en fonction de leurs résultats, de leur série et de leurs aptitudes.

Le projet repose sur une application mobile accessible aux élèves, avec un système facultatif d'association parent-enfant permettant aux parents de suivre la progression scolaire de leurs enfants.

---

## 1. Vision du projet

L'objectif de TeachMe est de dépasser le simple cadre d'une application de consultation de cours.

La plateforme ambitionne de devenir un outil d'accompagnement éducatif permettant de :

- Faciliter l'accès aux ressources pédagogiques adaptées aux programmes scolaires malgaches.
- Accompagner les élèves dans leur préparation au baccalauréat.
- Encourager la régularité et l'autonomie dans les apprentissages.
- Mesurer et conserver l'évolution des performances scolaires.
- Permettre aux parents de suivre les progrès de leurs enfants, s'ils souhaitent associer leurs comptes.
- Exploiter progressivement les données scolaires pour proposer des pistes d'orientation adaptées aux élèves.

### Vision à long terme

TeachMe doit pouvoir accompagner un élève au-delà de la préparation au baccalauréat.

Les résultats, les matières maîtrisées, les difficultés rencontrées et la série suivie pourront constituer une base d'analyse permettant de proposer des orientations académiques et professionnelles cohérentes avec son profil.

---

## 2. Public cible et utilisateurs

TeachMe distingue trois catégories principales d'utilisateurs.

### 2.1. Élève

L'élève est l'utilisateur principal de l'application.

Il peut :
- Créer son propre compte.
- Définir son profil scolaire.
- Sélectionner sa série.
- Consulter les cours correspondant à son programme.
- Effectuer des exercices et des quiz.
- Suivre sa progression.
- Consulter son historique de résultats.
- Utiliser l'application indépendamment de la présence d'un parent associé.

### 2.2. Parent

L'espace parent est facultatif.

Un parent peut :
- Créer son propre compte.
- Associer son compte à celui de son enfant.
- Consulter un tableau de bord présentant son évolution scolaire.
- Suivre les résultats et les performances par matière.
- Consulter les habitudes de révision.
- Recevoir des notifications relatives à la progression scolaire.
- Recevoir les notifications concernant les abonnements et leur renouvellement.

Un parent peut également associer plusieurs enfants à son compte.

### 2.3. Administrateur

L'administrateur assure la gestion globale de la plateforme.

Ses responsabilités comprennent :
- La gestion des utilisateurs.
- La gestion des rôles et autorisations.
- La gestion des séries et matières.
- La gestion des contenus pédagogiques.
- La gestion des quiz et évaluations.
- La gestion des abonnements.
- La supervision des activités et des données statistiques.

---

## 3. Fonctionnement de l'association parent-enfant

L'association parent-enfant constitue une fonctionnalité de contrôle parental et de suivi scolaire.

Elle ne doit pas être une condition obligatoire pour utiliser TeachMe.

### Principe

Deux comptes indépendants peuvent être associés :

- Un compte élève.
- Un compte parent.

L'association peut être initiée par le parent ou par l'élève, selon les modalités de validation définies par la plateforme.

Une fois l'association validée, le parent obtient un accès limité aux informations scolaires de l'enfant.

### Règles de fonctionnement

1. Un élève peut utiliser TeachMe sans compte parent associé.
2. Un parent peut créer son compte sans qu'un enfant soit immédiatement associé.
3. Un élève et un parent peuvent lier leurs comptes respectifs.
4. Un parent peut suivre plusieurs enfants.
5. Un élève peut être associé à son ou ses responsables légaux selon les règles définies par la plateforme.
6. L'association ne donne pas au parent un accès aux identifiants ou aux informations privées de connexion de l'élève.
7. Les droits de consultation sont définis par le système d'autorisation.
8. La suppression d'une association ne doit pas supprimer les comptes ni les données scolaires de l'élève.

### Abonnements

L'association parent-enfant permet également de faciliter la gestion commerciale.

Lorsqu'un abonnement est nécessaire, le parent associé peut recevoir une notification concernant :
- L'expiration prochaine de l'abonnement.
- Le renouvellement.
- Le statut du paiement.
- Les éventuelles interruptions de service.

L'association parent-enfant et la souscription à un abonnement doivent toutefois rester deux mécanismes distincts.

---

## 4. Fonctionnalités de l'application

### 4.1. Fonctionnalités actuellement développées

La version actuelle de Cap Lycée comprend :

| Module | Fonctionnalités |
|---|---|
| Onboarding | Présentation et configuration initiale |
| Profil | Gestion du profil local |
| Séries | Sélection de la série scolaire |
| Matières | Affichage des matières selon la série |
| Cours | Consultation des contenus pédagogiques |
| Recherche | Recherche de leçons |
| Progression | Enregistrement de l'avancement des leçons |
| Quiz | Évaluations à choix multiples |
| Correction | Affichage des réponses et explications |
| Statistiques | Suivi des activités d'étude |
| Astuces | Conseils méthodologiques |
| Tableau de bord | Vue synthétique de l'activité de l'élève |

Ces fonctionnalités constituent la base actuelle du produit. Leur présence dans le code ne signifie pas nécessairement qu'elles sont toutes validées en environnement de production.

### 4.2. Fonctionnalités à développer

| Module | Fonctionnalités envisagées |
|---|---|
| Authentification | Inscription, connexion, récupération de compte |
| Utilisateurs | Gestion des comptes et des rôles |
| Association | Liaison parent-enfant |
| Espace parent | Tableau de bord et suivi scolaire |
| Synchronisation | Synchronisation des données entre appareils |
| Notifications | Notifications pédagogiques et commerciales |
| Abonnements | Gestion des souscriptions et renouvellements |
| Examens | Annales et simulations du BAC |
| Orientation | Analyse des résultats et recommandations |
| Administration | Gestion centralisée de la plateforme |

---

## 5. Architecture fonctionnelle et gestion des données

TeachMe doit évoluer vers une architecture permettant de gérer plusieurs utilisateurs et de conserver leurs données scolaires dans le temps.

### 5.1. Gestion des utilisateurs et des rôles

La plateforme doit disposer d'un système d'authentification centralisé.

Les rôles principaux envisagés sont :

- `ELEVE`
- `PARENT`
- `ADMIN`

Les rôles déterminent les autorisations accordées aux utilisateurs.

Une table dédiée aux rôles doit permettre de centraliser leur définition et leur gestion.

Les autorisations doivent être contrôlées côté serveur et au niveau des accès aux données, et non uniquement dans l'interface mobile.

### 5.2. Gestion des données scolaires

Les informations suivantes doivent être conservées :

- Profil scolaire de l'élève.
- Série.
- Matières.
- Progression des leçons.
- Résultats des quiz.
- Historique des évaluations.
- Temps consacré aux révisions.
- Historique des activités.
- Évolution des performances.

Ces informations doivent être associées à l'identifiant de l'élève afin de pouvoir reconstituer son parcours scolaire, même après un changement d'appareil.

### 5.3. Synchronisation

La synchronisation est une fonctionnalité fondamentale de TeachMe.

L'application doit pouvoir fonctionner localement et synchroniser les données avec le serveur lorsque la connexion Internet est disponible.

Deux catégories de données doivent être distinguées :

**Contenus pédagogiques :**
- Séries.
- Matières.
- Leçons.
- Quiz.
- Questions.
- Conseils pédagogiques.

**Données personnelles et scolaires :**
- Comptes utilisateurs.
- Profils.
- Progression.
- Résultats.
- Historique d'étude.
- Associations parent-enfant.

La synchronisation des données personnelles doit être sécurisée et respecter les droits d'accès de chaque utilisateur.

Une perte temporaire de connexion ne doit pas entraîner la perte des activités réalisées localement.

### 5.4. Orientation scolaire

À terme, TeachMe doit exploiter les données scolaires accumulées pour accompagner les décisions d'orientation.

Les analyses pourront notamment prendre en compte :

- La série suivie.
- Les résultats par matière.
- La progression dans le temps.
- Les matières présentant les meilleures performances.
- Les difficultés récurrentes.
- Les résultats aux évaluations.

Les recommandations devront être explicables et présentées comme des pistes d'orientation, et non comme des décisions automatiques concernant l'avenir de l'élève.

---

## 6. Technologies utilisées

L'application actuelle repose sur les technologies suivantes :

| Technologie | Utilisation |
|---|---|
| Vue.js 3 | Interface utilisateur |
| TypeScript | Développement typé |
| Ionic Vue | Interface mobile |
| Capacitor | Compilation et intégration mobile |
| SQLite | Stockage local |
| Supabase | Backend distant envisagé |
| Vite | Environnement de développement |
| Vitest | Tests unitaires |
| Playwright | Tests end-to-end |

### Architecture actuelle

```text
TeachMe/
│
└── cap-lycee/
    │
    ├── src/
    │   ├── components/
    │   ├── data/
    │   ├── router/
    │   ├── services/
    │   ├── theme/
    │   └── views/
    │
    ├── public/
    ├── supabase/
    ├── tests/
    │
    ├── capacitor.config.ts
    ├── package.json
    ├── tsconfig.json
    └── vite.config.ts
```

Cette structure pourra évoluer avec l'ajout des modules d'authentification, de gestion des utilisateurs, de synchronisation et de suivi parental.

---

## 7. Installation et lancement

### Prérequis

- Node.js
- npm
- Git
- Android Studio pour le développement Android
- Un compte Supabase pour les fonctionnalités distantes

### Récupération du projet

```bash
git clone https://github.com/BollyOlf/TeachMe.git

cd TeachMe/cap-lycee
```

### Installation des dépendances

```bash
npm install
```

### Configuration de l'environnement

Créer le fichier `.env` à partir du modèle fourni :

```bash
cp .env.example .env
```

Pour le fonctionnement avec les données locales :

```env
VITE_USE_MOCK=true
```

Pour activer la récupération des contenus depuis Supabase, renseigner les variables :

```env
VITE_SUPABASE_URL=URL_DU_PROJET_SUPABASE
VITE_SUPABASE_ANON_KEY=CLE_PUBLIQUE_SUPABASE
VITE_USE_MOCK=false
```

Attention : l'activation de la synchronisation distante des contenus ne signifie pas que la synchronisation des comptes et des progressions personnelles est déjà opérationnelle.

### Lancement en développement

```bash
npm run dev
```

Vite fournit alors une adresse locale permettant d'accéder à l'application depuis un navigateur.

### Compilation

```bash
npm run build
```

Les fichiers compilés sont générés dans le dossier `dist`.

### Tests

Tests unitaires :

```bash
npm run test:unit
```

Tests end-to-end :

```bash
npm run test:e2e
```

Vérification globale :

```bash
npm test
```

### Préparation Android

Si la plateforme Android n'a pas encore été ajoutée :

```bash
npx cap add android
```

Après compilation :

```bash
npm run build
npx cap sync android
npx cap open android
```

Android Studio permet ensuite de construire et d'exécuter l'application sur un émulateur ou un appareil Android compatible.

---

## 8. Sécurité et confidentialité

TeachMe manipule des données concernant des élèves, dont certains peuvent être mineurs.

La sécurité doit donc être intégrée dès la conception.

Les principes à respecter sont :

- Authentification sécurisée.
- Gestion centralisée des rôles.
- Contrôle des autorisations côté serveur.
- Protection des données personnelles.
- Isolation des données entre utilisateurs.
- Validation des associations parent-enfant.
- Protection des résultats scolaires.
- Sécurisation des communications avec le serveur.
- Gestion des sessions et des accès.
- Sauvegarde et restauration des données.

Les règles de sécurité Supabase (Row Level Security) devront notamment empêcher un parent de consulter les données d'un élève auquel il n'est pas associé.

Les données scolaires ne doivent jamais être exposées publiquement.

---

## 9. Feuille de route prévisionnelle

| Phase | Chantier | Objectif |
|---|---|---|
| Phase 1 | Consolidation du prototype | Stabiliser les fonctionnalités existantes |
| Phase 2 | Authentification et rôles | Créer une gestion multiutilisateur |
| Phase 3 | Synchronisation | Centraliser les données scolaires |
| Phase 4 | Association parent-enfant | Mettre en place le suivi parental facultatif |
| Phase 5 | Espace parent | Développer le tableau de bord parental |
| Phase 6 | Contenu pédagogique | Enrichir les cours et évaluations |
| Phase 7 | Notifications et abonnements | Développer les services commerciaux |
| Phase 8 | Orientation | Exploiter les données scolaires pour proposer des orientations |
| Phase 9 | Déploiement | Préparer la mise en production |

Cette feuille de route constitue une orientation prévisionnelle et non une liste de fonctionnalités déjà réalisées.

---

## 10. Principes directeurs du projet

Le développement de TeachMe doit respecter les principes suivants :

1. **Autonomie de l'élève :** l'utilisation de TeachMe ne doit pas dépendre obligatoirement de la création d'un compte parent.

2. **Association facultative :** les comptes parent et élève sont indépendants et peuvent être liés ultérieurement.

3. **Continuité des données :** les résultats et la progression scolaire doivent être conservés dans le temps.

4. **Fonctionnement hors ligne :** l'élève doit pouvoir continuer à utiliser les fonctionnalités pédagogiques disponibles sans connexion permanente.

5. **Sécurité :** chaque utilisateur ne doit accéder qu'aux informations autorisées par son rôle.

6. **Évolutivité :** l'architecture doit permettre l'ajout de nouvelles séries, matières, services et fonctionnalités.

7. **Orientation éducative :** les données collectées doivent servir à améliorer l'accompagnement et les perspectives d'avenir des élèves.

---

## 11. Informations du dépôt

- **Projet :** TeachMe
- **Application :** Cap Lycée
- **Public principal :** Élèves de Terminale à Madagascar
- **Public secondaire :** Parents et responsables légaux
- **Plateforme cible :** Android
- **Dépôt GitHub :** https://github.com/BollyOlf/TeachMe

---

**TeachMe – Accompagner l'élève aujourd'hui, préparer son avenir demain.**