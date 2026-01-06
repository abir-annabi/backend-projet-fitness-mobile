# Documentation API Backend pour Frontend

## Base URL
```
http://localhost:8081
```

---

## 1. Inscription d'un utilisateur

### Endpoint
```
POST /api/auth/inscription
```

### Request Body
```typescript
{
  nom: string;           // Obligatoire
  prenom: string;        // Obligatoire
  numTel: string;        // Obligatoire, unique
  adresseEmail: string;  // Obligatoire, unique, format email
  motDePasse: string;    // Obligatoire
  dateNaissance: string; // Obligatoire, format: "YYYY-MM-DD", doit être dans le passé
}
```

### Exemple Request
```json
{
  "nom": "Dupont",
  "prenom": "Jean",
  "numTel": "0612345678",
  "adresseEmail": "jean.dupont@example.com",
  "motDePasse": "motdepasse123",
  "dateNaissance": "1990-05-15"
}
```

### Response Success (201 Created)
```typescript
{
  token: string;         // Token JWT à stocker
  type: string;          // Toujours "Bearer"
  userId: number;        // ID de l'utilisateur créé
  nom: string;
  prenom: string;
  adresseEmail: string;
}
```

### Exemple Response Success
```json
{
  "token": "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJqZWFuLmR1cG9udEBleGFtcGxlLmNvbSIsImlhdCI6MTcwMDAwMDAwMCwiZXhwIjoxNzAwMDg2NDAwfQ...",
  "type": "Bearer",
  "userId": 1,
  "nom": "Dupont",
  "prenom": "Jean",
  "adresseEmail": "jean.dupont@example.com"
}
```

### Response Error (400 Bad Request)
```typescript
{
  message: string;  // Message d'erreur
}
```

### Exemples Response Error
```json
{
  "message": "Cette adresse email est déjà utilisée"
}
```
```json
{
  "message": "Ce numéro de téléphone est déjà utilisé"
}
```

---

## 2. Authentification (Connexion)

### Endpoint
```
POST /api/auth/authentification
```

### Request Body
```typescript
{
  adresseEmail: string;  // Obligatoire, format email
  motDePasse: string;    // Obligatoire
}
```

### Exemple Request
```json
{
  "adresseEmail": "jean.dupont@example.com",
  "motDePasse": "motdepasse123"
}
```

### Response Success (200 OK)
```typescript
{
  token: string;         // Token JWT à stocker
  type: string;          // Toujours "Bearer"
  userId: number;        // ID de l'utilisateur
  nom: string;
  prenom: string;
  adresseEmail: string;
}
```

### Exemple Response Success
```json
{
  "token": "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJqZWFuLmR1cG9udEBleGFtcGxlLmNvbSIsImlhdCI6MTcwMDAwMDAwMCwiZXhwIjoxNzAwMDg2NDAwfQ...",
  "type": "Bearer",
  "userId": 1,
  "nom": "Dupont",
  "prenom": "Jean",
  "adresseEmail": "jean.dupont@example.com"
}
```

### Response Error (401 Unauthorized)
```typescript
{
  message: string;  // Message d'erreur
}
```

### Exemple Response Error
```json
{
  "message": "Email ou mot de passe incorrect"
}
```

---

## 3. Utilisation du Token JWT

### Pour les requêtes protégées
Après inscription ou authentification, utilisez le token reçu dans l'en-tête de vos requêtes:

```
Authorization: Bearer {token}
```

### Exemple avec Fetch (JavaScript)
```javascript
fetch('http://localhost:8081/api/protected-route', {
  method: 'GET',
  headers: {
    'Authorization': `Bearer ${token}`,
    'Content-Type': 'application/json'
  }
})
```

### Exemple avec Axios (JavaScript)
```javascript
axios.get('http://localhost:8081/api/protected-route', {
  headers: {
    'Authorization': `Bearer ${token}`
  }
})
```

---

