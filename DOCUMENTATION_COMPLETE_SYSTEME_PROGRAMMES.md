# 🏋️ Documentation Complète - Système des Programmes HealthyApp

## 📋 Vue d'Ensemble

Le système des programmes HealthyApp permet aux utilisateurs de suivre des programmes personnalisés de santé et fitness. Chaque programme contient des **activités sportives** et des **plats nutritionnels** que l'utilisateur peut suivre jour par jour.

---

## 🏗️ Architecture du Système

### Schéma Relationnel

```
User (Utilisateur)
    ↓ (1:N)
UserProgramme (Programme assigné à un utilisateur)
    ↓ (1:N)
ProgressionJournaliere (Suivi quotidien)
    ↓ (N:M)
Plats + ActivitésSportives (Consommés/Réalisés)

Programme (Programme générique)
    ↓ (N:M)
Plats + ActivitésSportives (Contenus du programme)
```

### Entités Principales

1. **Programme** - Modèle de programme (ex: "Perte de poids 30 jours")
2. **UserProgramme** - Programme assigné à un utilisateur spécifique
3. **ProgressionJournaliere** - Suivi quotidien de l'utilisateur
4. **Plat** - Recettes et repas
5. **ActiviteSportive** - Exercices et activités physiques

---

## 🔄 Flux Complet du Processus

### 1. Création et Structure d'un Programme

```
📦 Programme "Perte de Poids 30 jours"
├── 📋 Informations générales
│   ├── Nom: "Programme Perte de Poids 30 jours"
│   ├── Description: "Programme complet pour perdre du poids sainement"
│   ├── Durée: 30 jours
│   ├── Objectif: "PERTE_POIDS"
│   └── Image: URL de l'image
├── 🥗 Plats inclus (N:M)
│   ├── Petit-déjeuner: Omelette aux légumes, Porridge aux fruits
│   ├── Déjeuner: Salade César, Quinoa aux légumes
│   ├── Dîner: Saumon grillé, Poulet rôti
│   └── Collations: Yaourt grec, Fruits secs
├── 💪 Activités incluses (N:M)
│   ├── Cardio: Course à pied, Vélo d'appartement
│   ├── Musculation: Pompes et abdos, Full body workout
│   └── Yoga: Yoga débutant, Étirements
└── 💡 Conseils
    ├── "Buvez au moins 2 litres d'eau par jour"
    ├── "Évitez les aliments transformés"
    └── "Dormez 7-8 heures par nuit"
```

### 2. Assignation d'un Programme à un Utilisateur

```
Étape 1: Utilisateur choisit un programme
    ↓
Étape 2: Système crée un UserProgramme
    ├── Lie l'utilisateur au programme
    ├── Définit la date de début
    ├── Calcule la date de fin prévue
    ├── Enregistre le poids de début
    ├── Définit l'objectif de poids
    └── Statut: "EN_COURS"
    ↓
Étape 3: Système génère les ProgressionJournaliere
    └── Crée 30 entrées (une par jour du programme)
```

### 3. Suivi Quotidien

```
Chaque jour, l'utilisateur peut:
├── 🍽️ Marquer les plats consommés
│   ├── Sélectionner parmi les plats du programme
│   ├── Calculer automatiquement les calories
│   └── Enregistrer dans ProgressionJournaliere
├── 🏃 Marquer les activités réalisées
│   ├── Sélectionner parmi les activités du programme
│   ├── Calculer les calories brûlées
│   └── Enregistrer dans ProgressionJournaliere
├── ⚖️ Enregistrer son poids du jour
├── 📝 Ajouter des notes personnelles
└── 📊 Voir son score du jour (0-100)
```

---

## 🗃️ Structure des Entités

### 1. Programme

```java
@Entity
@Table(name = "programmes")
public class Programme {
    private Long id;
    private String nom;                    // "Programme Perte de Poids 30 jours"
    private String description;            // Description détaillée
    private Integer dureeJours;            // 30 jours
    private String objectif;               // "PERTE_POIDS", "PRISE_MASSE", "MAINTIEN"
    private List<Plat> plats;             // Plats inclus dans le programme
    private List<ActiviteSportive> activites; // Activités incluses
    private List<String> conseils;         // Conseils du programme
    private String imageUrl;               // Image du programme
}
```

