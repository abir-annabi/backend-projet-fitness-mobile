# Guide Complet - Relation Utilisateur-Programme

## Vue d'Ensemble

Ce document explique en détail la relation entre les utilisateurs et les programmes, comment un utilisateur est assigné à un programme, comment sa progression est calculée, et toutes les informations nécessaires pour créer les interfaces frontend.

## 1. Architecture des Relations

### Schéma de Base de Données

```
┌─────────────┐         ┌──────────────────┐         ┌─────────────┐
│    User     │         │  UserProgramme   │         │  Programme  │
├─────────────┤         ├──────────────────┤         ├─────────────┤
│ id          │◄───────┤│ id               │         │ id          │
│ nom         │         │ user_id          │────────►│ nom         │
│ prenom      │         │ programme_id     │         │ description │
│ email       │         │ dateDebut        │         │ dureeJours  │
│ poids       │         │ dateFin          │         │ objectif    │
│ taille      │         │ poidsDebut       │         │ difficulte  │
│ objectif    │         │ poidsActuel      │         └─────────────┘
└─────────────┘         │ poidsObjectif    │
                        │ statut           │
                        └──────────────────┘
                                │
                                │
                                ▼
                    ┌───────────────────────┐
                    │ ProgressionJournaliere│
                    ├───────────────────────┤
                    │ id                    │
                    │ userProgramme_id      │
                    │ date                  │
                    │ jourProgramme         │
                    │ platsConsommes        │
                    │ activitesRealisees    │
                    │ caloriesConsommees    │
                    │ caloriesBrulees       │
                    │ poids                 │
                    │ statutJour            │
                    └───────────────────────┘
```

### Relations

1. **User ↔ UserProgramme** : One-to-Many
   - Un utilisateur peut avoir plusieurs programmes (historique)
   - Un programme actif à la fois (statut = "EN_COURS")

2. **Programme ↔ UserProgramme** : One-to-Many
   - Un programme peut être assigné à plusieurs utilisateurs
   - Chaque assignation est unique (UserProgramme)

3. **UserProgramme ↔ ProgressionJournaliere** : One-to-Many
   - Un UserProgramme a plusieurs progressions (une par jour)
   - Chaque progression est liée à un jour spécifique

## 2. Cycle de Vie d'un Programme Utilisateur

### Phase 1: Découverte des Programmes

**Endpoint:** `GET /api/programmes`

**Response:**
```json
[
  {
    "id": 1,
    "nom": "Programme Perte de Poids - 30 jours",
    "description": "Programme intensif pour perdre du poids sainement",
    "objectif": "PERTE_POIDS",
    "dureeJours": 30,
    "niveauDifficulte": "INTERMEDIAIRE",
    "imageUrl": "https://example.com/programme1.jpg",
    "caloriesJournalieres": 1800,
    "nombrePlats": 4,
    "nombreActivites": 5
  }
]
```

**Interface Frontend:**
- Liste scrollable de cartes de programmes
- Filtres par objectif (Perte de poids, Prise de masse, Maintien)
- Filtres par difficulté (Débutant, Intermédiaire, Avancé)
- Bouton "Voir détails" sur chaque carte

### Phase 2: Détails du Programme

**Endpoint:** `GET /api/programmes/{id}`

**Response:**
```json
{
  "id": 1,
  "nom": "Programme Perte de Poids - 30 jours",
  "description": "Programme intensif...",
  "objectif": "PERTE_POIDS",
  "dureeJours": 30,
  "niveauDifficulte": "INTERMEDIAIRE",
  "caloriesJournalieres": 1800,
  "plats": [
    {
      "id": 1,
      "nom": "Petit-déjeuner protéiné",
      "categorie": "PETIT_DEJEUNER",
      "calories": 350,
      "description": "Omelette aux légumes...",
      "tempsPreparation": 15
    }
  ],
  "activites": [
    {
      "id": 1,
      "nom": "Course à pied",
      "type": "CARDIO",
      "dureeMinutes": 30,
      "caloriesBrulees": 300,
      "description": "Course modérée..."
    }
  ]
}
```

**Interface Frontend:**
- En-tête avec image et titre
- Section "À propos" avec description
- Section "Plats" avec liste des repas types
- Section "Activités" avec liste des exercices
- Bouton "Commencer ce programme"

### Phase 3: Inscription au Programme

**Endpoint:** `POST /api/programmes/assigner`

