# 📚 Documentation API - Système de Programme et Évolution Utilisateur

## 🎯 Vue d'ensemble

Ce document décrit le nouveau système de gestion des programmes et du suivi de l'évolution des utilisateurs. Chaque utilisateur peut s'inscrire à un programme, suivre sa progression quotidienne, et consulter ses statistiques détaillées.

---

## 📊 Concepts Clés

### 1. **UserProgramme**
Représente l'inscription d'un utilisateur à un programme spécifique.

### 2. **ProgressionJournaliere**
Enregistre les actions quotidiennes de l'utilisateur (repas, activités, poids).

### 3. **Statistiques**
Calcul automatique de la progression basé sur 4 critères:
- **Taux de complétion** (40%) - Jours complétés / Total jours
- **Assiduité aux repas** (30%) - Plats consommés / Plats prévus
- **Assiduité aux activités** (20%) - Activités réalisées / Activités prévues
- **Évolution physique** (10%) - Progression vers l'objectif de poids

### 4. **Badges**
Système de gamification pour motiver l'utilisateur:
- 🔥 **Débutant**: 7 jours consécutifs
- ⭐ **Régulier**: 14 jours consécutifs
- 🏆 **Champion**: 30 jours consécutifs
- 💪 **Sportif**: 20 activités complétées
- 🥗 **Nutritionniste**: 50 plats consommés
- 🎯 **Objectif Atteint**: Programme terminé

---

## 🔐 Authentification

Toutes les requêtes nécessitent un token JWT dans l'en-tête:
```
Authorization: Bearer {votre_token_jwt}
```

---

## 📡 Endpoints API

### 1. Assigner un Programme à l'Utilisateur

**Endpoint:** `POST /api/programmes/assigner`

**Description:** Inscrit l'utilisateur à un nouveau programme.

**Headers:**
```
Authorization: Bearer {token}
Content-Type: application/json
```

**Request Body:**
```typescript
{
  programmeId: number;      // Obligatoire - ID du programme
  poidsDebut?: number;      // Optionnel - Poids de départ (kg)
  poidsObjectif?: number;   // Optionnel - Poids objectif (kg)
  dateDebut?: string;       // Optionnel - Date de début (YYYY-MM-DD), défaut: aujourd'hui
}
```

**Exemple Request:**
```json
{
  "programmeId": 1,
  "poidsDebut": 80.5,
  "poidsObjectif": 75.0,
  "dateDebut": "2024-01-15"
}
```

**Response Success (201 Created):**
```typescript
{
  id: number;
  user: User;
  programme: Programme;
  dateDebut: string;
  dateFinPrevue: string;
  statut: string;           // "EN_COURS"
  poidsDebut: number;
  poidsActuel: number;
  poidsObjectif: number;
}
```

**Response Error (400 Bad Request):**
```json
{
  "message": "Vous avez déjà un programme en cours"
}
```

---

### 2. Obtenir le Programme Actif

**Endpoint:** `GET /api/programmes/actif`

**Description:** Récupère le programme actuellement en cours de l'utilisateur.

**Headers:**
```
Authorization: Bearer {token}
```

**Response Success (200 OK):**
```json
{
  "id": 1,
  "user": { ... },
  "programme": {
    "id": 1,
    "nom": "Programme Perte de Poids 30 jours",
    "description": "...",
    "dureeJours": 30,
    "objectif": "PERTE_POIDS",
    "plats": [...],
    "activites": [...],
    "conseils": [...]
  },
  "dateDebut": "2024-01-15",
  "dateFinPrevue": "2024-02-14",
  "statut": "EN_COURS",
  "poidsDebut": 80.5,
  "poidsActuel": 78.2,
  "poidsObjectif": 75.0
}
```

**Response Error (404 Not Found):**
```json
{
  "message": "Aucun programme actif trouvé"
}
```

---

### 3. Obtenir les Statistiques Complètes

**Endpoint:** `GET /api/programmes/statistiques`

**Description:** Récupère toutes les statistiques de progression de l'utilisateur.

**Headers:**
```
Authorization: Bearer {token}
```