## 4. Modèle de données User (pour référence)

```typescript
interface User {
  id: number;
  nom: string;
  prenom: string;
  numTel: string;
  adresseEmail: string;
  motDePasse: string;      // Hashé côté backend, jamais retourné
  dateNaissance: string;   // Format: "YYYY-MM-DD"
}
```

---

## 5. Gestion des erreurs côté Frontend

### Codes HTTP à gérer:
- **200 OK**: Authentification réussie
- **201 Created**: Inscription réussie
- **400 Bad Request**: Données invalides ou email/téléphone déjà utilisé
- **401 Unauthorized**: Email ou mot de passe incorrect
- **500 Internal Server Error**: Erreur serveur

### Exemple de gestion d'erreur (JavaScript)
```javascript
try {
  const response = await fetch('http://localhost:8081/api/auth/inscription', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json'
    },
    body: JSON.stringify(userData)
  });
  
  const data = await response.json();
  
  if (response.ok) {
    // Succès - Stocker le token
    localStorage.setItem('token', data.token);
    localStorage.setItem('userId', data.userId);
    localStorage.setItem('userEmail', data.adresseEmail);
  } else {
    // Erreur - Afficher le message
    console.error(data.message);
  }
} catch (error) {
  console.error('Erreur réseau:', error);
}
```

---

## 6. Stockage du Token (Recommandations)

### Option 1: localStorage (Simple mais moins sécurisé)
```javascript
// Stocker
localStorage.setItem('token', token);

// Récupérer
const token = localStorage.getItem('token');

// Supprimer (déconnexion)
localStorage.removeItem('token');
```

### Option 2: sessionStorage (Plus sécurisé, expire à la fermeture)
```javascript
// Stocker
sessionStorage.setItem('token', token);

// Récupérer
const token = sessionStorage.getItem('token');

// Supprimer (déconnexion)
sessionStorage.removeItem('token');
```

### Option 3: Cookie HttpOnly (Le plus sécurisé, nécessite modification backend)
Nécessite une configuration supplémentaire côté backend.

---

## 7. Validation côté Frontend (Recommandée)

### Validation Email
```javascript
const isValidEmail = (email) => {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email);
};
```

### Validation Date de Naissance
```javascript
const isValidDateNaissance = (date) => {
  const birthDate = new Date(date);
  const today = new Date();
  return birthDate < today;
};
```

### Validation Téléphone (Format français)
```javascript
const isValidPhone = (phone) => {
  return /^0[1-9]\d{8}$/.test(phone);
};
```

---

## 8. Exemple complet d'intégration (React)

### Service API
```javascript
// services/authService.js
const API_URL = 'http://localhost:8081/api/auth';

export const inscription = async (userData) => {
  const response = await fetch(`${API_URL}/inscription`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json'
    },
    body: JSON.stringify(userData)
  });
  
  const data = await response.json();
  
  if (!response.ok) {
    throw new Error(data.message || 'Erreur lors de l\'inscription');
  }
  
  return data;
};

export const authentification = async (credentials) => {
  const response = await fetch(`${API_URL}/authentification`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json'
    },
    body: JSON.stringify(credentials)
  });
  
  const data = await response.json();
  
  if (!response.ok) {
    throw new Error(data.message || 'Erreur lors de l\'authentification');
  }
  
  return data;
};
```