**Request:**
```json
{
  "programmeId": 1,
  "dateDebut": "2025-11-29",
  "poidsDebut": 85.5,
  "poidsObjectif": 75.0
}
```

**Response:**
```json
{
  "id": 1,
  "userId": 1,
  "programmeId": 1,
  "programme": {
    "id": 1,
    "nom": "Programme Perte de Poids - 30 jours"
  },
  "dateDebut": "2025-11-29",
  "dateFinPrevue": "2025-12-29",
  "dateFin": null,
  "poidsDebut": 85.5,
  "poidsActuel": 85.5,
  "poidsObjectif": 75.0,
  "statut": "EN_COURS"
}
```

**Interface Frontend - Formulaire d'inscription:**
```
┌─────────────────────────────────────┐
│  Commencer le Programme             │
├─────────────────────────────────────┤
│                                     │
│  Date de début                      │
│  [29/11/2025        ] 📅            │
│                                     │
│  Poids actuel (kg)                  │
│  [85.5              ]               │
│                                     │
│  Poids objectif (kg)                │
│  [75.0              ]               │
│                                     │
│  Durée estimée: 30 jours            │
│  Date de fin prévue: 29/12/2025     │
│                                     │
│  [    Commencer le programme    ]   │
│                                     │
└─────────────────────────────────────┘
```

**Validations:**
- Date de début >= aujourd'hui
- Poids actuel > 0
- Poids objectif > 0
- Vérifier qu'il n'y a pas déjà un programme EN_COURS

## 3. Suivi Quotidien

### Phase 4: Tableau de Bord Quotidien

**Endpoint:** `GET /api/programmes/actif`

**Response:**
```json
{
  "id": 1,
  "programme": {
    "id": 1,
    "nom": "Programme Perte de Poids - 30 jours",
    "dureeJours": 30
  },
  "dateDebut": "2025-11-29",
  "jourActuel": 5,
  "joursRestants": 25,
  "poidsDebut": 85.5,
  "poidsActuel": 84.2,
  "poidsObjectif": 75.0,
  "statut": "EN_COURS"
}
```

**Endpoint:** `GET /api/progression/jour/{date}`

**Response:**
```json
{
  "id": 5,
  "userProgrammeId": 1,
  "date": "2025-12-03",
  "jourProgramme": 5,
  "platsConsommes": [
    {
      "id": 1,
      "nom": "Petit-déjeuner protéiné",
      "calories": 350,
      "heureConsommation": "08:30"
    }
  ],
  "activitesRealisees": [
    {
      "id": 1,
      "nom": "Course à pied",
      "dureeMinutes": 30,
      "caloriesBrulees": 300,
      "heureRealisation": "18:00"
    }
  ],
  "caloriesConsommees": 1750,
  "caloriesBrulees": 450,
  "poids": 84.2,
  "notes": "Bonne journée!",
  "statutJour": "COMPLETE"
}
```

**Interface Frontend - Tableau de bord:**


```
┌─────────────────────────────────────────────┐
│  Programme Perte de Poids                   │
│  Jour 5 / 30                                │
│  ████████░░░░░░░░░░░░░░░░░░░░ 17%          │
├─────────────────────────────────────────────┤
│                                             │
│  📊 Aujourd'hui - 03/12/2025                │
│                                             │
│  🍽️ Repas (3/4)                             │
│  ✓ Petit-déjeuner protéiné      350 kcal   │
│  ✓ Déjeuner équilibré           550 kcal   │
│  ✓ Collation fruits             150 kcal   │
│  ○ Dîner léger                  700 kcal   │
│                                             │
│  🏃 Activités (1/1)                         │
│  ✓ Course à pied                30 min     │
│                                             │
│  📈 Calories                                │
│  Consommées: 1750 / 1800 kcal              │
│  Brûlées: 450 kcal                         │
│  Bilan: -500 kcal                          │
│                                             │
│  ⚖️ Poids: 84.2 kg (-1.3 kg)               │
│                                             │
│  [  Ajouter un repas  ] [  Activité  ]     │
│                                             │
└─────────────────────────────────────────────┘
```

### Actions Utilisateur

#### Ajouter un Plat

**Endpoint:** `POST /api/progression/plats`

**Request:**
```json
{
  "userProgrammeId": 1,
  "date": "2025-12-03",
  "platId": 4,
  "moment": "DINER",
  "heureConsommation": "19:30"
}
```

**Response:** ProgressionJournaliere mise à jour

#### Ajouter une Activité