**Response Success (200 OK):**
```typescript
{
  // Progression globale
  progressionGlobale: number;      // 0-100% - Score total
  tauxCompletion: number;          // 0-100% - Jours complétés
  tauxRepas: number;               // 0-100% - Assiduité repas
  tauxActivites: number;           // 0-100% - Assiduité activités
  evolutionPhysique: number;       // 0-100% - Progression poids
  
  // Streak et engagement
  streakActuel: number;            // Jours consécutifs actuels
  meilleurStreak: number;          // Meilleur streak atteint
  joursActifs: number;             // Total jours actifs
  
  // Progression dans le programme
  jourActuel: number;              // Ex: 15
  joursTotal: number;              // Ex: 30
  joursRestants: number;           // Ex: 15
  
  // Évolution du poids
  poidsDebut: number;              // Ex: 80.5
  poidsActuel: number;             // Ex: 78.2
  poidsObjectif: number;           // Ex: 75.0
  evolutionPoids: number;          // Ex: -2.3 (kg perdus)
  
  // Statistiques d'activité
  caloriesMoyennes: number;        // Calories moyennes/jour
  totalPlatsConsommes: number;     // Total plats consommés
  totalActivitesRealisees: number; // Total activités réalisées
  
  // Badges obtenus
  badges: Badge[];
}
```

**Exemple Response:**
```json
{
  "progressionGlobale": 67,
  "tauxCompletion": 80,
  "tauxRepas": 70,
  "tauxActivites": 60,
  "evolutionPhysique": 46,
  
  "streakActuel": 5,
  "meilleurStreak": 8,
  "joursActifs": 12,
  
  "jourActuel": 15,
  "joursTotal": 30,
  "joursRestants": 15,
  
  "poidsDebut": 80.5,
  "poidsActuel": 78.2,
  "poidsObjectif": 75.0,
  "evolutionPoids": -2.3,
  
  "caloriesMoyennes": 1850,
  "totalPlatsConsommes": 35,
  "totalActivitesRealisees": 18,
  
  "badges": [
    {
      "id": 1,
      "nom": "DEBUTANT",
      "titre": "Débutant",
      "description": "7 jours consécutifs complétés!",
      "icone": "🔥",
      "dateObtention": "2024-01-22T10:30:00"
    }
  ]
}
```

---

### 4. Enregistrer la Progression Quotidienne

**Endpoint:** `POST /api/progression/enregistrer`

**Description:** Enregistre les actions de l'utilisateur pour une journée.

**Headers:**
```
Authorization: Bearer {token}
Content-Type: application/json
```

**Request Body:**
```typescript
{
  date?: string;           // Optionnel - Date (YYYY-MM-DD), défaut: aujourd'hui
  platIds?: number[];      // Optionnel - IDs des plats consommés
  activiteIds?: number[];  // Optionnel - IDs des activités réalisées
  poidsJour?: number;      // Optionnel - Poids du jour (kg)
  notes?: string;          // Optionnel - Notes personnelles
}
```

**Exemple Request:**
```json
{
  "date": "2024-01-20",
  "platIds": [1, 5, 12],
  "activiteIds": [3, 7],
  "poidsJour": 78.2,
  "notes": "Bonne journée, je me sens en forme!"
}
```

**Response Success (201 Created):**
```json
{
  "id": 45,
  "userProgramme": { ... },
  "date": "2024-01-20",
  "jourProgramme": 6,
  "platsConsommes": [...],
  "activitesRealisees": [...],
  "poidsJour": 78.2,
  "notes": "Bonne journée, je me sens en forme!",
  "statutJour": "COMPLETE",
  "scoreJour": 85,
  "caloriesConsommees": 1820
}
```

---

### 5. Obtenir l'Historique de Progression

**Endpoint:** `GET /api/progression/historique`

**Description:** Récupère toutes les progressions journalières de l'utilisateur.

**Headers:**
```
Authorization: Bearer {token}
```

**Response Success (200 OK):**
```json
[
  {
    "id": 45,
    "date": "2024-01-20",
    "jourProgramme": 6,
    "statutJour": "COMPLETE",
    "scoreJour": 85,
    "caloriesConsommees": 1820,
    "poidsJour": 78.2
  },
  {
    "id": 44,
    "date": "2024-01-19",
    "jourProgramme": 5,
    "statutJour": "PARTIEL",
    "scoreJour": 60,
    "caloriesConsommees": 1650,
    "poidsJour": 78.5
  }
]
```

---

### 6. Obtenir la Progression du Jour

**Endpoint:** `GET /api/progression/aujourd-hui`

**Description:** Récupère la progression de la journée en cours.

**Headers:**
```
Authorization: Bearer {token}
```

**Response Success (200 OK):**
```json
{
  "id": 45,
  "date": "2024-01-20",
  "jourProgramme": 6,
  "platsConsommes": [...],
  "activitesRealisees": [...],
  "statutJour": "PARTIEL",
  "scoreJour": 45,
  "caloriesConsommees": 900
}
```

**Si aucune progression:**
```json
{
  "message": "Aucune progression enregistrée aujourd'hui"
}
```

