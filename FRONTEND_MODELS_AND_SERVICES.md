# Guide Frontend - Modèles et Services pour Application Healthy

## 🌐 Configuration de Base

### Base URL
```javascript
const API_BASE_URL = 'http://localhost:8081';
```

---

## 📦 MODÈLES DE DONNÉES (TypeScript/JavaScript)

### 1. User
```typescript
interface User {
  id: number;
  nom: string;
  prenom: string;
  numTel: string;
  adresseEmail: string;
  dateNaissance: string; // Format: "YYYY-MM-DD"
}
```

### 2. Plat
```typescript
interface Plat {
  id: number;
  nom: string;
  description: string;              // Recette complète
  ingredients: string[];            // Liste des ingrédients avec quantités
  calories: number;
  categorie: 'petit-dejeuner' | 'dejeuner' | 'diner' | 'collation';
  imageUrl: string;
  tempsPreparation: number;         // en minutes
}
```

### 3. ActiviteSportive
```typescript
interface ActiviteSportive {
  id: number;
  nom: string;
  description: string;
  duree: number;                    // en minutes
  caloriesBrulees: number;
  niveau: 'debutant' | 'intermediaire' | 'avance';
  videoUrl: string;
}
```

### 4. Programme
```typescript
interface Programme {
  id: number;
  nom: string;
  description: string;
  dureeJours: number;
  objectif: 'perte-poids' | 'prise-masse' | 'maintien' | 'endurance';
  plats: Plat[];
  activites: ActiviteSportive[];
  conseils: string[];
  imageUrl: string;
}
```

### 5. UserProgramme
```typescript
interface UserProgramme {
  id: number;
  user: User;
  programme: Programme;
  dateDebut: string;                // Format: "YYYY-MM-DD"
  dateFin: string | null;
  statut: 'en-cours' | 'termine' | 'abandonne';
  progression: number;              // 0-100
}
```

---

## 🔧 SERVICES API (JavaScript)

### Service Plats
```javascript
// services/platService.js
const API_URL = 'http://localhost:8081/api/plats';

// Récupérer tous les plats
export const getAllPlats = async () => {
  const token = localStorage.getItem('token');
  const response = await fetch(API_URL, {
    headers: {
      'Authorization': `Bearer ${token}`
    }
  });
  
  if (!response.ok) {
    throw new Error('Erreur lors de la récupération des plats');
  }
  
  return await response.json();
};

// Récupérer un plat par ID
export const getPlatById = async (id) => {
  const token = localStorage.getItem('token');
  const response = await fetch(`${API_URL}/${id}`, {
    headers: {
      'Authorization': `Bearer ${token}`
    }
  });
  
  if (!response.ok) {
    throw new Error('Plat non trouvé');
  }
  
  return await response.json();
};

// Récupérer les plats par catégorie
export const getPlatsByCategorie = async (categorie) => {
  const token = localStorage.getItem('token');
  const response = await fetch(`${API_URL}/categorie/${categorie}`, {
    headers: {
      'Authorization': `Bearer ${token}`
    }
  });
  
  if (!response.ok) {
    throw new Error('Erreur lors de la récupération des plats');
  }
  
  return await response.json();
};

// Créer un nouveau plat
export const createPlat = async (platData) => {
  const token = localStorage.getItem('token');
  const response = await fetch(API_URL, {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${token}`,
      'Content-Type': 'application/json'
    },
    body: JSON.stringify(platData)
  });
  
  if (!response.ok) {
    throw new Error('Erreur lors de la création du plat');
  }
  
  return await response.json();
};
```

### Service Programmes
```javascript
// services/programmeService.js
const API_URL = 'http://localhost:8081/api/programmes';

// Récupérer tous les programmes
export const getAllProgrammes = async () => {
  const token = localStorage.getItem('token');
  const response = await fetch(API_URL, {
    headers: {
      'Authorization': `Bearer ${token}`
    }
  });
  
  if (!response.ok) {
    throw new Error('Erreur lors de la récupération des programmes');
  }
  
  return await response.json();
};

// Récupérer un programme par ID
export const getProgrammeById = async (id) => {
  const token = localStorage.getItem('token');
  const response = await fetch(`${API_URL}/${id}`, {
    headers: {
      'Authorization': `Bearer ${token}`
    }
  });
  
  if (!response.ok) {
    throw new Error('Programme non trouvé');
  }
  
  return await response.json();
};

