# Documentation API - Application Healthy

## Base URL
```
http://localhost:8081
```

---

## 📋 ENDPOINTS PLATS HEALTHY

### 1. Récupérer tous les plats
```
GET /api/plats
```
**Headers:** `Authorization: Bearer {token}`

**Response (200 OK):**
```json
[
  {
    "id": 1,
    "nom": "Salade César Healthy",
    "description": "Mélanger la laitue romaine avec le poulet grillé, ajouter les tomates cerises et le parmesan. Assaisonner avec la vinaigrette légère.",
    "ingredients": [
      "200g de laitue romaine",
      "150g de poulet grillé",
      "50g de parmesan râpé",
      "10 tomates cerises",
      "2 cuillères à soupe de vinaigrette légère"
    ],
    "calories": 350,
    "categorie": "dejeuner",
    "imageUrl": "https://example.com/salade-cesar.jpg",
    "tempsPreparation": 15
  }
]
```

---

### 2. Récupérer un plat par ID
```
GET /api/plats/{id}
```
**Headers:** `Authorization: Bearer {token}`

**Response (200 OK):**
```json
{
  "id": 1,
  "nom": "Salade César Healthy",
  "description": "Mélanger la laitue romaine avec le poulet grillé...",
  "ingredients": ["200g de laitue romaine", "150g de poulet grillé"],
  "calories": 350,
  "categorie": "dejeuner",
  "imageUrl": "https://example.com/salade-cesar.jpg",
  "tempsPreparation": 15
}
```

---

### 3. Récupérer les plats par catégorie
```
GET /api/plats/categorie/{categorie}
```
**Catégories disponibles:** `petit-dejeuner`, `dejeuner`, `diner`, `collation`

**Headers:** `Authorization: Bearer {token}`

**Exemple:** `GET /api/plats/categorie/dejeuner`

---

### 4. Créer un nouveau plat
```
POST /api/plats
```
**Headers:** 
- `Authorization: Bearer {token}`
- `Content-Type: application/json`

**Request Body:**
```json
{
  "nom": "Bowl Buddha Végétarien",
  "description": "Disposer le quinoa dans un bol, ajouter les légumes rôtis, l'avocat et les pois chiches. Arroser de sauce tahini.",
  "ingredients": [
    "150g de quinoa cuit",
    "100g de patate douce rôtie",
    "1/2 avocat",
    "100g de pois chiches",
    "50g de chou kale",
    "2 cuillères à soupe de sauce tahini"
  ],
  "calories": 450,
  "categorie": "dejeuner",
  "imageUrl": "https://example.com/bowl-buddha.jpg",
  "tempsPreparation": 25
}
```

**Response (201 Created):** Retourne le plat créé avec son ID

---

## 🏋️ ENDPOINTS PROGRAMMES HEALTHY

### 5. Récupérer tous les programmes
```
GET /api/programmes
```
**Headers:** `Authorization: Bearer {token}`

**Response (200 OK):**
```json
[
  {
    "id": 1,
    "nom": "Programme Perte de Poids 30 Jours",
    "description": "Programme complet pour perdre du poids sainement en 30 jours",
    "dureeJours": 30,
    "objectif": "perte-poids",
    "plats": [
      {
        "id": 1,
        "nom": "Salade César Healthy",
        "calories": 350,
        "categorie": "dejeuner"
      }
    ],
    "activites": [
      {
        "id": 1,
        "nom": "Course à pied",
        "duree": 30,
        "caloriesBrulees": 300,
        "niveau": "intermediaire"
      }
    ],
    "conseils": [
      "Boire au moins 2 litres d'eau par jour",
      "Dormir 7-8 heures par nuit",
      "Éviter les aliments transformés"
    ],
    "imageUrl": "https://example.com/programme-perte-poids.jpg"
  }
]
```

---

### 6. Récupérer un programme par ID
```
GET /api/programmes/{id}
```
**Headers:** `Authorization: Bearer {token}`

**Response (200 OK):** Retourne le programme complet avec plats, activités et conseils

---