---

### 7. Obtenir l'Historique des Programmes

**Endpoint:** `GET /api/programmes/historique`

**Description:** Récupère tous les programmes de l'utilisateur (en cours, terminés, abandonnés).

**Headers:**
```
Authorization: Bearer {token}
```

**Response Success (200 OK):**
```json
[
  {
    "id": 2,
    "programme": { ... },
    "dateDebut": "2024-01-15",
    "dateFinPrevue": "2024-02-14",
    "statut": "EN_COURS",
    "poidsDebut": 80.5,
    "poidsActuel": 78.2
  },
  {
    "id": 1,
    "programme": { ... },
    "dateDebut": "2023-11-01",
    "dateFin": "2023-12-01",
    "statut": "TERMINE",
    "poidsDebut": 85.0,
    "poidsActuel": 80.5
  }
]
```

---

### 8. Terminer un Programme

**Endpoint:** `PUT /api/programmes/terminer`

**Description:** Marque le programme actif comme terminé.

**Headers:**
```
Authorization: Bearer {token}
```

**Response Success (200 OK):**
```json
{
  "message": "Programme terminé avec succès"
}
```

---

### 9. Mettre en Pause un Programme

**Endpoint:** `PUT /api/programmes/pauser`

**Description:** Met le programme actif en pause.

**Headers:**
```
Authorization: Bearer {token}
```

**Response Success (200 OK):**
```json
{
  "message": "Programme mis en pause"
}
```

---

### 10. Reprendre un Programme

**Endpoint:** `PUT /api/programmes/reprendre`

**Description:** Reprend un programme en pause.

**Headers:**
```
Authorization: Bearer {token}
```

**Response Success (200 OK):**
```json
{
  "message": "Programme repris"
}
```

---

## 📱 Modèles TypeScript pour Frontend

```typescript
// types/programme.types.ts

export interface Programme {
  id: number;
  nom: string;
  description: string;
  dureeJours: number;
  objectif: string;
  plats: Plat[];
  activites: ActiviteSportive[];
  conseils: string[];
  imageUrl?: string;
}

export interface UserProgramme {
  id: number;
  user: User;
  programme: Programme;
  dateDebut: string;
  dateFinPrevue: string;
  statut: 'EN_COURS' | 'TERMINE' | 'ABANDONNE' | 'PAUSE';
  poidsDebut?: number;
  poidsActuel?: number;
  poidsObjectif?: number;
  dateFin?: string;
}

export interface ProgressionJournaliere {
  id: number;
  userProgramme: UserProgramme;
  date: string;
  jourProgramme: number;
  platsConsommes: Plat[];
  activitesRealisees: ActiviteSportive[];
  poidsJour?: number;
  notes?: string;
  statutJour: 'COMPLETE' | 'PARTIEL' | 'NON_FAIT';
  scoreJour: number;
  caloriesConsommees?: number;
}

export interface Statistiques {
  progressionGlobale: number;
  tauxCompletion: number;
  tauxRepas: number;
  tauxActivites: number;
  evolutionPhysique: number;
  
  streakActuel: number;
  meilleurStreak: number;
  joursActifs: number;
  
  jourActuel: number;
  joursTotal: number;
  joursRestants: number;
  
  poidsDebut?: number;
  poidsActuel?: number;
  poidsObjectif?: number;
  evolutionPoids?: number;
  
  caloriesMoyennes: number;
  totalPlatsConsommes: number;
  totalActivitesRealisees: number;
  
  badges: Badge[];
}

export interface Badge {
  id: number;
  nom: string;
  titre: string;
  description: string;
  icone: string;
  dateObtention: string;
}

export interface ActiviteSportive {
  id: number;
  nom: string;
  description: string;
  dureeMinutes: number;
  caloriesBrulees: number;
  niveau: 'DEBUTANT' | 'INTERMEDIAIRE' | 'AVANCE';
  type: 'CARDIO' | 'MUSCULATION' | 'YOGA' | 'STRETCHING' | 'HIIT';
  videoUrl?: string;
  imageUrl?: string;
}

export interface Plat {
  id: number;
  nom: string;
  description: string;
  ingredients: string[];
  calories: number;
  categorie: 'PETIT_DEJEUNER' | 'DEJEUNER' | 'DINER' | 'COLLATION';
  imageUrl?: string;
  tempsPreparation: number;
}
```

---

## 🎨 Exemples d'Intégration React

### Service API