// Récupérer les programmes par objectif
export const getProgrammesByObjectif = async (objectif) => {
  const token = localStorage.getItem('token');
  const response = await fetch(`${API_URL}/objectif/${objectif}`, {
    headers: {
      'Authorization': `Bearer ${token}`
    }
  });
  
  if (!response.ok) {
    throw new Error('Erreur lors de la récupération des programmes');
  }
  
  return await response.json();
};

// Inscrire un utilisateur à un programme
export const inscrireUserAuProgramme = async (userId, programmeId) => {
  const token = localStorage.getItem('token');
  const response = await fetch(`${API_URL}/${programmeId}/inscrire/${userId}`, {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${token}`
    }
  });
  
  if (!response.ok) {
    throw new Error('Erreur lors de l\'inscription au programme');
  }
  
  return await response.json();
};

// Récupérer les programmes d'un utilisateur
export const getProgrammesUser = async (userId) => {
  const token = localStorage.getItem('token');
  const response = await fetch(`${API_URL}/user/${userId}`, {
    headers: {
      'Authorization': `Bearer ${token}`
    }
  });
  
  if (!response.ok) {
    throw new Error('Erreur lors de la récupération des programmes utilisateur');
  }
  
  return await response.json();
};

// Mettre à jour la progression
export const updateProgression = async (userProgrammeId, progression) => {
  const token = localStorage.getItem('token');
  const response = await fetch(
    `${API_URL}/user-programme/${userProgrammeId}/progression?progression=${progression}`,
    {
      method: 'PUT',
      headers: {
        'Authorization': `Bearer ${token}`
      }
    }
  );
  
  if (!response.ok) {
    throw new Error('Erreur lors de la mise à jour de la progression');
  }
  
  return await response.json();
};
```

---

## 🎨 COMPOSANTS REACT (Exemples)

### Composant: Liste des Plats
```javascript
// components/PlatsList.jsx
import { useState, useEffect } from 'react';
import { getAllPlats, getPlatsByCategorie } from '../services/platService';

const PlatsList = () => {
  const [plats, setPlats] = useState([]);
  const [loading, setLoading] = useState(true);
  const [categorie, setCategorie] = useState('all');

  useEffect(() => {
    fetchPlats();
  }, [categorie]);

  const fetchPlats = async () => {
    setLoading(true);
    try {
      const data = categorie === 'all' 
        ? await getAllPlats()
        : await getPlatsByCategorie(categorie);
      setPlats(data);
    } catch (error) {
      console.error('Erreur:', error);
    } finally {
      setLoading(false);
    }
  };

  if (loading) return <div>Chargement...</div>;

  return (
    <div className="plats-container">
      <div className="filters">
        <button onClick={() => setCategorie('all')}>Tous</button>
        <button onClick={() => setCategorie('petit-dejeuner')}>Petit-déjeuner</button>
        <button onClick={() => setCategorie('dejeuner')}>Déjeuner</button>
        <button onClick={() => setCategorie('diner')}>Dîner</button>
        <button onClick={() => setCategorie('collation')}>Collation</button>
      </div>

      <div className="plats-grid">
        {plats.map(plat => (
          <div key={plat.id} className="plat-card">
            <img src={plat.imageUrl} alt={plat.nom} />
            <h3>{plat.nom}</h3>
            <p>{plat.calories} calories</p>
            <p>⏱️ {plat.tempsPreparation} min</p>
          </div>
        ))}
      </div>
    </div>
  );
};

export default PlatsList;
```

### Composant: Détail d'un Plat (Recette)
```javascript
// components/PlatDetail.jsx
import { useState, useEffect } from 'react';
import { useParams } from 'react-router-dom';
import { getPlatById } from '../services/platService';

const PlatDetail = () => {
  const { id } = useParams();
  const [plat, setPlat] = useState(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetchPlat();
  }, [id]);

  const fetchPlat = async () => {
    try {
      const data = await getPlatById(id);
      setPlat(data);
    } catch (error) {
      console.error('Erreur:', error);
    } finally {
      setLoading(false);
    }
  };

  if (loading) return <div>Chargement...</div>;
  if (!plat) return <div>Plat non trouvé</div>;

  return (
    <div className="plat-detail">
      <img src={plat.imageUrl} alt={plat.nom} />
      <h1>{plat.nom}</h1>
      
      <div className="plat-info">
        <span>🔥 {plat.calories} calories</span>
        <span>⏱️ {plat.tempsPreparation} min</span>
        <span>📋 {plat.categorie}</span>
      </div>

      <div className="ingredients">
        <h2>Ingrédients</h2>
        <ul>
          {plat.ingredients.map((ingredient, index) => (
            <li key={index}>{ingredient}</li>
          ))}
        </ul>
      </div>

      <div className="recette">
        <h2>Préparation</h2>
        <p>{plat.description}</p>
      </div>
    </div>
  );
};

export default PlatDetail;
```

### Composant: Liste des Programmes
```javascript
// components/ProgrammesList.jsx
import { useState, useEffect } from 'react';
import { getAllProgrammes } from '../services/programmeService';

const ProgrammesList = () => {
  const [programmes, setProgrammes] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetchProgrammes();
  }, []);

  const fetchProgrammes = async () => {
    try {
      const data = await getAllProgrammes();
      setProgrammes(data);
    } catch (error) {
      console.error('Erreur:', error);
    } finally {
      setLoading(false);
    }
  };

  if (loading) return <div>Chargement...</div>;

  return (
    <div className="programmes-container">
      <h1>Programmes Healthy</h1>
      <div className="programmes-grid">
        {programmes.map(programme => (
          <div key={programme.id} className="programme-card">
            <img src={programme.imageUrl} alt={programme.nom} />
            <h3>{programme.nom}</h3>
            <p>{programme.description}</p>
            <div className="programme-info">
              <span>📅 {programme.dureeJours} jours</span>
              <span>🎯 {programme.objectif}</span>
            </div>
            <button>Voir détails</button>
          </div>
        ))}
      </div>
    </div>
  );
};

export default ProgrammesList;
```

### Composant: Détail d'un Programme
```javascript
// components/ProgrammeDetail.jsx
import { useState, useEffect } from 'react';
import { useParams } from 'react-router-dom';
import { getProgrammeById, inscrireUserAuProgramme } from '../services/programmeService';

const ProgrammeDetail = () => {
  const { id } = useParams();
  const [programme, setProgramme] = useState(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetchProgramme();
  }, [id]);

  const fetchProgramme = async () => {
    try {
      const data = await getProgrammeById(id);
      setProgramme(data);
    } catch (error) {
      console.error('Erreur:', error);
    } finally {
      setLoading(false);
    }
  };

  const handleInscrire = async () => {
    const userId = localStorage.getItem('userId');
    try {
      await inscrireUserAuProgramme(userId, id);
      alert('Inscription réussie!');
    } catch (error) {
      console.error('Erreur:', error);
      alert('Erreur lors de l\'inscription');
    }
  };

  if (loading) return <div>Chargement...</div>;
  if (!programme) return <div>Programme non trouvé</div>;

  return (
    <div className="programme-detail">
      <img src={programme.imageUrl} alt={programme.nom} />
      <h1>{programme.nom}</h1>
      <p>{programme.description}</p>
      
      <div className="programme-info">
        <span>📅 Durée: {programme.dureeJours} jours</span>
        <span>🎯 Objectif: {programme.objectif}</span>
      </div>

      <button onClick={handleInscrire} className="btn-primary">
        S'inscrire à ce programme
      </button>

      {/* Plats du programme */}
      <section className="programme-plats">
        <h2>Plats recommandés ({programme.plats.length})</h2>
        <div className="plats-grid">
          {programme.plats.map(plat => (
            <div key={plat.id} className="plat-card-mini">
              <img src={plat.imageUrl} alt={plat.nom} />
              <h4>{plat.nom}</h4>
              <p>{plat.calories} cal</p>
            </div>
          ))}
        </div>
      </section>

      {/* Activités sportives */}
      <section className="programme-activites">
        <h2>Activités sportives ({programme.activites.length})</h2>
        <div className="activites-list">
          {programme.activites.map(activite => (
            <div key={activite.id} className="activite-card">
              <h4>{activite.nom}</h4>
              <p>{activite.description}</p>
              <div className="activite-info">
                <span>⏱️ {activite.duree} min</span>
                <span>🔥 {activite.caloriesBrulees} cal</span>
                <span>📊 {activite.niveau}</span>
              </div>
              {activite.videoUrl && (
                <a href={activite.videoUrl} target="_blank" rel="noopener noreferrer">
                  Voir la vidéo
                </a>
              )}
            </div>
          ))}
        </div>
      </section>

      {/* Conseils */}
      <section className="programme-conseils">
        <h2>Conseils</h2>
        <ul>
          {programme.conseils.map((conseil, index) => (
            <li key={index}>{conseil}</li>
          ))}
        </ul>
      </section>
    </div>
  );
};

export default ProgrammeDetail;
```

### Composant: Mes Programmes (Suivi)
```javascript
// components/MesProgrammes.jsx
import { useState, useEffect } from 'react';
import { getProgrammesUser, updateProgression } from '../services/programmeService';

const MesProgrammes = () => {
  const [mesProgrammes, setMesProgrammes] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetchMesProgrammes();
  }, []);

  const fetchMesProgrammes = async () => {
    const userId = localStorage.getItem('userId');
    try {
      const data = await getProgrammesUser(userId);
      setMesProgrammes(data);
    } catch (error) {
      console.error('Erreur:', error);
    } finally {
      setLoading(false);
    }
  };

  const handleUpdateProgression = async (userProgrammeId, newProgression) => {
    try {
      await updateProgression(userProgrammeId, newProgression);
      fetchMesProgrammes(); // Rafraîchir la liste
    } catch (error) {
      console.error('Erreur:', error);
    }
  };

  if (loading) return <div>Chargement...</div>;

  return (
    <div className="mes-programmes">
      <h1>Mes Programmes</h1>
      
      {mesProgrammes.length === 0 ? (
        <p>Vous n'êtes inscrit à aucun programme pour le moment.</p>
      ) : (
        <div className="programmes-list">
          {mesProgrammes.map(userProgramme => (
            <div key={userProgramme.id} className="user-programme-card">
              <h3>{userProgramme.programme.nom}</h3>
              
              <div className="programme-dates">
                <p>Début: {userProgramme.dateDebut}</p>
                {userProgramme.dateFin && <p>Fin: {userProgramme.dateFin}</p>}
              </div>

              <div className="statut-badge" data-statut={userProgramme.statut}>
                {userProgramme.statut}
              </div>

              <div className="progression">
                <div className="progression-bar">
                  <div 
                    className="progression-fill" 
                    style={{ width: `${userProgramme.progression}%` }}
                  />
                </div>
                <span>{userProgramme.progression}%</span>
              </div>

              {userProgramme.statut === 'en-cours' && (
                <div className="progression-controls">
                  <button 
                    onClick={() => handleUpdateProgression(
                      userProgramme.id, 
                      Math.min(userProgramme.progression + 10, 100)
                    )}
                  >
                    +10%
                  </button>
                  <button 
                    onClick={() => handleUpdateProgression(
                      userProgramme.id, 
                      Math.min(userProgramme.progression + 25, 100)
                    )}
                  >
                    +25%
                  </button>
                </div>
              )}
            </div>
          ))}
        </div>
      )}
    </div>
  );
};

export default MesProgrammes;
```

---

## 🎯 ROUTES RECOMMANDÉES (React Router)

```javascript
// App.jsx ou routes.jsx
import { BrowserRouter, Routes, Route } from 'react-router-dom';
import PlatsList from './components/PlatsList';
import PlatDetail from './components/PlatDetail';
import ProgrammesList from './components/ProgrammesList';
import ProgrammeDetail from './components/ProgrammeDetail';
import MesProgrammes from './components/MesProgrammes';

function App() {
  return (
    <BrowserRouter>
      <Routes>
        {/* Routes Plats */}
        <Route path="/plats" element={<PlatsList />} />
        <Route path="/plats/:id" element={<PlatDetail />} />
        
        {/* Routes Programmes */}
        <Route path="/programmes" element={<ProgrammesList />} />
        <Route path="/programmes/:id" element={<ProgrammeDetail />} />
        <Route path="/mes-programmes" element={<MesProgrammes />} />
      </Routes>
    </BrowserRouter>
  );
}

export default App;
```

---

## 📱 STRUCTURE DE DOSSIERS RECOMMANDÉE

```
src/
├── components/
│   ├── plats/
│   │   ├── PlatsList.jsx
│   │   ├── PlatDetail.jsx
│   │   └── PlatCard.jsx
│   ├── programmes/
│   │   ├── ProgrammesList.jsx
│   │   ├── ProgrammeDetail.jsx
│   │   ├── ProgrammeCard.jsx
│   │   └── MesProgrammes.jsx
│   └── common/
│       ├── Navbar.jsx
│       └── Loading.jsx
├── services/
│   ├── authService.js
│   ├── platService.js
│   └── programmeService.js
├── types/
│   └── models.ts (si TypeScript)
├── styles/
│   ├── plats.css
│   └── programmes.css
└── App.jsx
```

---

## 🎨 EXEMPLES DE STYLES CSS

### Styles pour les Plats
```css
/* styles/plats.css */
.plats-container {
  padding: 20px;
}

.filters {
  display: flex;
  gap: 10px;
  margin-bottom: 20px;
}

.filters button {
  padding: 10px 20px;
  border: 1px solid #ddd;
  background: white;
  cursor: pointer;
  border-radius: 5px;
}

.filters button:hover {
  background: #f0f0f0;
}

.plats-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(250px, 1fr));
  gap: 20px;
}

.plat-card {
  border: 1px solid #ddd;
  border-radius: 10px;
  overflow: hidden;
  transition: transform 0.2s;
}

.plat-card:hover {
  transform: translateY(-5px);
  box-shadow: 0 5px 15px rgba(0,0,0,0.1);
}

.plat-card img {
  width: 100%;
  height: 200px;
  object-fit: cover;
}

.plat-card h3 {
  padding: 10px;
  margin: 0;
}

.plat-card p {
  padding: 0 10px 10px;
  color: #666;
}

/* Détail du plat */
.plat-detail {
  max-width: 800px;
  margin: 0 auto;
  padding: 20px;
}

.plat-detail img {
  width: 100%;
  height: 400px;
  object-fit: cover;
  border-radius: 10px;
}

.plat-info {
  display: flex;
  gap: 20px;
  margin: 20px 0;
  padding: 15px;
  background: #f5f5f5;
  border-radius: 5px;
}

.ingredients ul {
  list-style: none;
  padding: 0;
}

.ingredients li {
  padding: 8px;
  border-bottom: 1px solid #eee;
}

.ingredients li:before {
  content: "✓ ";
  color: #4CAF50;
  font-weight: bold;
}

.recette {
  margin-top: 30px;
  line-height: 1.6;
}
```

### Styles pour les Programmes
```css
/* styles/programmes.css */
.programmes-container {
  padding: 20px;
}

.programmes-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
  gap: 25px;
}

.programme-card {
  border: 1px solid #ddd;
  border-radius: 10px;
  overflow: hidden;
  background: white;
}

.programme-card img {
  width: 100%;
  height: 200px;
  object-fit: cover;
}

.programme-card h3 {
  padding: 15px;
  margin: 0;
}

.programme-card p {
  padding: 0 15px;
  color: #666;
}

.programme-info {
  display: flex;
  gap: 15px;
  padding: 15px;
  background: #f9f9f9;
}

.programme-card button {
  width: 100%;
  padding: 12px;
  background: #4CAF50;
  color: white;
  border: none;
  cursor: pointer;
  font-size: 16px;
}

.programme-card button:hover {
  background: #45a049;
}

/* Détail du programme */
.programme-detail {
  max-width: 1000px;
  margin: 0 auto;
  padding: 20px;
}

.programme-plats,
.programme-activites,
.programme-conseils {
  margin-top: 40px;
}

.activites-list {
  display: flex;
  flex-direction: column;
  gap: 20px;
}

.activite-card {
  border: 1px solid #ddd;
  padding: 20px;
  border-radius: 8px;
}

.activite-info {
  display: flex;
  gap: 15px;
  margin: 10px 0;
}

/* Mes programmes */
.mes-programmes {
  padding: 20px;
  max-width: 1200px;
  margin: 0 auto;
}

.user-programme-card {
  border: 1px solid #ddd;
  padding: 20px;
  border-radius: 10px;
  margin-bottom: 20px;
  background: white;
}

.statut-badge {
  display: inline-block;
  padding: 5px 15px;
  border-radius: 20px;
  font-size: 14px;
  font-weight: bold;
}

.statut-badge[data-statut="en-cours"] {
  background: #2196F3;
  color: white;
}

.statut-badge[data-statut="termine"] {
  background: #4CAF50;
  color: white;
}

.statut-badge[data-statut="abandonne"] {
  background: #f44336;
  color: white;
}

.progression {
  margin: 20px 0;
}

.progression-bar {
  width: 100%;
  height: 30px;
  background: #e0e0e0;
  border-radius: 15px;
  overflow: hidden;
  margin-bottom: 10px;
}

.progression-fill {
  height: 100%;
  background: linear-gradient(90deg, #4CAF50, #8BC34A);
  transition: width 0.3s ease;
}

.progression-controls {
  display: flex;
  gap: 10px;
}

.progression-controls button {
  padding: 8px 16px;
  background: #2196F3;
  color: white;
  border: none;
  border-radius: 5px;
  cursor: pointer;
}

.progression-controls button:hover {
  background: #1976D2;
}
```

---

## 📊 DONNÉES DE TEST POUR LE FRONTEND

### Exemple de données pour tester l'interface

```javascript
// Exemple de plat
const exemplePlat = {
  id: 1,
  nom: "Salade César Healthy",
  description: "Mélanger la laitue romaine avec le poulet grillé, ajouter les tomates cerises et le parmesan. Assaisonner avec la vinaigrette légère.",
  ingredients: [
    "200g de laitue romaine",
    "150g de poulet grillé",
    "50g de parmesan râpé",
    "10 tomates cerises",
    "2 cuillères à soupe de vinaigrette légère"
  ],
  calories: 350,
  categorie: "dejeuner",
  imageUrl: "https://images.unsplash.com/photo-1546069901-ba9599a7e63c",
  tempsPreparation: 15
};

// Exemple de programme
const exempleProgramme = {
  id: 1,
  nom: "Programme Perte de Poids 30 Jours",
  description: "Programme complet pour perdre du poids sainement",
  dureeJours: 30,
  objectif: "perte-poids",
  plats: [exemplePlat],
  activites: [
    {
      id: 1,
      nom: "Course à pied",
      description: "Course modérée en extérieur",
      duree: 30,
      caloriesBrulees: 300,
      niveau: "intermediaire",
      videoUrl: "https://youtube.com/watch?v=example"
    }
  ],
  conseils: [
    "Boire au moins 2 litres d'eau par jour",
    "Dormir 7-8 heures par nuit",
    "Éviter les aliments transformés"
  ],
  imageUrl: "https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b"
};
```

---

## ✅ CHECKLIST POUR LE FRONTEND

### Pages à créer:
- [ ] Page liste des plats avec filtres par catégorie
- [ ] Page détail d'un plat (recette complète)
- [ ] Page liste des programmes
- [ ] Page détail d'un programme (avec plats, activités, conseils)
- [ ] Page "Mes Programmes" (suivi personnel)
- [ ] Navigation entre les pages

### Fonctionnalités:
- [ ] Afficher tous les plats
- [ ] Filtrer les plats par catégorie
- [ ] Voir la recette complète d'un plat
- [ ] Afficher tous les programmes
- [ ] Voir les détails d'un programme
- [ ] S'inscrire à un programme
- [ ] Suivre la progression d'un programme
- [ ] Mettre à jour la progression

### Gestion d'état:
- [ ] Stocker le token JWT
- [ ] Stocker l'ID utilisateur
- [ ] Gérer le loading
- [ ] Gérer les erreurs
- [ ] Rafraîchir les données après actions

---

## 🚀 DÉMARRAGE RAPIDE

1. **Créer les services** dans `src/services/`
2. **Créer les composants** dans `src/components/`
3. **Configurer les routes** dans `App.jsx`
4. **Ajouter les styles** dans `src/styles/`
5. **Tester avec le backend** sur `http://localhost:8081`

---

## 💡 CONSEILS

- Toujours vérifier que le token est présent avant les appels API
- Gérer les erreurs avec try/catch
- Afficher un loading pendant les requêtes
- Utiliser des images placeholder si imageUrl est vide
- Valider les données avant l'envoi
- Rafraîchir les listes après création/modification
