# Documentation API - Gestion du Profil Utilisateur

## Base URL
```
http://localhost:8081
```

---

## 1. Récupérer le profil d'un utilisateur

### Endpoint
```
GET /api/user/profile/{userId}
```

### Headers
```
Authorization: Bearer {token}
Content-Type: application/json
```

### Paramètres URL
- `userId` (number) - ID de l'utilisateur

### Response Success (200 OK)
```typescript
{
  id: number;
  nom: string;
  prenom: string;
  numTel: string;
  adresseEmail: string;
  dateNaissance: string;      // Format: "YYYY-MM-DD"
  taille: number | null;      // en mètres (ex: 1.75)
  poids: number | null;       // en kg
  sexe: string | null;        // "HOMME" ou "FEMME"
  objectif: string | null;    // "PERTE_POIDS", "PRISE_MASSE", "MAINTIEN"
  niveauActivite: string | null; // "SEDENTAIRE", "LEGER", "MODERE", "INTENSE", "TRES_INTENSE"
  imc: number | null;         // Calculé automatiquement
  age: number | null;         // Calculé automatiquement
}
```

### Exemple Response
```json
{
  "id": 1,
  "nom": "Dupont",
  "prenom": "Jean",
  "numTel": "0612345678",
  "adresseEmail": "jean.dupont@example.com",
  "dateNaissance": "1990-05-15",
  "taille": 1.75,
  "poids": 75.5,
  "sexe": "HOMME",
  "objectif": "PERTE_POIDS",
  "niveauActivite": "MODERE",
  "imc": 24.65,
  "age": 34
}
```

---

## 2. Mettre à jour le profil

### Endpoint
```
PUT /api/user/profile/{userId}
```

### Headers
```
Authorization: Bearer {token}
Content-Type: application/json
```

### Request Body
```typescript
{
  nom: string;              // Obligatoire
  prenom: string;           // Obligatoire
  numTel: string;           // Obligatoire
  adresseEmail: string;     // Obligatoire, format email
  dateNaissance: string;    // Format: "YYYY-MM-DD"
  taille: number;           // en mètres (ex: 1.75), doit être positif
  poids: number;            // en kg, doit être positif
  sexe: string;             // "HOMME" ou "FEMME"
  objectif: string;         // "PERTE_POIDS", "PRISE_MASSE", "MAINTIEN"
  niveauActivite: string;   // "SEDENTAIRE", "LEGER", "MODERE", "INTENSE", "TRES_INTENSE"
}
```

### Exemple Request
```json
{
  "nom": "Dupont",
  "prenom": "Jean",
  "numTel": "0612345678",
  "adresseEmail": "jean.dupont@example.com",
  "dateNaissance": "1990-05-15",
  "taille": 1.75,
  "poids": 73.0,
  "sexe": "HOMME",
  "objectif": "PERTE_POIDS",
  "niveauActivite": "INTENSE"
}
```

### Response Success (200 OK)
Retourne le profil mis à jour (même format que GET /api/user/profile/{userId})

### Response Error (400 Bad Request)
```json
{
  "message": "Cette adresse email est déjà utilisée"
}
```
ou
```json
{
  "message": "Ce numéro de téléphone est déjà utilisé"
}
```

---

## 3. Changer le mot de passe

### Endpoint
```
PUT /api/user/change-password/{userId}
```

### Headers
```
Authorization: Bearer {token}
Content-Type: application/json
```

### Request Body
```typescript
{
  ancienMotDePasse: string;   // Obligatoire
  nouveauMotDePasse: string;  // Obligatoire
}
```

### Exemple Request
```json
{
  "ancienMotDePasse": "motdepasse123",
  "nouveauMotDePasse": "nouveauMotDePasse456"
}
```

### Response Success (200 OK)
```json
{
  "message": "Mot de passe modifié avec succès"
}
```

### Response Error (400 Bad Request)
```json
{
  "message": "L'ancien mot de passe est incorrect"
}
```

---

## 4. Supprimer le compte

### Endpoint
```
DELETE /api/user/profile/{userId}
```

### Headers
```
Authorization: Bearer {token}
```

### Response Success (200 OK)
```json
{
  "message": "Compte supprimé avec succès"
}
```

### Response Error (400 Bad Request)
```json
{
  "message": "Utilisateur non trouvé"
}
```

---

## 5. Inscription avec caractéristiques physiques (Mise à jour)

L'endpoint d'inscription a été mis à jour pour accepter les caractéristiques physiques optionnelles.

### Endpoint
```
POST /api/auth/inscription
```

