# 📚 Documentation Complète API Backend

## 🌐 Configuration Serveur

**URL de base:** `http://localhost:8099`  
**Port:** 8099  
**Authentification:** JWT Bearer Token  
**Format:** JSON  

---

## 🔐 1. AUTHENTIFICATION (`/api/auth`)

### 1.1 Inscription
```http
POST /api/auth/inscription
Content-Type: application/json
```

**Body:**
```json
{
  "nom": "Dupont",
  "prenom": "Jean",
  "numtel": "0123456789",
  "adresseemail": "jean.dupont@email.com",
  "mdp": "motdepasse123",
  "dateNaissance": "1990-05-15"
}
```

**Réponse (201 Created):**
```json
{
  "token": "eyJhbGciOiJIUzI1NiJ9...",
  "type": "Bearer",
  "userId": 1,
  "email": "jean.dupont@email.com",
  "nom": "Dupont",
  "prenom": "Jean"
}
```

### 1.2 Connexion
```http
POST /api/auth/authentification
Content-Type: application/json
```

**Body:**
```json
{
  "adresseemail": "jean.dupont@email.com",
  "mdp": "motdepasse123"
}
```

**Réponse (200 OK):**
```json
{
  "token": "eyJhbGciOiJIUzI1NiJ9...",
  "type": "Bearer",
  "userId": 1,
  "email": "jean.dupont@email.com",
  "nom": "Dupont",
  "prenom": "Jean"
}
```

---

## 🤖 2. CHATBOT (`/api/chatbot`)

### 2.1 Envoyer un Message
```http
POST /api/chatbot/message/{userId}
Authorization: Bearer {token}
Content-Type: application/json
```

**Body:**
```json
{
  "conversationId": null,
  "message": "Bonjour, j'aimerais des conseils nutrition"
}
```

**Réponse (200 OK):**
```json
{
  "conversationId": 1,
  "userMessage": "Bonjour, j'aimerais des conseils nutrition",
  "assistantMessage": "Bonjour ! Je serais ravi de vous aider avec vos questions nutrition...",
  "timestamp": "2025-12-28T13:45:30"
}
```

### 2.2 Liste des Conversations
```http
GET /api/chatbot/conversations/{userId}
Authorization: Bearer {token}
```

**Réponse (200 OK):**
```json
[
  {
    "id": 1,
    "titre": "Conseils nutrition",
    "dateCreation": "2025-12-28T10:30:00",
    "derniereActivite": "2025-12-28T13:45:30",
    "messages": [
      {
        "id": 1,
        "role": "user",
        "contenu": "Bonjour, j'aimerais des conseils nutrition",
        "timestamp": "2025-12-28T13:45:00"
      },
      {
        "id": 2,
        "role": "assistant",
        "contenu": "Bonjour ! Je serais ravi de vous aider...",
        "timestamp": "2025-12-28T13:45:30"
      }
    ]
  }
]
```

### 2.3 Détails d'une Conversation
```http
GET /api/chatbot/conversation/{conversationId}
Authorization: Bearer {token}
```

### 2.4 Supprimer une Conversation
```http
DELETE /api/chatbot/conversation/{conversationId}
Authorization: Bearer {token}
```

**Réponse (200 OK):**
```json
{
  "message": "Conversation supprimée avec succès"
}
```

---

## 🏃‍♂️ 3. PROGRAMMES (`/api/programmes`)

### 3.1 Liste de Tous les Programmes
```http
GET /api/programmes
Authorization: Bearer {token}
```

**Réponse (200 OK):**
```json
[
  {
    "id": 1,
    "nom": "Programme Débutant",
    "description": "Programme pour débuter en fitness",
    "dureeJours": 30,
    "niveauDifficulte": "DEBUTANT",
    "objectif": "PERTE_POIDS",
    "activitesSportives": [
      {
        "id": 1,
        "nom": "Course à pied",
        "description": "Courir 30 minutes",
        "dureeMinutes": 30,
        "type": "CARDIO"
      }
    ]
  }
]
```