**Relations:**
- **N:M avec Plat** via `programme_plats`
- **N:M avec ActiviteSportive** via `programme_activites`
- **1:N avec UserProgramme**

### 2. UserProgramme

```java
@Entity
@Table(name = "user_programmes")
public class UserProgramme {
    private Long id;
    private User user;                     // Utilisateur qui suit le programme
    private Programme programme;           // Programme suivi
    private LocalDate dateDebut;           // Date de début
    private LocalDate dateFinPrevue;       // Date de fin calculée
    private String statut;                 // "EN_COURS", "TERMINE", "ABANDONNE", "PAUSE"
    private Double poidsDebut;             // Poids au début
    private Double poidsActuel;            // Poids actuel
    private Double poidsObjectif;          // Objectif de poids
    private LocalDate dateFin;             // Date réelle de fin
}
```

**Méthodes utiles:**
- `getJourActuel()` - Calcule le jour actuel du programme
- `getJoursRestants()` - Calcule les jours restants

### 3. ProgressionJournaliere

```java
@Entity
@Table(name = "progression_journaliere")
public class ProgressionJournaliere {
    private Long id;
    private UserProgramme userProgramme;   // Programme suivi
    private LocalDate date;                // Date du jour
    private Integer jourProgramme;         // Ex: Jour 5 sur 30
    private List<Plat> platsConsommes;    // Plats consommés ce jour
    private List<ActiviteSportive> activitesRealisees; // Activités réalisées
    private Double poidsJour;              // Poids du jour
    private String notes;                  // Notes personnelles
    private String statutJour;             // "COMPLETE", "PARTIEL", "NON_FAIT"
    private Integer scoreJour;             // Score 0-100
    private Integer caloriesConsommees;    // Calories totales consommées
}
```

**Relations:**
- **N:M avec Plat** via `progression_plats_consommes`
- **N:M avec ActiviteSportive** via `progression_activites_realisees`

### 4. Plat

```java
@Entity
@Table(name = "plats")
public class Plat {
    private Long id;
    private String nom;                    // "Omelette aux légumes"
    private String description;            // Description de la recette
    private List<String> ingredients;      // Liste des ingrédients
    private Integer calories;              // Calories par portion
    private String categorie;              // "PETIT_DEJEUNER", "DEJEUNER", "DINER", "COLLATION"
    private String imageUrl;               // Image du plat
    private Integer tempsPreparation;      // Temps en minutes
}
```

### 5. ActiviteSportive

```java
@Entity
@Table(name = "activites_sportives")
public class ActiviteSportive {
    private Long id;
    private String nom;                    // "Course à pied débutant"
    private String description;            // Description de l'exercice
    private Integer dureeMinutes;          // Durée en minutes
    private Integer caloriesBrulees;       // Calories brûlées
    private String niveau;                 // "DEBUTANT", "INTERMEDIAIRE", "AVANCE"
    private String type;                   // "CARDIO", "MUSCULATION", "YOGA", "STRETCHING", "HIIT"
    private String videoUrl;               // URL de la vidéo explicative
    private String imageUrl;               // Image de l'activité
}
```

---

## 🔌 APIs Disponibles

### 1. 📋 Gestion des Programmes

#### GET `/api/programmes` - Liste tous les programmes
```http
GET /api/programmes
Authorization: Bearer {token}
```

**Response:**
```json
[
  {
    "id": 1,
    "nom": "Programme Perte de Poids 30 jours",
    "description": "Programme complet pour perdre du poids sainement",
    "dureeJours": 30,
    "objectif": "PERTE_POIDS",
    "imageUrl": "https://example.com/programme1.jpg",
    "plats": [
      {
        "id": 1,
        "nom": "Omelette aux légumes",
        "calories": 250,
        "categorie": "PETIT_DEJEUNER"
      }
    ],
    "activites": [
      {
        "id": 1,
        "nom": "Course à pied débutant",
        "dureeMinutes": 30,
        "caloriesBrulees": 300,
        "niveau": "DEBUTANT",
        "type": "CARDIO"
      }
    ],
    "conseils": [
      "Buvez au moins 2 litres d'eau par jour",
      "Évitez les aliments transformés"
    ]
  }
]
```