```typescript
// services/programmeService.ts
import axios from 'axios';

const API_URL = 'http://localhost:8081/api';

const getAuthHeader = () => {
  const token = localStorage.getItem('token');
  return { Authorization: `Bearer ${token}` };
};

export const programmeService = {
  // Assigner un programme
  assignerProgramme: async (data: {
    programmeId: number;
    poidsDebut?: number;
    poidsObjectif?: number;
    dateDebut?: string;
  }) => {
    const response = await axios.post(
      `${API_URL}/programmes/assigner`,
      data,
      { headers: getAuthHeader() }
    );
    return response.data;
  },

  // Obtenir le programme actif
  getProgrammeActif: async () => {
    const response = await axios.get(
      `${API_URL}/programmes/actif`,
      { headers: getAuthHeader() }
    );
    return response.data;
  },

  // Obtenir les statistiques
  getStatistiques: async () => {
    const response = await axios.get(
      `${API_URL}/programmes/statistiques`,
      { headers: getAuthHeader() }
    );
    return response.data;
  },

  // Enregistrer progression
  enregistrerProgression: async (data: {
    date?: string;
    platIds?: number[];
    activiteIds?: number[];
    poidsJour?: number;
    notes?: string;
  }) => {
    const response = await axios.post(
      `${API_URL}/progression/enregistrer`,
      data,
      { headers: getAuthHeader() }
    );
    return response.data;
  },

  // Obtenir historique
  getHistoriqueProgression: async () => {
    const response = await axios.get(
      `${API_URL}/progression/historique`,
      { headers: getAuthHeader() }
    );
    return response.data;
  },

  // Terminer programme
  terminerProgramme: async () => {
    const response = await axios.put(
      `${API_URL}/programmes/terminer`,
      {},
      { headers: getAuthHeader() }
    );
    return response.data;
  }
};
```

### Composant Dashboard

```typescript
// components/Dashboard.tsx
import React, { useEffect, useState } from 'react';
import { programmeService } from '../services/programmeService';
import { Statistiques, UserProgramme } from '../types/programme.types';

const Dashboard: React.FC = () => {
  const [stats, setStats] = useState<Statistiques | null>(null);
  const [programme, setProgramme] = useState<UserProgramme | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    loadData();
  }, []);

  const loadData = async () => {
    try {
      const [statsData, programmeData] = await Promise.all([
        programmeService.getStatistiques(),
        programmeService.getProgrammeActif()
      ]);
      setStats(statsData);
      setProgramme(programmeData);
    } catch (error) {
      console.error('Erreur:', error);
    } finally {
      setLoading(false);
    }
  };

  if (loading) return <div>Chargement...</div>;
  if (!stats || !programme) return <div>Aucun programme actif</div>;

  return (
    <div className="dashboard">
      {/* En-tête du programme */}
      <div className="programme-header">
        <h1>{programme.programme.nom}</h1>
        <p>Jour {stats.jourActuel} / {stats.joursTotal}</p>
      </div>

      {/* Barre de progression */}
      <div className="progress-bar">
        <div 
          className="progress-fill" 
          style={{ width: `${stats.progressionGlobale}%` }}
        >
          {stats.progressionGlobale}%
        </div>
      </div>

      {/* Statistiques principales */}
      <div className="stats-grid">
        <div className="stat-card">
          <h3>🔥 Streak</h3>
          <p className="stat-value">{stats.streakActuel} jours</p>
        </div>
        
        <div className="stat-card">
          <h3>⚖️ Poids</h3>
          <p className="stat-value">{stats.poidsActuel} kg</p>
          <p className="stat-detail">
            {stats.evolutionPoids > 0 ? '-' : '+'}{Math.abs(stats.evolutionPoids)} kg
          </p>
        </div>
        
        <div className="stat-card">
          <h3>🍽️ Repas</h3>
          <p className="stat-value">{stats.tauxRepas}%</p>
        </div>
        
        <div className="stat-card">
          <h3>💪 Activités</h3>
          <p className="stat-value">{stats.tauxActivites}%</p>
        </div>
      </div>

      {/* Badges */}
      <div className="badges-section">
        <h2>Badges Obtenus</h2>
        <div className="badges-grid">
          {stats.badges.map(badge => (
            <div key={badge.id} className="badge">
              <span className="badge-icon">{badge.icone}</span>
              <h4>{badge.titre}</h4>
              <p>{badge.description}</p>
            </div>
          ))}
        </div>
      </div>

      {/* Graphique d'évolution du poids */}
      <div className="weight-chart">
        <h2>Évolution du Poids</h2>
        {/* Intégrer un graphique ici (Chart.js, Recharts, etc.) */}
      </div>
    </div>
  );
};

export default Dashboard;
```

### Composant Enregistrement Quotidien

