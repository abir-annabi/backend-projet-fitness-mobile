# Liste Complète des Endpoints API

## Configuration Actuelle des Rôles

**Tous les utilisateurs authentifiés ont:** `ROLE_USER`

**Configuration Spring Security:**
```java
.authorizeHttpRequests(auth -> auth
    .requestMatchers("/api/auth/**").permitAll()
    .anyRequest().authenticated()
)
```

## 📋 Endpoints par Catégorie

---

## 1. 🔐 Authentification (`/api/auth`)

### POST `/api/auth/inscription`
- **Rôle requis:** Aucun (Public)
- **Description:** Créer un nouveau compte utilisateur
- **Body:**
```json
{
  "nom": "string",
  "prenom": "string",
  "numTel": "string",
  "adresseEmail": "string",
  "motDePasse": "string",
  "dateNaissance": "YYYY-MM-DD"
}
```
- **Response:** Token JWT + informations utilisateur

### POST `/api/auth/authentification`
- **Rôle requis:** Aucun (Public)
- **Description:** Se connecter avec email et mot de passe
- **Body:**
```json
{
  "adresseEmail": "string",
  "motDePasse": "string"
}
```
- **Response:** Token JWT + informations utilisateur

---

## 2. 📋 Programmes (`/api/programmes`)

### GET `/api/programmes`
- **Rôle requis:** `ROLE_USER` (Authentifié)
- **Description:** Liste tous les programmes disponibles
- **Headers:** `Authorization: Bearer {token}`
- **Response:** Liste de programmes

### GET `/api/programmes/{id}`
- **Rôle requis:** `ROLE_USER` (Authentifié)
- **Description:** Détails d'un programme spécifique
- **Headers:** `Authorization: Bearer {token}`
- **Response:** Programme

### GET `/api/programmes/mes-programmes`
- **Rôle requis:** `ROLE_USER` (Authentifié)
- **Description:** Liste des programmes de l'utilisateur
- **Headers:** `Authorization: Bearer {token}`
- **Query Params:** `userId` (Long)
- **Response:** Liste de UserProgramme

### POST `/api/programmes/assigner`
- **Rôle requis:** `ROLE_USER` (Authentifié)
- **Description:** Assigner un programme à l'utilisateur
- **Headers:** `Authorization: Bearer {token}`
- **Body:**
```json
{
  "programmeId": 1,
  "dateDebut": "YYYY-MM-DD",
  "poidsDebut": 85.5,
  "poidsObjectif": 75.0
}
```
- **Response:** UserProgramme créé

### GET `/api/programmes/actif`
- **Rôle requis:** `ROLE_USER` (Authentifié)
- **Description:** Programme actif de l'utilisateur
- **Headers:** `Authorization: Bearer {token}`
- **Response:** UserProgramme actif

### GET `/api/programmes/historique`
- **Rôle requis:** `ROLE_USER` (Authentifié)
- **Description:** Historique des programmes de l'utilisateur
- **Headers:** `Authorization: Bearer {token}`
- **Response:** Liste de UserProgramme

### GET `/api/programmes/statistiques`
- **Rôle requis:** `ROLE_USER` (Authentifié)
- **Description:** Statistiques de progression
- **Headers:** `Authorization: Bearer {token}`
- **Response:** StatistiquesResponse

### PUT `/api/programmes/terminer`
- **Rôle requis:** `ROLE_USER` (Authentifié)
- **Description:** Terminer le programme actif
- **Headers:** `Authorization: Bearer {token}`
- **Response:** Message de confirmation

### PUT `/api/programmes/pauser`
- **Rôle requis:** `ROLE_USER` (Authentifié)
- **Description:** Mettre en pause le programme actif
- **Headers:** `Authorization: Bearer {token}`
- **Response:** Message de confirmation

### PUT `/api/programmes/reprendre`
- **Rôle requis:** `ROLE_USER` (Authentifié)
- **Description:** Reprendre le programme en pause
- **Headers:** `Authorization: Bearer {token}`
- **Response:** Message de confirmation

---

## 3. 🍽️ Plats (`/api/plats`)

### GET `/api/plats`
- **Rôle requis:** `ROLE_USER` (Authentifié)
- **Description:** Liste tous les plats
- **Headers:** `Authorization: Bearer {token}`
- **Response:** Liste de plats