### 3.2 Détails d'un Programme
```http
GET /api/programmes/{id}
Authorization: Bearer {token}
```

### 3.3 Assigner un Programme
```http
POST /api/programmes/assigner
Authorization: Bearer {token}
Content-Type: application/json
```

**Body:**
```json
{
  "programmeId": 1,
  "dateDebut": "2025-12-28",
  "objectifPersonnel": "Perdre 5kg"
}
```

### 3.4 Programme Actif de l'Utilisateur
```http
GET /api/programmes/actif
Authorization: Bearer {token}
```

### 3.5 Historique des Programmes
```http
GET /api/programmes/historique
Authorization: Bearer {token}
```

### 3.6 Statistiques
```http
GET /api/programmes/statistiques
Authorization: Bearer {token}
```

### 3.7 Actions sur le Programme
```http
PUT /api/programmes/terminer
PUT /api/programmes/pauser
PUT /api/programmes/reprendre
Authorization: Bearer {token}
```

---

## 👤 4. PROFIL UTILISATEUR (`/api/user`)

### 4.1 Récupérer le Profil
```http
GET /api/user/profile/{userId}
Authorization: Bearer {token}
```

**Réponse (200 OK):**
```json
{
  "id": 1,
  "nom": "Dupont",
  "prenom": "Jean",
  "email": "jean.dupont@email.com",
  "numtel": "0123456789",
  "dateNaissance": "1990-05-15",
  "dateInscription": "2025-12-28T10:00:00"
}
```

### 4.2 Modifier le Profil
```http
PUT /api/user/profile/{userId}
Authorization: Bearer {token}
Content-Type: application/json
```

**Body:**
```json
{
  "nom": "Dupont",
  "prenom": "Jean",
  "numtel": "0123456789"
}
```

### 4.3 Changer le Mot de Passe
```http
PUT /api/user/change-password/{userId}
Authorization: Bearer {token}
Content-Type: application/json
```

**Body:**
```json
{
  "ancienMotDePasse": "ancien123",
  "nouveauMotDePasse": "nouveau456",
  "confirmationMotDePasse": "nouveau456"
}
```

### 4.4 Supprimer le Compte
```http
DELETE /api/user/profile/{userId}
Authorization: Bearer {token}
```

---

## 🍽️ 5. PLATS (`/api/plats`)

### 5.1 Liste de Tous les Plats
```http
GET /api/plats
Authorization: Bearer {token}
```

**Réponse (200 OK):**
```json
[
  {
    "id": 1,
    "nom": "Salade César",
    "description": "Salade avec poulet grillé",
    "calories": 350,
    "proteines": 25.5,
    "glucides": 15.2,
    "lipides": 18.7,
    "categorie": "SALADE",
    "tempsPreparation": 15,
    "ingredients": ["Laitue", "Poulet", "Parmesan", "Croûtons"],
    "instructions": "Mélanger tous les ingrédients..."
  }
]
```

### 5.2 Détails d'un Plat
```http
GET /api/plats/{id}
Authorization: Bearer {token}
```

### 5.3 Plats par Catégorie
```http
GET /api/plats/categorie/{categorie}
Authorization: Bearer {token}
```

**Catégories disponibles:** `PETIT_DEJEUNER`, `DEJEUNER`, `DINER`, `COLLATION`, `SALADE`, `DESSERT`

### 5.4 Créer un Plat (Admin)
```http
POST /api/plats
Authorization: Bearer {token}
Content-Type: application/json
```

### 5.5 Modifier un Plat (Admin)
```http
PUT /api/plats/{id}
Authorization: Bearer {token}
Content-Type: application/json
```

### 5.6 Supprimer un Plat (Admin)
```http
DELETE /api/plats/{id}
Authorization: Bearer {token}
```

---

## 📈 6. PROGRESSION (`/api/progression`)