**Endpoint:** `POST /api/progression/activites`

**Request:**
```json
{
  "userProgrammeId": 1,
  "date": "2025-12-03",
  "activiteId": 2,
  "dureeMinutes": 45,
  "intensite": "MODERE",
  "heureRealisation": "18:00"
}
```

#### Enregistrer le Poids

**Endpoint:** `POST /api/progression/poids`

**Request:**
```json
{
  "userProgrammeId": 1,
  "date": "2025-12-03",
  "poids": 84.2
}
```

## 4. Calcul de la Progression

### Formule Globale

```
Progression Globale = 
  (Taux Complétion × 40%) +
  (Taux Repas × 30%) +
  (Taux Activités × 20%) +
  (Évolution Physique × 10%)
```

### 4.1 Taux de Complétion (40%)

**Définition:** Pourcentage de jours complétés par rapport au total

**Calcul:**
```java
int joursTotal = programme.getDureeJours();
long joursCompletes = count(progressions WHERE statutJour = "COMPLETE");
int tauxCompletion = (joursCompletes * 100) / joursTotal;
```

**Exemple:**
- Programme de 30 jours
- 12 jours complétés
- Taux = (12 × 100) / 30 = 40%

**Critères pour un jour "COMPLETE":**
- Tous les repas prévus consommés
- Toutes les activités prévues réalisées
- Poids enregistré (optionnel)

### 4.2 Taux de Repas (30%)

**Définition:** Pourcentage de repas consommés par rapport aux repas prévus

**Calcul:**
```java
int jourActuel = daysBetween(dateDebut, today) + 1;
int platsAttendus = programme.getPlats().size() × jourActuel;
int platsConsommes = sum(progressions.platsConsommes.size());
int tauxRepas = (platsConsommes * 100) / platsAttendus;
```

**Exemple:**
- Programme avec 4 repas/jour
- Jour 5 du programme
- Repas attendus = 4 × 5 = 20
- Repas consommés = 18
- Taux = (18 × 100) / 20 = 90%

### 4.3 Taux d'Activités (20%)

**Définition:** Pourcentage d'activités réalisées par rapport aux activités prévues

**Calcul:**
```java
int activitesAttendues = programme.getActivites().size() × jourActuel;
int activitesRealisees = sum(progressions.activitesRealisees.size());
int tauxActivites = (activitesRealisees * 100) / activitesAttendues;
```

**Exemple:**
- Programme avec 1 activité/jour
- Jour 5 du programme
- Activités attendues = 1 × 5 = 5
- Activités réalisées = 4
- Taux = (4 × 100) / 5 = 80%

### 4.4 Évolution Physique (10%)

**Définition:** Progression vers l'objectif de poids

**Calcul:**
```java
double objectifTotal = abs(poidsObjectif - poidsDebut);
double progressionRealisee = abs(poidsActuel - poidsDebut);
int evolutionPhysique = (progressionRealisee * 100) / objectifTotal;
// Limiter à 100%
evolutionPhysique = min(evolutionPhysique, 100);
```

**Exemple:**
- Poids début: 85.5 kg
- Poids objectif: 75.0 kg
- Poids actuel: 82.3 kg
- Objectif total = |75.0 - 85.5| = 10.5 kg
- Progression = |82.3 - 85.5| = 3.2 kg
- Taux = (3.2 × 100) / 10.5 = 30%

### Exemple Complet

```
Jour 15 d'un programme de 30 jours:
- Jours complétés: 12/30 = 40%
- Repas: 54/60 = 90%
- Activités: 12/15 = 80%
- Poids: 3.2kg/10.5kg = 30%

Progression Globale = 
  (40 × 0.4) + (90 × 0.3) + (80 × 0.2) + (30 × 0.1)
  = 16 + 27 + 16 + 3
  = 62%
```

## 5. Statistiques Détaillées

**Endpoint:** `GET /api/programmes/statistiques`