### GET `/api/plats/{id}`
- **Rôle requis:** `ROLE_USER` (Authentifié)
- **Description:** Détails d'un plat
- **Headers:** `Authorization: Bearer {token}`
- **Response:** Plat

### GET `/api/plats/categorie/{categorie}`
- **Rôle requis:** `ROLE_USER` (Authentifié)
- **Description:** Plats par catégorie
- **Headers:** `Authorization: Bearer {token}`
- **Response:** Liste de plats

### POST `/api/plats`
- **Rôle requis:** `ROLE_USER` (Authentifié)
- **Description:** Créer un nouveau plat
- **Headers:** `Authorization: Bearer {token}`
- **Body:**
```json
{
  "nom": "string",
  "description": "string",
  "categorie": "string",
  "calories": 500,
  "tempsPreparation": 30,
  "imageUrl": "string"
}
```
- **Response:** Plat créé

### PUT `/api/plats/{id}`
- **Rôle requis:** `ROLE_USER` (Authentifié)
- **Description:** Modifier un plat
- **Headers:** `Authorization: Bearer {token}`
- **Body:** Plat modifié
- **Response:** Plat mis à jour

### DELETE `/api/plats/{id}`
- **Rôle requis:** `ROLE_USER` (Authentifié)
- **Description:** Supprimer un plat
- **Headers:** `Authorization: Bearer {token}`
- **Response:** 204 No Content

---

## 4. 👤 Utilisateur (`/api/user`)

### GET `/api/user/profile/{userId}`
- **Rôle requis:** `ROLE_USER` (Authentifié)
- **Description:** Récupérer le profil utilisateur
- **Headers:** `Authorization: Bearer {token}`
- **Response:** UserProfileResponse

### PUT `/api/user/profile/{userId}`
- **Rôle requis:** `ROLE_USER` (Authentifié)
- **Description:** Mettre à jour le profil
- **Headers:** `Authorization: Bearer {token}`
- **Body:**
```json
{
  "nom": "string",
  "prenom": "string",
  "numTel": "string",
  "poids": 80.5,
  "taille": 175,
  "sexe": "M",
  "objectif": "PERTE_POIDS",
  "niveauActivite": "MODERE"
}
```
- **Response:** UserProfileResponse mis à jour

### PUT `/api/user/change-password/{userId}`
- **Rôle requis:** `ROLE_USER` (Authentifié)
- **Description:** Changer le mot de passe
- **Headers:** `Authorization: Bearer {token}`
- **Body:**
```json
{
  "ancienMotDePasse": "string",
  "nouveauMotDePasse": "string"
}
```
- **Response:** Message de confirmation

### DELETE `/api/user/profile/{userId}`
- **Rôle requis:** `ROLE_USER` (Authentifié)
- **Description:** Supprimer le compte
- **Headers:** `Authorization: Bearer {token}`
- **Response:** Message de confirmation

---

## 5. 📊 Progression (`/api/progression`)

### POST `/api/progression/enregistrer`
- **Rôle requis:** `ROLE_USER` (Authentifié)
- **Description:** Enregistrer la progression du jour
- **Headers:** `Authorization: Bearer {token}`
- **Body:**
```json
{
  "date": "YYYY-MM-DD",
  "platsConsommes": [1, 2, 3],
  "activitesRealisees": [1, 2],
  "caloriesConsommees": 1800,
  "caloriesBrulees": 500,
  "poids": 84.2,
  "notes": "string"
}
```
- **Response:** ProgressionJournaliere créée

### GET `/api/progression/historique`
- **Rôle requis:** `ROLE_USER` (Authentifié)
- **Description:** Historique de progression
- **Headers:** `Authorization: Bearer {token}`
- **Response:** Liste de ProgressionJournaliere

### GET `/api/progression/aujourd-hui`
- **Rôle requis:** `ROLE_USER` (Authentifié)
- **Description:** Progression du jour
- **Headers:** `Authorization: Bearer {token}`
- **Response:** ProgressionJournaliere ou message

---

## 6. 🧪 Test (`/api/test`)

### GET `/api/test/health`
- **Rôle requis:** `ROLE_USER` (Authentifié)
- **Description:** Vérifier l'état de l'API
- **Headers:** `Authorization: Bearer {token}`
- **Response:**
```json
{
  "status": "OK",
  "message": "API is running",
  "timestamp": "2025-11-29T12:00:00"
}
```