### 7. Récupérer les programmes par objectif
```
GET /api/programmes/objectif/{objectif}
```
**Objectifs disponibles:** `perte-poids`, `prise-masse`, `maintien`, `endurance`

**Headers:** `Authorization: Bearer {token}`

**Exemple:** `GET /api/programmes/objectif/perte-poids`

---

### 8. Créer un nouveau programme
```
POST /api/programmes
```
**Headers:** 
- `Authorization: Bearer {token}`
- `Content-Type: application/json`

**Request Body:**
```json
{
  "nom": "Programme Prise de Masse 60 Jours",
  "description": "Programme intensif pour développer la masse musculaire",
  "dureeJours": 60,
  "objectif": "prise-masse",
  "plats": [],
  "activites": [],
  "conseils": [
    "Consommer 2g de protéines par kg de poids corporel",
    "S'entraîner 4-5 fois par semaine",
    "Privilégier les exercices de force"
  ],
  "imageUrl": "https://example.com/programme-masse.jpg"
}
```

**Response (201 Created):** Retourne le programme créé

---

### 9. Inscrire un utilisateur à un programme
```
POST /api/programmes/{programmeId}/inscrire/{userId}
```
**Headers:** `Authorization: Bearer {token}`

**Exemple:** `POST /api/programmes/1/inscrire/5`

**Response (201 Created):**
```json
{
  "id": 1,
  "user": {
    "id": 5,
    "nom": "Dupont",
    "prenom": "Jean"
  },
  "programme": {
    "id": 1,
    "nom": "Programme Perte de Poids 30 Jours"
  },
  "dateDebut": "2024-11-24",
  "dateFin": null,
  "statut": "en-cours",
  "progression": 0
}
```

---

### 10. Récupérer les programmes d'un utilisateur
```
GET /api/programmes/user/{userId}
```
**Headers:** `Authorization: Bearer {token}`

**Exemple:** `GET /api/programmes/user/5`

**Response (200 OK):**
```json
[
  {
    "id": 1,
    "user": {
      "id": 5,
      "nom": "Dupont",
      "prenom": "Jean"
    },
    "programme": {
      "id": 1,
      "nom": "Programme Perte de Poids 30 Jours",
      "dureeJours": 30,
      "objectif": "perte-poids"
    },
    "dateDebut": "2024-11-24",
    "dateFin": null,
    "statut": "en-cours",
    "progression": 45
  }
]
```

---

### 11. Mettre à jour la progression d'un programme
```
PUT /api/programmes/user-programme/{userProgrammeId}/progression?progression={valeur}
```
**Headers:** `Authorization: Bearer {token}`

**Exemple:** `PUT /api/programmes/user-programme/1/progression?progression=75`

**Response (200 OK):**
```json
{
  "id": 1,
  "user": {
    "id": 5,
    "nom": "Dupont"
  },
  "programme": {
    "id": 1,
    "nom": "Programme Perte de Poids 30 Jours"
  },
  "dateDebut": "2024-11-24",
  "dateFin": null,
  "statut": "en-cours",
  "progression": 75
}
```

**Note:** Si progression >= 100, le statut passe automatiquement à "termine" et dateFin est définie.

---

## 📊 STRUCTURE DES DONNÉES

### Plat
```typescript
interface Plat {
  id: number;
  nom: string;
  description: string;              // Recette détaillée
  ingredients: string[];            // Liste des ingrédients
  calories: number;
  categorie: string;                // petit-dejeuner, dejeuner, diner, collation
  imageUrl: string;
  tempsPreparation: number;         // en minutes
}
```

### Programme
```typescript
interface Programme {
  id: number;
  nom: string;
  description: string;
  dureeJours: number;
  objectif: string;                 // perte-poids, prise-masse, maintien, endurance
  plats: Plat[];                    // Plats recommandés
  activites: ActiviteSportive[];    // Activités sportives
  conseils: string[];               // Liste de conseils
  imageUrl: string;
}
```

### ActiviteSportive
```typescript
interface ActiviteSportive {
  id: number;
  nom: string;
  description: string;
  duree: number;                    // en minutes
  caloriesBrulees: number;
  niveau: string;                   // debutant, intermediaire, avance
  videoUrl: string;
}
```