**Response:**
```json
{
  "jourActuel": 15,
  "joursTotal": 30,
  "joursRestants": 15,
  "progressionGlobale": 62,
  "tauxCompletion": 40,
  "tauxRepas": 90,
  "tauxActivites": 80,
  "evolutionPhysique": 30,
  "poidsDebut": 85.5,
  "poidsActuel": 82.3,
  "poidsObjectif": 75.0,
  "evolutionPoids": -3.2,
  "totalPlatsConsommes": 54,
  "totalActivitesRealisees": 12,
  "caloriesMoyennes": 1820,
  "streakActuel": 7,
  "meilleurStreak": 12,
  "joursActifs": 12,
  "badges": [
    {
      "id": 1,
      "nom": "PREMIER_PAS",
      "titre": "Premier Pas",
      "description": "Vous avez commencé votre programme!",
      "icone": "🎯",
      "dateObtention": "2025-11-29"
    },
    {
      "id": 2,
      "nom": "UNE_SEMAINE",
      "titre": "Une Semaine",
      "description": "7 jours consécutifs!",
      "icone": "🔥",
      "dateObtention": "2025-12-05"
    }
  ]
}
```

### Métriques Supplémentaires

#### Streak (Série)

**Streak Actuel:** Nombre de jours consécutifs avec progression complète ou partielle

**Calcul:**
```java
int streak = 0;
LocalDate dateAttendue = LocalDate.now();

for (Progression p : progressions.sortedByDateDesc()) {
    if (p.date.equals(dateAttendue) && 
        (p.statutJour == "COMPLETE" || p.statutJour == "PARTIEL")) {
        streak++;
        dateAttendue = dateAttendue.minusDays(1);
    } else {
        break;
    }
}
```

**Meilleur Streak:** Plus longue série de jours consécutifs

#### Calories Moyennes

```java
int totalCalories = sum(progressions.caloriesConsommees);
int joursAvecCalories = count(progressions WHERE caloriesConsommees > 0);
int caloriesMoyennes = totalCalories / joursAvecCalories;
```

## 6. Interface Statistiques Frontend

```
┌─────────────────────────────────────────────┐
│  📊 Mes Statistiques                        │
├─────────────────────────────────────────────┤
│                                             │
│  Progression Globale                        │
│  ████████████████░░░░░░░░ 62%              │
│                                             │
│  📅 Jour 15 / 30                            │
│  🎯 15 jours restants                       │
│                                             │
│  ┌─────────────────────────────────────┐   │
│  │ Taux de Complétion        40%       │   │
│  │ ████████░░░░░░░░░░░░░░░░░░          │   │
│  └─────────────────────────────────────┘   │
│                                             │
│  ┌─────────────────────────────────────┐   │
│  │ Taux de Repas             90%       │   │
│  │ ██████████████████░░░░░░░░          │   │
│  └─────────────────────────────────────┘   │
│                                             │
│  ┌─────────────────────────────────────┐   │
│  │ Taux d'Activités          80%       │   │
│  │ ████████████████░░░░░░░░░░          │   │
│  └─────────────────────────────────────┘   │
│                                             │
│  ┌─────────────────────────────────────┐   │
│  │ Évolution Physique        30%       │   │
│  │ ██████░░░░░░░░░░░░░░░░░░░░          │   │
│  └─────────────────────────────────────┘   │
│                                             │
│  ⚖️ Évolution du Poids                      │
│  85.5 kg → 82.3 kg → 75.0 kg               │
│  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━         │
│  Début    Actuel    Objectif               │
│  -3.2 kg perdus (7.2 kg restants)          │
│                                             │
│  🔥 Série actuelle: 7 jours                 │
│  🏆 Meilleure série: 12 jours               │
│  📈 Jours actifs: 12 / 15                   │
│  🍽️ Repas: 54                               │
│  🏃 Activités: 12                           │
│  📊 Calories moy: 1820 kcal/jour            │
│                                             │
└─────────────────────────────────────────────┘
```

## 7. Graphiques Recommandés

### Graphique 1: Évolution du Poids

**Type:** Graphique en ligne

**Données:** `GET /api/progression/historique-poids`

**Response:**
```json
[
  { "date": "2025-11-29", "poids": 85.5 },
  { "date": "2025-12-01", "poids": 85.2 },
  { "date": "2025-12-03", "poids": 84.8 },
  { "date": "2025-12-05", "poids": 84.2 },
  { "date": "2025-12-07", "poids": 83.8 }
]
```

### Graphique 2: Calories Quotidiennes

**Type:** Graphique en barres

**Données:** Depuis `ProgressionJournaliere.caloriesConsommees`

### Graphique 3: Répartition des Activités

**Type:** Graphique circulaire (pie chart)

**Données:** Grouper les activités par type (CARDIO, MUSCULATION, etc.)

## 8. Système de Badges

### Badges Automatiques