### Composant Inscription
```javascript
// components/InscriptionForm.jsx
import { useState } from 'react';
import { inscription } from '../services/authService';

const InscriptionForm = () => {
  const [formData, setFormData] = useState({
    nom: '',
    prenom: '',
    numTel: '',
    adresseEmail: '',
    motDePasse: '',
    dateNaissance: ''
  });
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');
    setLoading(true);

    try {
      const response = await inscription(formData);
      
      // Stocker le token
      localStorage.setItem('token', response.token);
      localStorage.setItem('userId', response.userId);
      
      // Rediriger vers le dashboard
      window.location.href = '/dashboard';
    } catch (err) {
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  const handleChange = (e) => {
    setFormData({
      ...formData,
      [e.target.name]: e.target.value
    });
  };

  return (
    <form onSubmit={handleSubmit}>
      <input
        type="text"
        name="nom"
        placeholder="Nom"
        value={formData.nom}
        onChange={handleChange}
        required
      />
      <input
        type="text"
        name="prenom"
        placeholder="Prénom"
        value={formData.prenom}
        onChange={handleChange}
        required
      />
      <input
        type="tel"
        name="numTel"
        placeholder="Numéro de téléphone"
        value={formData.numTel}
        onChange={handleChange}
        required
      />
      <input
        type="email"
        name="adresseEmail"
        placeholder="Email"
        value={formData.adresseEmail}
        onChange={handleChange}
        required
      />
      <input
        type="password"
        name="motDePasse"
        placeholder="Mot de passe"
        value={formData.motDePasse}
        onChange={handleChange}
        required
      />
      <input
        type="date"
        name="dateNaissance"
        value={formData.dateNaissance}
        onChange={handleChange}
        required
      />
      
      {error && <div className="error">{error}</div>}
      
      <button type="submit" disabled={loading}>
        {loading ? 'Inscription...' : 'S\'inscrire'}
      </button>
    </form>
  );
};

export default InscriptionForm;
```

### Composant Authentification
```javascript
// components/LoginForm.jsx
import { useState } from 'react';
import { authentification } from '../services/authService';

const LoginForm = () => {
  const [credentials, setCredentials] = useState({
    adresseEmail: '',
    motDePasse: ''
  });
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');
    setLoading(true);

    try {
      const response = await authentification(credentials);
      
      // Stocker le token
      localStorage.setItem('token', response.token);
      localStorage.setItem('userId', response.userId);
      
      // Rediriger vers le dashboard
      window.location.href = '/dashboard';
    } catch (err) {
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  const handleChange = (e) => {
    setCredentials({
      ...credentials,
      [e.target.name]: e.target.value
    });
  };

  return (
    <form onSubmit={handleSubmit}>
      <input
        type="email"
        name="adresseEmail"
        placeholder="Email"
        value={credentials.adresseEmail}
        onChange={handleChange}
        required
      />
      <input
        type="password"
        name="motDePasse"
        placeholder="Mot de passe"
        value={credentials.motDePasse}
        onChange={handleChange}
        required
      />
      
      {error && <div className="error">{error}</div>}
      
      <button type="submit" disabled={loading}>
        {loading ? 'Connexion...' : 'Se connecter'}
      </button>
    </form>
  );
};

export default LoginForm;
```

---

## 9. TypeScript Interfaces (si vous utilisez TypeScript)

```typescript
// types/auth.types.ts

export interface InscriptionRequest {
  nom: string;
  prenom: string;
  numTel: string;
  adresseEmail: string;
  motDePasse: string;
  dateNaissance: string;
}

export interface AuthenticationRequest {
  adresseEmail: string;
  motDePasse: string;
}

export interface AuthenticationResponse {
  token: string;
  type: string;
  userId: number;
  nom: string;
  prenom: string;
  adresseEmail: string;
}

export interface MessageResponse {
  message: string;
}
```

---

## 10. CORS

Le backend est configuré avec `@CrossOrigin(origins = "*")` donc toutes les origines sont acceptées. En production, il faudra restreindre cela à votre domaine frontend spécifique.

---

## Notes importantes:

1. **Token JWT**: Expire après 24 heures (86400000 ms)
2. **Format de date**: Toujours utiliser le format ISO "YYYY-MM-DD"
3. **Sécurité**: Ne jamais stocker le mot de passe en clair côté frontend
4. **Validation**: Valider les données côté frontend avant l'envoi
5. **Gestion d'erreur**: Toujours gérer les erreurs réseau et serveur