### 6.1 Enregistrer une Progression
```http
POST /api/progression/enregistrer
Authorization: Bearer {token}
Content-Type: application/json
```

**Body:**
```json
{
  "date": "2025-12-28",
  "poids": 75.5,
  "activitesRealisees": [
    {
      "activiteId": 1,
      "dureeRealisee": 30,
      "caloriesBrulees": 250,
      "notes": "Bonne séance"
    }
  ],
  "platsConsommes": [
    {
      "platId": 1,
      "quantite": 1.0,
      "moment": "DEJEUNER"
    }
  ],
  "humeur": "BONNE",
  "niveauEnergie": 8,
  "qualiteSommeil": 7,
  "notes": "Journée productive"
}
```

### 6.2 Historique des Progressions
```http
GET /api/progression/historique
Authorization: Bearer {token}
```

### 6.3 Progression du Jour
```http
GET /api/progression/aujourd-hui
Authorization: Bearer {token}
```

---

## 🧪 7. TESTS (`/api/test`)

### 7.1 Vérification de Santé
```http
GET /api/test/health
```

**Réponse (200 OK):**
```json
{
  "status": "OK",
  "message": "API is running",
  "timestamp": "2025-12-28T13:45:30"
}
```

### 7.2 Ping
```http
GET /api/test/ping
```

**Réponse (200 OK):**
```
pong
```

---

## 🔒 Authentification JWT

### Headers Requis
```http
Authorization: Bearer eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJ1c2VyQGV4YW1wbGUuY29tIiwiaWF0IjoxNjQwOTk1MjAwLCJleHAiOjE2NDA5OTg4MDB9.signature
Content-Type: application/json
```

### Gestion des Erreurs d'Authentification

**401 Unauthorized:**
```json
{
  "message": "Token invalide ou expiré"
}
```

**403 Forbidden:**
```json
{
  "message": "Accès refusé"
}
```

---

## 📱 Modèles de Données Frontend

### User
```typescript
interface User {
  id: number;
  nom: string;
  prenom: string;
  email: string;
  numtel: string;
  dateNaissance: string;
  dateInscription: string;
}
```

### Programme
```typescript
interface Programme {
  id: number;
  nom: string;
  description: string;
  dureeJours: number;
  niveauDifficulte: 'DEBUTANT' | 'INTERMEDIAIRE' | 'AVANCE';
  objectif: 'PERTE_POIDS' | 'PRISE_MASSE' | 'ENDURANCE' | 'FORCE';
  activitesSportives: ActiviteSportive[];
}
```

### ActiviteSportive
```typescript
interface ActiviteSportive {
  id: number;
  nom: string;
  description: string;
  dureeMinutes: number;
  type: 'CARDIO' | 'MUSCULATION' | 'YOGA' | 'STRETCHING';
}
```

### Plat
```typescript
interface Plat {
  id: number;
  nom: string;
  description: string;
  calories: number;
  proteines: number;
  glucides: number;
  lipides: number;
  categorie: 'PETIT_DEJEUNER' | 'DEJEUNER' | 'DINER' | 'COLLATION' | 'SALADE' | 'DESSERT';
  tempsPreparation: number;
  ingredients: string[];
  instructions: string;
}
```

### ChatMessage
```typescript
interface ChatMessage {
  id: number;
  role: 'user' | 'assistant';
  contenu: string;
  timestamp: string;
}
```

### Conversation
```typescript
interface Conversation {
  id: number;
  titre: string;
  dateCreation: string;
  derniereActivite: string;
  messages: ChatMessage[];
}
```

---

## 🚨 Gestion des Erreurs

### Codes de Statut HTTP

| Code | Signification | Description |
|------|---------------|-------------|
| 200 | OK | Requête réussie |
| 201 | Created | Ressource créée |
| 400 | Bad Request | Données invalides |
| 401 | Unauthorized | Non authentifié |
| 403 | Forbidden | Accès refusé |
| 404 | Not Found | Ressource non trouvée |
| 500 | Internal Server Error | Erreur serveur |