| Badge | Critère | Icône |
|-------|---------|-------|
| Premier Pas | Démarrer un programme | 🎯 |
| Une Semaine | 7 jours consécutifs | 🔥 |
| Deux Semaines | 14 jours consécutifs | 💪 |
| Un Mois | 30 jours consécutifs | 🏆 |
| Régularité | 30 jours consécutifs | ⭐ |
| Objectif Atteint | Terminer le programme | 🎉 |
| Perte 5kg | Perdre 5kg | ⚖️ |
| Perte 10kg | Perdre 10kg | 🎖️ |
| Sportif | 50 activités | 🏃 |
| Athlète | 100 activités | 🥇 |
| Gourmand Sain | 100 repas sains | 🥗 |
| Marathon | 200 activités | 🏅 |

**Endpoint:** `GET /api/badges`

**Response:**
```json
[
  {
    "id": 1,
    "nom": "PREMIER_PAS",
    "titre": "Premier Pas",
    "description": "Vous avez commencé votre programme!",
    "icone": "🎯",
    "dateObtention": "2025-11-29",
    "debloque": true
  },
  {
    "id": 2,
    "nom": "UNE_SEMAINE",
    "titre": "Une Semaine",
    "description": "7 jours consécutifs!",
    "icone": "🔥",
    "dateObtention": null,
    "debloque": false,
    "progression": 5,
    "objectif": 7
  }
]
```

## 9. Gestion des États du Programme

### Statuts Possibles

| Statut | Description | Actions Disponibles |
|--------|-------------|---------------------|
| EN_COURS | Programme actif | Pause, Terminer |
| PAUSE | Programme en pause | Reprendre, Abandonner |
| TERMINE | Programme complété | Voir historique |
| ABANDONNE | Programme abandonné | Recommencer |

### Actions

#### Mettre en Pause

**Endpoint:** `PUT /api/programmes/pauser`

**Response:**
```json
{
  "message": "Programme mis en pause"
}
```

#### Reprendre

**Endpoint:** `PUT /api/programmes/reprendre`

#### Terminer

**Endpoint:** `PUT /api/programmes/terminer`

## 10. Historique des Programmes

**Endpoint:** `GET /api/programmes/historique`

**Response:**
```json
[
  {
    "id": 1,
    "programme": {
      "nom": "Programme Perte de Poids - 30 jours"
    },
    "dateDebut": "2025-11-29",
    "dateFin": "2025-12-29",
    "poidsDebut": 85.5,
    "poidsFin": 75.2,
    "statut": "TERMINE",
    "progressionGlobale": 95
  }
]
```

## 11. Notifications et Rappels

### Types de Notifications

1. **Rappel quotidien** - "N'oubliez pas d'enregistrer votre progression!"
2. **Encouragement** - "Bravo! 7 jours consécutifs!"
3. **Badge débloqué** - "Nouveau badge: Une Semaine 🔥"
4. **Objectif atteint** - "Félicitations! Vous avez atteint votre objectif!"
5. **Alerte inactivité** - "Vous n'avez pas enregistré de progression depuis 3 jours"

### Configuration

**Endpoint:** `PUT /api/user/notifications`

**Request:**
```json
{
  "rappelQuotidien": true,
  "heureRappel": "20:00",
  "encouragements": true,
  "badges": true
}
```

## 12. Résumé des Endpoints pour le Frontend

### Programmes
- `GET /api/programmes` - Liste des programmes
- `GET /api/programmes/{id}` - Détails d'un programme
- `POST /api/programmes/assigner` - S'inscrire à un programme
- `GET /api/programmes/actif` - Programme actif
- `GET /api/programmes/historique` - Historique
- `GET /api/programmes/statistiques` - Statistiques détaillées
- `PUT /api/programmes/pauser` - Mettre en pause
- `PUT /api/programmes/reprendre` - Reprendre
- `PUT /api/programmes/terminer` - Terminer

### Progression
- `GET /api/progression/jour/{date}` - Progression d'un jour
- `POST /api/progression/plats` - Ajouter un plat
- `POST /api/progression/activites` - Ajouter une activité
- `POST /api/progression/poids` - Enregistrer le poids
- `GET /api/progression/historique` - Historique complet
- `GET /api/progression/historique-poids` - Évolution du poids

### Badges
- `GET /api/badges` - Badges de l'utilisateur
- `GET /api/badges/disponibles` - Badges à débloquer

Ce guide complet fournit toutes les informations nécessaires pour créer les interfaces frontend du système de gestion des programmes utilisateur.