### Request Body (Mis à jour)
```typescript
{
  nom: string;              // Obligatoire
  prenom: string;           // Obligatoire
  numTel: string;           // Obligatoire
  adresseEmail: string;     // Obligatoire
  motDePasse: string;       // Obligatoire
  dateNaissance: string;    // Obligatoire, format: "YYYY-MM-DD"
  taille?: number;          // Optionnel, en mètres
  poids?: number;           // Optionnel, en kg
  sexe?: string;            // Optionnel, "HOMME" ou "FEMME"
  objectif?: string;        // Optionnel
  niveauActivite?: string;  // Optionnel
}
```

### Exemple Request avec caractéristiques
```json
{
  "nom": "Dupont",
  "prenom": "Jean",
  "numTel": "0612345678",
  "adresseEmail": "jean.dupont@example.com",
  "motDePasse": "motdepasse123",
  "dateNaissance": "1990-05-15",
  "taille": 1.75,
  "poids": 75.5,
  "sexe": "HOMME",
  "objectif": "PERTE_POIDS",
  "niveauActivite": "MODERE"
}
```

---

## 6. Calculs automatiques

### IMC (Indice de Masse Corporelle)
L'IMC est calculé automatiquement côté backend avec la formule:
```
IMC = poids / (taille * taille)
```

**Interprétation de l'IMC:**
- < 18.5 : Insuffisance pondérale
- 18.5 - 24.9 : Poids normal
- 25 - 29.9 : Surpoids
- 30 - 34.9 : Obésité modérée
- 35 - 39.9 : Obésité sévère
- ≥ 40 : Obésité morbide

### Âge
L'âge est calculé automatiquement à partir de la date de naissance.

---

## 7. Énumérations

### Sexe
```typescript
enum Sexe {
  HOMME = "HOMME",
  FEMME = "FEMME"
}
```

### Objectif
```typescript
enum Objectif {
  PERTE_POIDS = "PERTE_POIDS",
  PRISE_MASSE = "PRISE_MASSE",
  MAINTIEN = "MAINTIEN"
}
```

### Niveau d'Activité
```typescript
enum NiveauActivite {
  SEDENTAIRE = "SEDENTAIRE",           // Peu ou pas d'exercice
  LEGER = "LEGER",                     // Exercice léger 1-3 jours/semaine
  MODERE = "MODERE",                   // Exercice modéré 3-5 jours/semaine
  INTENSE = "INTENSE",                 // Exercice intense 6-7 jours/semaine
  TRES_INTENSE = "TRES_INTENSE"        // Exercice très intense, 2x par jour
}
```

---

## 8. Exemple d'intégration Frontend (React)

### Service API
```javascript
// services/userService.js
const API_URL = 'http://localhost:8081/api/user';

const getAuthHeader = () => {
  const token = localStorage.getItem('token');
  return {
    'Authorization': `Bearer ${token}`,
    'Content-Type': 'application/json'
  };
};

export const getProfile = async (userId) => {
  const response = await fetch(`${API_URL}/profile/${userId}`, {
    method: 'GET',
    headers: getAuthHeader()
  });
  
  const data = await response.json();
  
  if (!response.ok) {
    throw new Error(data.message || 'Erreur lors de la récupération du profil');
  }
  
  return data;
};

export const updateProfile = async (userId, profileData) => {
  const response = await fetch(`${API_URL}/profile/${userId}`, {
    method: 'PUT',
    headers: getAuthHeader(),
    body: JSON.stringify(profileData)
  });
  
  const data = await response.json();
  
  if (!response.ok) {
    throw new Error(data.message || 'Erreur lors de la mise à jour du profil');
  }
  
  return data;
};

export const changePassword = async (userId, passwords) => {
  const response = await fetch(`${API_URL}/change-password/${userId}`, {
    method: 'PUT',
    headers: getAuthHeader(),
    body: JSON.stringify(passwords)
  });
  
  const data = await response.json();
  
  if (!response.ok) {
    throw new Error(data.message || 'Erreur lors du changement de mot de passe');
  }
  
  return data;
};

export const deleteAccount = async (userId) => {
  const response = await fetch(`${API_URL}/profile/${userId}`, {
    method: 'DELETE',
    headers: getAuthHeader()
  });
  
  const data = await response.json();
  
  if (!response.ok) {
    throw new Error(data.message || 'Erreur lors de la suppression du compte');
  }
  
  return data;
};
```