#### GET `/api/programmes/{id}` - Détails d'un programme
```http
GET /api/programmes/1
Authorization: Bearer {token}
```

#### POST `/api/programmes/assigner` - Assigner un programme à l'utilisateur
```http
POST /api/programmes/assigner
Authorization: Bearer {token}
Content-Type: application/json

{
  "programmeId": 1,
  "dateDebut": "2025-01-01",
  "poidsDebut": 75.5,
  "poidsObjectif": 70.0
}
```

**Response:**
```json
{
  "id": 1,
  "user": {
    "id": 1,
    "nom": "Dupont",
    "prenom": "Jean"
  },
  "programme": {
    "id": 1,
    "nom": "Programme Perte de Poids 30 jours"
  },
  "dateDebut": "2025-01-01",
  "dateFinPrevue": "2025-01-31",
  "statut": "EN_COURS",
  "poidsDebut": 75.5,
  "poidsActuel": 75.5,
  "poidsObjectif": 70.0,
  "jourActuel": 1,
  "joursRestants": 29
}
```

### 2. 📊 Suivi du Programme Actuel

#### GET `/api/programmes/actif` - Programme actuel de l'utilisateur
```http
GET /api/programmes/actif
Authorization: Bearer {token}
```

#### GET `/api/programmes/historique` - Historique des programmes
```http
GET /api/programmes/historique
Authorization: Bearer {token}
```

#### GET `/api/programmes/statistiques` - Statistiques globales
```http
GET /api/programmes/statistiques
Authorization: Bearer {token}
```

**Response:**
```json
{
  "programmesTermines": 2,
  "programmesAbandonnes": 1,
  "joursTotal": 90,
  "poidsPerdu": 8.5,
  "caloriesBrulees": 15000,
  "activitesRealisees": 45,
  "scoresMoyens": 85
}
```

### 3. 🎯 Actions sur le Programme

#### PUT `/api/programmes/terminer` - Terminer le programme actuel
```http
PUT /api/programmes/terminer
Authorization: Bearer {token}
```

#### PUT `/api/programmes/pauser` - Mettre en pause
```http
PUT /api/programmes/pauser
Authorization: Bearer {token}
```

#### PUT `/api/programmes/reprendre` - Reprendre le programme
```http
PUT /api/programmes/reprendre
Authorization: Bearer {token}
```

### 4. 📈 Progression Journalière

#### POST `/api/progression/enregistrer` - Enregistrer la progression du jour
```http
POST /api/progression/enregistrer
Authorization: Bearer {token}
Content-Type: application/json

{
  "date": "2025-01-05",
  "platsConsommes": [1, 4, 7, 10],
  "activitesRealisees": [1, 4],
  "poidsJour": 74.8,
  "notes": "Bonne journée, j'ai bien suivi le programme"
}
```

**Response:**
```json
{
  "id": 5,
  "date": "2025-01-05",
  "jourProgramme": 5,
  "platsConsommes": [
    {
      "id": 1,
      "nom": "Omelette aux légumes",
      "calories": 250
    }
  ],
  "activitesRealisees": [
    {
      "id": 1,
      "nom": "Course à pied débutant",
      "caloriesBrulees": 300
    }
  ],
  "poidsJour": 74.8,
  "notes": "Bonne journée, j'ai bien suivi le programme",
  "statutJour": "COMPLETE",
  "scoreJour": 95,
  "caloriesConsommees": 1200
}
```

#### GET `/api/progression/historique` - Historique de progression
```http
GET /api/progression/historique
Authorization: Bearer {token}
```

#### GET `/api/progression/aujourd-hui` - Progression du jour
```http
GET /api/progression/aujourd-hui
Authorization: Bearer {token}
```

### 5. 🍽️ Gestion des Plats

#### GET `/api/plats` - Liste tous les plats
```http
GET /api/plats
Authorization: Bearer {token}
```

#### GET `/api/plats/categorie/{categorie}` - Plats par catégorie
```http
GET /api/plats/categorie/PETIT_DEJEUNER
Authorization: Bearer {token}
```

### 6. 💪 Gestion des Activités

#### GET `/api/activites` - Liste toutes les activités
```http
GET /api/activites
Authorization: Bearer {token}
```