### Format des Erreurs
```json
{
  "message": "Description de l'erreur",
  "timestamp": "2025-12-28T13:45:30",
  "status": 400,
  "error": "Bad Request",
  "path": "/api/endpoint"
}
```

---

## 🔧 Configuration Frontend

### Base URL
```typescript
const API_BASE_URL = 'http://localhost:8099/api';
```

### Service HTTP (Exemple Angular)
```typescript
@Injectable()
export class ApiService {
  private baseUrl = 'http://localhost:8099/api';
  
  constructor(private http: HttpClient) {}
  
  private getHeaders(): HttpHeaders {
    const token = localStorage.getItem('token');
    return new HttpHeaders({
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`
    });
  }
  
  // Authentification
  login(credentials: LoginRequest): Observable<AuthResponse> {
    return this.http.post<AuthResponse>(`${this.baseUrl}/auth/authentification`, credentials);
  }
  
  register(userData: RegisterRequest): Observable<AuthResponse> {
    return this.http.post<AuthResponse>(`${this.baseUrl}/auth/inscription`, userData);
  }
  
  // Programmes
  getAllProgrammes(): Observable<Programme[]> {
    return this.http.get<Programme[]>(`${this.baseUrl}/programmes`, { headers: this.getHeaders() });
  }
  
  // ChatBot
  sendMessage(userId: number, message: ChatRequest): Observable<ChatResponse> {
    return this.http.post<ChatResponse>(`${this.baseUrl}/chatbot/message/${userId}`, message, { headers: this.getHeaders() });
  }
}
```

---

## 📋 Checklist d'Intégration Frontend

### ✅ Authentification
- [ ] Écran de connexion
- [ ] Écran d'inscription
- [ ] Stockage sécurisé du token JWT
- [ ] Intercepteur HTTP pour ajouter le token
- [ ] Gestion de l'expiration du token
- [ ] Déconnexion automatique

### ✅ Programmes
- [ ] Liste des programmes disponibles
- [ ] Détails d'un programme
- [ ] Assignation d'un programme
- [ ] Suivi du programme actif
- [ ] Historique des programmes

### ✅ ChatBot
- [ ] Interface de chat
- [ ] Envoi de messages
- [ ] Affichage des réponses
- [ ] Historique des conversations
- [ ] Gestion des conversations multiples

### ✅ Profil Utilisateur
- [ ] Affichage du profil
- [ ] Modification du profil
- [ ] Changement de mot de passe
- [ ] Suppression du compte

### ✅ Plats et Nutrition
- [ ] Catalogue des plats
- [ ] Filtrage par catégorie
- [ ] Détails nutritionnels
- [ ] Ajout aux repas

### ✅ Progression
- [ ] Saisie de la progression quotidienne
- [ ] Graphiques de progression
- [ ] Historique des données
- [ ] Statistiques personnalisées

---

## 🔐 Sécurité

### ⚠️ Points Importants
1. **Stockage du Token:** Utilisez un stockage sécurisé (Keychain iOS, Keystore Android)
2. **HTTPS:** Utilisez HTTPS en production
3. **Validation:** Validez toutes les données côté frontend ET backend
4. **Gestion des Erreurs:** Ne pas exposer d'informations sensibles dans les messages d'erreur
5. **Timeout:** Implémentez des timeouts pour les requêtes HTTP

### 🛡️ Bonnes Pratiques
- Intercepter les erreurs 401/403 pour rediriger vers la connexion
- Implémenter un refresh token si nécessaire
- Chiffrer les données sensibles stockées localement
- Valider les certificats SSL/TLS
- Implémenter une politique de retry pour les requêtes échouées

---

## 📞 Support et Contact

**Backend Developer:** Équipe Backend  
**Port du serveur:** 8099  
**Base de données:** PostgreSQL  
**Version API:** 1.0  

**Documentation mise à jour le:** 28 décembre 2025

---

**Bon développement ! 🚀**