### Composant Profil
```javascript
// components/UserProfile.jsx
import { useState, useEffect } from 'react';
import { getProfile, updateProfile } from '../services/userService';

const UserProfile = () => {
  const [profile, setProfile] = useState(null);
  const [isEditing, setIsEditing] = useState(false);
  const [formData, setFormData] = useState({});
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(true);
  
  const userId = localStorage.getItem('userId');

  useEffect(() => {
    loadProfile();
  }, []);

  const loadProfile = async () => {
    try {
      const data = await getProfile(userId);
      setProfile(data);
      setFormData(data);
    } catch (err) {
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');
    setLoading(true);

    try {
      const updatedProfile = await updateProfile(userId, formData);
      setProfile(updatedProfile);
      setIsEditing(false);
    } catch (err) {
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  const handleChange = (e) => {
    const { name, value } = e.target;
    setFormData({
      ...formData,
      [name]: name === 'taille' || name === 'poids' ? parseFloat(value) : value
    });
  };

  const getIMCCategory = (imc) => {
    if (!imc) return '';
    if (imc < 18.5) return 'Insuffisance pondérale';
    if (imc < 25) return 'Poids normal';
    if (imc < 30) return 'Surpoids';
    if (imc < 35) return 'Obésité modérée';
    if (imc < 40) return 'Obésité sévère';
    return 'Obésité morbide';
  };

  if (loading) return <div>Chargement...</div>;

  return (
    <div className="user-profile">
      <h2>Mon Profil</h2>
      
      {error && <div className="error">{error}</div>}
      
      {!isEditing ? (
        <div className="profile-view">
          <div className="profile-info">
            <h3>Informations personnelles</h3>
            <p><strong>Nom:</strong> {profile.nom}</p>
            <p><strong>Prénom:</strong> {profile.prenom}</p>
            <p><strong>Email:</strong> {profile.adresseEmail}</p>
            <p><strong>Téléphone:</strong> {profile.numTel}</p>
            <p><strong>Date de naissance:</strong> {profile.dateNaissance}</p>
            <p><strong>Âge:</strong> {profile.age} ans</p>
          </div>
          
          <div className="profile-physical">
            <h3>Caractéristiques physiques</h3>
            <p><strong>Taille:</strong> {profile.taille ? `${profile.taille} m` : 'Non renseigné'}</p>
            <p><strong>Poids:</strong> {profile.poids ? `${profile.poids} kg` : 'Non renseigné'}</p>
            <p><strong>Sexe:</strong> {profile.sexe || 'Non renseigné'}</p>
            <p><strong>IMC:</strong> {profile.imc ? `${profile.imc.toFixed(2)} - ${getIMCCategory(profile.imc)}` : 'Non calculable'}</p>
          </div>
          
          <div className="profile-goals">
            <h3>Objectifs</h3>
            <p><strong>Objectif:</strong> {profile.objectif || 'Non défini'}</p>
            <p><strong>Niveau d'activité:</strong> {profile.niveauActivite || 'Non défini'}</p>
          </div>
          
          <button onClick={() => setIsEditing(true)}>Modifier le profil</button>
        </div>
      ) : (
        <form onSubmit={handleSubmit} className="profile-edit">
          <h3>Modifier le profil</h3>
          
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
            type="email"
            name="adresseEmail"
            placeholder="Email"
            value={formData.adresseEmail}
            onChange={handleChange}
            required
          />
          
          <input
            type="tel"
            name="numTel"
            placeholder="Téléphone"
            value={formData.numTel}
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
          
          <input
            type="number"
            step="0.01"
            name="taille"
            placeholder="Taille (m)"
            value={formData.taille || ''}
            onChange={handleChange}
          />
          
          <input
            type="number"
            step="0.1"
            name="poids"
            placeholder="Poids (kg)"
            value={formData.poids || ''}
            onChange={handleChange}
          />
          
          <select name="sexe" value={formData.sexe || ''} onChange={handleChange}>
            <option value="">Sélectionner le sexe</option>
            <option value="HOMME">Homme</option>
            <option value="FEMME">Femme</option>
          </select>
          
          <select name="objectif" value={formData.objectif || ''} onChange={handleChange}>
            <option value="">Sélectionner un objectif</option>
            <option value="PERTE_POIDS">Perte de poids</option>
            <option value="PRISE_MASSE">Prise de masse</option>
            <option value="MAINTIEN">Maintien</option>
          </select>
          
          <select name="niveauActivite" value={formData.niveauActivite || ''} onChange={handleChange}>
            <option value="">Sélectionner le niveau d'activité</option>
            <option value="SEDENTAIRE">Sédentaire</option>
            <option value="LEGER">Léger</option>
            <option value="MODERE">Modéré</option>
            <option value="INTENSE">Intense</option>
            <option value="TRES_INTENSE">Très intense</option>
          </select>
          
          <div className="form-actions">
            <button type="submit" disabled={loading}>
              {loading ? 'Enregistrement...' : 'Enregistrer'}
            </button>
            <button type="button" onClick={() => setIsEditing(false)}>
              Annuler
            </button>
          </div>
        </form>
      )}
    </div>
  );
};

export default UserProfile;
```