#### GET `/api/activites/type/{type}` - Activités par type
```http
GET /api/activites/type/CARDIO
Authorization: Bearer {token}
```

#### GET `/api/activites/niveau/{niveau}` - Activités par niveau
```http
GET /api/activites/niveau/DEBUTANT
Authorization: Bearer {token}
```

---

## 📱 Flux d'Utilisation Mobile

### Scénario Complet: Utilisateur suit un programme

#### 1. Découverte et Sélection
```
User ouvre l'app
    ↓
Écran "Programmes disponibles"
    ├── Liste des programmes avec images
    ├── Filtres par objectif (Perte poids, Prise masse, etc.)
    └── Détails de chaque programme
    ↓
User clique sur "Programme Perte de Poids 30 jours"
    ↓
Écran détaillé du programme
    ├── Description complète
    ├── Liste des plats inclus
    ├── Liste des activités incluses
    ├── Conseils du programme
    └── Bouton "Commencer ce programme"
```

#### 2. Assignation du Programme
```
User clique "Commencer ce programme"
    ↓
Formulaire d'assignation
    ├── Date de début (par défaut: aujourd'hui)
    ├── Poids actuel
    ├── Objectif de poids
    └── Bouton "Démarrer"
    ↓
API: POST /api/programmes/assigner
    ↓
Programme assigné avec succès
    ↓
Redirection vers "Mon Programme"
```

#### 3. Suivi Quotidien
```
Écran "Mon Programme" (Dashboard)
├── 📊 Résumé du jour
│   ├── Jour X sur Y
│   ├── Poids actuel vs objectif
│   ├── Score du jour
│   └── Progression visuelle
├── 🍽️ Section Nutrition
│   ├── "Mes repas du jour"
│   ├── Plats recommandés pour aujourd'hui
│   ├── Calories consommées / objectif
│   └── Bouton "Marquer comme consommé"
├── 💪 Section Activités
│   ├── "Mes exercices du jour"
│   ├── Activités recommandées pour aujourd'hui
│   ├── Calories brûlées
│   └── Bouton "Marquer comme réalisé"
└── 📝 Section Notes
    ├── Poids du jour
    ├── Notes personnelles
    └── Bouton "Sauvegarder"
```

#### 4. Enregistrement de Progression
```
User marque des plats comme consommés
    ↓
User marque des activités comme réalisées
    ↓
User saisit son poids et des notes
    ↓
API: POST /api/progression/enregistrer
    ↓
Calcul automatique:
    ├── Calories totales consommées
    ├── Calories brûlées
    ├── Score du jour (basé sur le respect du programme)
    └── Mise à jour du statut
    ↓
Affichage des résultats et encouragements
```

#### 5. Suivi Long Terme
```
Écran "Historique"
├── 📈 Graphiques de progression
│   ├── Évolution du poids
│   ├── Calories par jour
│   ├── Activités réalisées
│   └── Scores quotidiens
├── 📅 Calendrier de suivi
│   ├── Jours complets (vert)
│   ├── Jours partiels (orange)
│   └── Jours manqués (rouge)
└── 🏆 Statistiques globales
    ├── Programmes terminés
    ├── Poids perdu total
    ├── Calories brûlées total
    └── Badges obtenus
```

---

## 🎯 Logique Métier Importante

### Calcul du Score Quotidien

```java
public Integer calculerScoreJour(ProgressionJournaliere progression) {
    int score = 0;
    
    // Plats consommés (40% du score)
    int platsRecommandes = getPlatsDuJour(progression.getJourProgramme()).size();
    int platsConsommes = progression.getPlatsConsommes().size();
    score += (platsConsommes * 40) / platsRecommandes;
    
    // Activités réalisées (40% du score)
    int activitesRecommandees = getActivitesDuJour(progression.getJourProgramme()).size();
    int activitesRealisees = progression.getActivitesRealisees().size();
    score += (activitesRealisees * 40) / activitesRecommandees;
    
    // Poids enregistré (20% du score)
    if (progression.getPoidsJour() != null) {
        score += 20;
    }
    
    return Math.min(score, 100);
}
```

### Statuts des Programmes