### UserProgramme
```typescript
interface UserProgramme {
  id: number;
  user: User;
  programme: Programme;
  dateDebut: string;                // Format: "YYYY-MM-DD"
  dateFin: string | null;
  statut: string;                   // en-cours, termine, abandonne
  progression: number;              // 0-100
}
```

---

## 🔐 AUTHENTIFICATION

Toutes les routes (sauf `/api/auth/**`) nécessitent un token JWT dans l'en-tête:
```
Authorization: Bearer {votre_token_jwt}
```

---

## 📝 EXEMPLES D'UTILISATION FRONTEND

### Récupérer et afficher tous les plats
```javascript
const fetchPlats = async () => {
  const token = localStorage.getItem('token');
  
  const response = await fetch('http://localhost:8081/api/plats', {
    headers: {
      'Authorization': `Bearer ${token}`
    }
  });
  
  const plats = await response.json();
  console.log(plats);
};
```

### Inscrire un utilisateur à un programme
```javascript
const inscrireAuProgramme = async (userId, programmeId) => {
  const token = localStorage.getItem('token');
  
  const response = await fetch(
    `http://localhost:8081/api/programmes/${programmeId}/inscrire/${userId}`,
    {
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${token}`
      }
    }
  );
  
  const userProgramme = await response.json();
  console.log('Inscription réussie:', userProgramme);
};
```

### Mettre à jour la progression
```javascript
const updateProgression = async (userProgrammeId, progression) => {
  const token = localStorage.getItem('token');
  
  const response = await fetch(
    `http://localhost:8081/api/programmes/user-programme/${userProgrammeId}/progression?progression=${progression}`,
    {
      method: 'PUT',
      headers: {
        'Authorization': `Bearer ${token}`
      }
    }
  );
  
  const updated = await response.json();
  console.log('Progression mise à jour:', updated);
};
```

---

## 🎯 SCÉNARIOS D'UTILISATION

### Scénario 1: Consulter les plats par catégorie
1. L'utilisateur se connecte
2. Frontend récupère le token
3. Frontend appelle `GET /api/plats/categorie/dejeuner`
4. Affiche la liste des plats de déjeuner avec leurs recettes et ingrédients

### Scénario 2: S'inscrire à un programme
1. L'utilisateur consulte `GET /api/programmes`
2. Sélectionne un programme
3. Frontend appelle `POST /api/programmes/{programmeId}/inscrire/{userId}`
4. L'utilisateur peut maintenant suivre sa progression

### Scénario 3: Suivre un programme
1. Frontend récupère `GET /api/programmes/user/{userId}`
2. Affiche les programmes en cours avec leur progression
3. L'utilisateur complète des activités
4. Frontend met à jour `PUT /api/programmes/user-programme/{id}/progression?progression=50`

---

## 🚀 DONNÉES DE TEST

### Créer un plat de test
```bash
POST http://localhost:8081/api/plats
Authorization: Bearer {token}
Content-Type: application/json

{
  "nom": "Omelette aux légumes",
  "description": "Battre les œufs, ajouter les légumes coupés en dés. Cuire à feu moyen pendant 5 minutes.",
  "ingredients": [
    "3 œufs",
    "1 tomate",
    "1/2 poivron",
    "50g de champignons",
    "Sel et poivre"
  ],
  "calories": 250,
  "categorie": "petit-dejeuner",
  "imageUrl": "https://example.com/omelette.jpg",
  "tempsPreparation": 10
}
```

### Créer un programme de test
```bash
POST http://localhost:8081/api/programmes
Authorization: Bearer {token}
Content-Type: application/json

{
  "nom": "Programme Débutant 14 Jours",
  "description": "Programme idéal pour commencer un mode de vie sain",
  "dureeJours": 14,
  "objectif": "maintien",
  "plats": [],
  "activites": [],
  "conseils": [
    "Commencer doucement et augmenter progressivement",
    "Écouter son corps",
    "Rester hydraté"
  ],
  "imageUrl": "https://example.com/programme-debutant.jpg"
}
```