```typescript
// components/EnregistrementJournalier.tsx
import React, { useState } from 'react';
import { programmeService } from '../services/programmeService';

const EnregistrementJournalier: React.FC = () => {
  const [formData, setFormData] = useState({
    platIds: [] as number[],
    activiteIds: [] as number[],
    poidsJour: '',
    notes: ''
  });

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    
    try {
      await programmeService.enregistrerProgression({
        platIds: formData.platIds,
        activiteIds: formData.activiteIds,
        poidsJour: formData.poidsJour ? parseFloat(formData.poidsJour) : undefined,
        notes: formData.notes
      });
      
      alert('Progression enregistrée avec succès!');
      // Réinitialiser le formulaire ou rediriger
    } catch (error) {
      console.error('Erreur:', error);
      alert('Erreur lors de l\'enregistrement');
    }
  };

  return (
    <form onSubmit={handleSubmit} className="enregistrement-form">
      <h2>Enregistrer ma journée</h2>
      
      <div className="form-group">
        <label>Plats consommés</label>
        {/* Liste de checkboxes pour les plats */}
      </div>
      
      <div className="form-group">
        <label>Activités réalisées</label>
        {/* Liste de checkboxes pour les activités */}
      </div>
      
      <div className="form-group">
        <label>Poids du jour (kg)</label>
        <input
          type="number"
          step="0.1"
          value={formData.poidsJour}
          onChange={(e) => setFormData({...formData, poidsJour: e.target.value})}
          placeholder="Ex: 78.5"
        />
      </div>
      
      <div className="form-group">
        <label>Notes</label>
        <textarea
          value={formData.notes}
          onChange={(e) => setFormData({...formData, notes: e.target.value})}
          placeholder="Comment vous sentez-vous aujourd'hui?"
          rows={4}
        />
      </div>
      
      <button type="submit">Enregistrer</button>
    </form>
  );
};

export default EnregistrementJournalier;
```

---

## 🎯 Recommandations UI/UX

### Dashboard Principal
1. **Carte Programme** - Afficher le programme actif avec barre de progression
2. **Statistiques Clés** - 4 cartes: Streak, Poids, Repas, Activités
3. **Graphique Poids** - Courbe d'évolution du poids
4. **Badges** - Grille des badges obtenus et à débloquer
5. **Calendrier** - Vue mensuelle avec jours complétés colorés

### Page Enregistrement Quotidien
1. **Checklist Repas** - Cocher les plats consommés
2. **Checklist Activités** - Cocher les activités réalisées
3. **Input Poids** - Champ numérique avec validation
4. **Zone Notes** - Textarea pour commentaires
5. **Bouton Validation** - Enregistrer avec feedback visuel

### Page Statistiques
1. **Graphique Progression** - Ligne du temps avec score quotidien
2. **Graphique Poids** - Courbe avec objectif
3. **Répartition** - Diagramme circulaire repas/activités
4. **Historique** - Liste des 30 derniers jours

---

## 🚀 Flux Utilisateur Recommandé

1. **Inscription** → Créer compte
2. **Profil** → Renseigner taille, poids, objectif
3. **Choix Programme** → Sélectionner un programme adapté
4. **Démarrage** → Assigner le programme
5. **Quotidien** → Enregistrer repas et activités chaque jour
6. **Suivi** → Consulter statistiques et progression
7. **Badges** → Débloquer des récompenses
8. **Fin** → Terminer le programme et en choisir un nouveau

---

## ⚠️ Notes Importantes

1. **Un seul programme actif** - L'utilisateur ne peut avoir qu'un programme "EN_COURS" à la fois
2. **Calcul automatique** - Les statistiques sont calculées automatiquement
3. **Badges automatiques** - Les badges sont attribués automatiquement selon les critères
4. **Historique conservé** - Tous les programmes terminés restent accessibles
5. **Pause possible** - L'utilisateur peut mettre en pause et reprendre

---

## 🔄 Statuts Possibles

### UserProgramme
- `EN_COURS` - Programme actif
- `TERMINE` - Programme complété
- `ABANDONNE` - Programme abandonné
- `PAUSE` - Programme en pause

### ProgressionJournaliere
- `COMPLETE` - Journée complète (score ≥ 80%)
- `PARTIEL` - Journée partielle (30% ≤ score < 80%)
- `NON_FAIT` - Journée non complétée (score < 30%)

---

## 📞 Support

Pour toute question sur l'intégration, contactez l'équipe backend.

**Base URL:** `http://localhost:8081`

**Version API:** 1.0

**Dernière mise à jour:** Janvier 2024