- **EN_COURS** - Programme actuellement suivi
- **TERMINE** - Programme terminé avec succès
- **ABANDONNE** - Programme arrêté avant la fin
- **PAUSE** - Programme temporairement suspendu

### Statuts des Jours

- **COMPLETE** - Toutes les activités et plats du jour réalisés
- **PARTIEL** - Quelques éléments réalisés
- **NON_FAIT** - Rien de réalisé ce jour

---

## 🔒 Sécurité et Permissions

### Règles d'Accès

1. **Programmes publics** - Tous les utilisateurs peuvent voir la liste
2. **UserProgramme** - Seul le propriétaire peut voir/modifier
3. **ProgressionJournaliere** - Seul le propriétaire peut voir/modifier
4. **Statistiques** - Seul l'utilisateur peut voir ses propres stats

### Validation des Données

```java
// Validation lors de l'assignation d'un programme
- dateDebut ne peut pas être dans le passé
- poidsDebut doit être > 0
- poidsObjectif doit être > 0
- Un utilisateur ne peut avoir qu'un seul programme EN_COURS

// Validation lors de l'enregistrement de progression
- date doit correspondre à un jour du programme
- platsConsommes doivent exister
- activitesRealisees doivent exister
- poidsJour doit être > 0
```

---

## 📊 Base de Données - Tables Principales

### Tables Entités
```sql
-- Programmes génériques
programmes (id, nom, description, duree_jours, objectif, image_url)

-- Plats
plats (id, nom, description, calories, categorie, temps_preparation, image_url)

-- Activités sportives
activites_sportives (id, nom, description, duree_minutes, calories_brulees, niveau, type, video_url, image_url)

-- Programmes assignés aux utilisateurs
user_programmes (id, user_id, programme_id, date_debut, date_fin_prevue, statut, poids_debut, poids_actuel, poids_objectif, date_fin)

-- Progression quotidienne
progression_journaliere (id, user_programme_id, date, jour_programme, poids_jour, notes, statut_jour, score_jour, calories_consommees)
```

### Tables de Liaison
```sql
-- Plats inclus dans les programmes
programme_plats (programme_id, plat_id)

-- Activités incluses dans les programmes
programme_activites (programme_id, activite_id)

-- Conseils des programmes
programme_conseils (programme_id, conseil)

-- Ingrédients des plats
plat_ingredients (plat_id, ingredient)

-- Plats consommés par jour
progression_plats_consommes (progression_id, plat_id)

-- Activités réalisées par jour
progression_activites_realisees (progression_id, activite_id)
```

---

## 🚀 Résumé pour l'Équipe Frontend

### Ce que vous devez implémenter:

#### 1. **Écrans Principaux**
- 📋 Liste des programmes disponibles
- 🔍 Détails d'un programme
- 🎯 Assignation d'un programme
- 📊 Dashboard "Mon Programme"
- 📈 Historique et statistiques
- 📝 Enregistrement quotidien

#### 2. **APIs à Intégrer**
- **6 endpoints programmes** (liste, détails, assigner, actif, historique, statistiques)
- **3 endpoints progression** (enregistrer, historique, aujourd'hui)
- **2 endpoints plats** (liste, par catégorie)
- **3 endpoints activités** (liste, par type, par niveau)

#### 3. **Fonctionnalités Clés**
- Sélection multiple de plats/activités
- Calcul automatique des calories
- Graphiques de progression
- Système de scores et badges
- Notifications de rappel

#### 4. **Modèles Kotlin Nécessaires**
```kotlin
data class Programme(...)
data class UserProgramme(...)
data class ProgressionJournaliere(...)
data class Plat(...)
data class ActiviteSportive(...)
```

---

## 🎉 Conclusion

Le système des programmes HealthyApp est **complet et fonctionnel**:

✅ **Architecture solide** avec relations bien définies  
✅ **APIs complètes** pour toutes les fonctionnalités  
✅ **Logique métier** robuste avec calculs automatiques  
✅ **Sécurité** et validation des données  
✅ **Évolutivité** pour ajouter de nouveaux programmes  

L'utilisateur peut facilement **découvrir**, **commencer** et **suivre** un programme avec un suivi quotidien détaillé et des statistiques motivantes !

**Bon développement! 🚀**