### GET `/api/test/ping`
- **Rôle requis:** `ROLE_USER` (Authentifié)
- **Description:** Test de connectivité
- **Headers:** `Authorization: Bearer {token}`
- **Response:** "pong"

---

## 📊 Résumé par Rôle

### Endpoints Publics (Aucune authentification)
- `POST /api/auth/inscription`
- `POST /api/auth/authentification`

### Endpoints ROLE_USER (Authentification requise)
Tous les autres endpoints nécessitent le rôle `ROLE_USER`:
- `/api/programmes/**` (10 endpoints)
- `/api/plats/**` (6 endpoints)
- `/api/user/**` (4 endpoints)
- `/api/progression/**` (3 endpoints)
- `/api/test/**` (2 endpoints)

**Total:** 2 endpoints publics + 25 endpoints authentifiés = **27 endpoints**

---

## 🔒 Sécurité

### Headers Requis pour Endpoints Authentifiés
```
Authorization: Bearer eyJhbGciOiJIUzI1NiJ9...
Content-Type: application/json
```

### Codes de Réponse HTTP
- `200 OK` - Succès
- `201 Created` - Ressource créée
- `204 No Content` - Suppression réussie
- `400 Bad Request` - Données invalides
- `401 Unauthorized` - Token manquant ou invalide
- `403 Forbidden` - Accès refusé (pas de rôle)
- `404 Not Found` - Ressource non trouvée
- `500 Internal Server Error` - Erreur serveur

---

## 🎯 Recommandations

### Pour Ajouter des Rôles Administrateur

Si vous voulez ajouter un rôle `ADMIN` pour certains endpoints:

1. **Modifier SecurityConfig.java:**
```java
.authorizeHttpRequests(auth -> auth
    .requestMatchers("/api/auth/**").permitAll()
    .requestMatchers("/api/plats/**").hasRole("ADMIN")  // Seuls les admins
    .requestMatchers("/api/programmes/**").hasAnyRole("USER", "ADMIN")
    .anyRequest().authenticated()
)
```

2. **Ajouter le rôle dans la base de données:**
```sql
ALTER TABLE users ADD COLUMN role VARCHAR(20) DEFAULT 'USER';
UPDATE users SET role = 'ADMIN' WHERE adresse_email = 'admin@example.com';
```

3. **Modifier CustomUserDetailsService:**
```java
return new org.springframework.security.core.userdetails.User(
    user.getAdresseEmail(),
    user.getMotDePasse(),
    Collections.singletonList(
        new SimpleGrantedAuthority("ROLE_" + user.getRole())
    )
);
```

### Endpoints à Protéger avec ADMIN

Recommandations d'endpoints qui devraient être réservés aux admins:
- `POST /api/plats` - Créer un plat
- `PUT /api/plats/{id}` - Modifier un plat
- `DELETE /api/plats/{id}` - Supprimer un plat
- `POST /api/programmes` - Créer un programme (à ajouter)
- `PUT /api/programmes/{id}` - Modifier un programme (à ajouter)
- `DELETE /api/programmes/{id}` - Supprimer un programme (à ajouter)

---

## 📱 Utilisation Frontend

### Exemple Kotlin/Android

```kotlin
// Service API
interface ApiService {
    @GET("api/programmes")
    suspend fun getProgrammes(): List<Programme>
    
    @POST("api/programmes/assigner")
    suspend fun assignerProgramme(
        @Body request: UserProgrammeRequest
    ): UserProgramme
    
    @GET("api/programmes/statistiques")
    suspend fun getStatistiques(): StatistiquesResponse
}

// Intercepteur pour ajouter le token
class AuthInterceptor(private val tokenProvider: TokenProvider) : Interceptor {
    override fun intercept(chain: Interceptor.Chain): Response {
        val token = tokenProvider.getToken()
        val request = chain.request().newBuilder()
            .addHeader("Authorization", "Bearer $token")
            .build()
        return chain.proceed(request)
    }
}
```

---

## 🔄 Mise à Jour

**Dernière mise à jour:** 29 novembre 2025  
**Version API:** 1.0  
**Port:** 8091