### Composant Changement de mot de passe
```javascript
// components/ChangePassword.jsx
import { useState } from 'react';
import { changePassword } from '../services/userService';

const ChangePassword = () => {
  const [passwords, setPasswords] = useState({
    ancienMotDePasse: '',
    nouveauMotDePasse: '',
    confirmMotDePasse: ''
  });
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');
  const [loading, setLoading] = useState(false);
  
  const userId = localStorage.getItem('userId');

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');
    setSuccess('');
    
    if (passwords.nouveauMotDePasse !== passwords.confirmMotDePasse) {
      setError('Les mots de passe ne correspondent pas');
      return;
    }
    
    setLoading(true);

    try {
      await changePassword(userId, {
        ancienMotDePasse: passwords.ancienMotDePasse,
        nouveauMotDePasse: passwords.nouveauMotDePasse
      });
      
      setSuccess('Mot de passe modifié avec succès');
      setPasswords({
        ancienMotDePasse: '',
        nouveauMotDePasse: '',
        confirmMotDePasse: ''
      });
    } catch (err) {
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  const handleChange = (e) => {
    setPasswords({
      ...passwords,
      [e.target.name]: e.target.value
    });
  };

  return (
    <div className="change-password">
      <h2>Changer le mot de passe</h2>
      
      {error && <div className="error">{error}</div>}
      {success && <div className="success">{success}</div>}
      
      <form onSubmit={handleSubmit}>
        <input
          type="password"
          name="ancienMotDePasse"
          placeholder="Ancien mot de passe"
          value={passwords.ancienMotDePasse}
          onChange={handleChange}
          required
        />
        
        <input
          type="password"
          name="nouveauMotDePasse"
          placeholder="Nouveau mot de passe"
          value={passwords.nouveauMotDePasse}
          onChange={handleChange}
          required
        />
        
        <input
          type="password"
          name="confirmMotDePasse"
          placeholder="Confirmer le nouveau mot de passe"
          value={passwords.confirmMotDePasse}
          onChange={handleChange}
          required
        />
        
        <button type="submit" disabled={loading}>
          {loading ? 'Modification...' : 'Changer le mot de passe'}
        </button>
      </form>
    </div>
  );
};

export default ChangePassword;
```

---

## 9. TypeScript Interfaces

```typescript
// types/user.types.ts

export interface UserProfile {
  id: number;
  nom: string;
  prenom: string;
  numTel: string;
  adresseEmail: string;
  dateNaissance: string;
  taille: number | null;
  poids: number | null;
  sexe: Sexe | null;
  objectif: Objectif | null;
  niveauActivite: NiveauActivite | null;
  imc: number | null;
  age: number | null;
}

export interface UpdateProfileRequest {
  nom: string;
  prenom: string;
  numTel: string;
  adresseEmail: string;
  dateNaissance: string;
  taille?: number;
  poids?: number;
  sexe?: Sexe;
  objectif?: Objectif;
  niveauActivite?: NiveauActivite;
}

export interface ChangePasswordRequest {
  ancienMotDePasse: string;
  nouveauMotDePasse: string;
}

export enum Sexe {
  HOMME = "HOMME",
  FEMME = "FEMME"
}

export enum Objectif {
  PERTE_POIDS = "PERTE_POIDS",
  PRISE_MASSE = "PRISE_MASSE",
  MAINTIEN = "MAINTIEN"
}

export enum NiveauActivite {
  SEDENTAIRE = "SEDENTAIRE",
  LEGER = "LEGER",
  MODERE = "MODERE",
  INTENSE = "INTENSE",
  TRES_INTENSE = "TRES_INTENSE"
}
```

---

## 10. Notes importantes

1. **Authentification**: Toutes les routes de gestion de profil nécessitent un token JWT valide
2. **Sécurité**: Le mot de passe n'est jamais retourné dans les réponses
3. **IMC**: Calculé automatiquement si taille et poids sont renseignés
4. **Âge**: Calculé automatiquement à partir de la date de naissance
5. **Validation**: Les champs taille et poids doivent être positifs
6. **Unicité**: Email et numéro de téléphone doivent être uniques
