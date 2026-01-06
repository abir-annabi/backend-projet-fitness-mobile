# Solution Erreur 403 - Backend

## Modifications effectuées

### 1. Ajout de logs détaillés dans JwtAuthenticationFilter

Le filtre JWT affiche maintenant:
- L'URI de la requête
- Le header Authorization
- L'email extrait du token
- Si le token est valide ou non

### 2. Ajout de logs dans JwtUtil

JwtUtil affiche maintenant:
- L'email extrait du token
- La validation du token (email match, expiration)
- Les dates d'expiration

### 3. Ajout de l'endpoint manquant

Ajout de `GET /api/programmes/mes-programmes?userId={userId}` dans ProgrammeController

## Comment tester

### 1. Redémarrer le serveur backend

```bash
mvnw spring-boot:run
```

### 2. Tester l'authentification

```bash
curl -X POST http://localhost:8086/api/auth/authentification \
  -H "Content-Type: application/json" \
  -d '{
    "adresseEmail": "abir@gmail.com",
    "motDePasse": "votre_mot_de_passe"
  }'
```

Vous recevrez un token JWT.

### 3. Tester l'endpoint protégé avec le token

```bash
curl -X GET "http://localhost:8086/api/programmes/mes-programmes?userId=1" \
  -H "Authorization: Bearer VOTRE_TOKEN_ICI"
```

### 4. Vérifier les logs dans la console

Vous devriez voir dans les logs:

```
=== JWT Filter Debug ===
Request URI: /api/programmes/mes-programmes
Authorization Header: Bearer eyJhbGciOiJIUzI1NiJ9...
JWT Token: eyJhbGciOiJIUzI1NiJ9...
Extracted Email: abir@gmail.com
User found: abir@gmail.com
JwtUtil - Token validation:
  Email from token: abir@gmail.com
  Expected email: abir@gmail.com
  Email matches: true
  Is expired: false
  Is valid: true
Token is valid!
========================
```

## Problèmes possibles et solutions

### Problème 1: Token expiré

**Symptôme:** `Is expired: true` dans les logs

**Solution:** Générer un nouveau token en se reconnectant

### Problème 2: Email ne correspond pas

**Symptôme:** `Email matches: false` dans les logs

**Solution:** Vérifier que l'utilisateur existe dans la base de données avec cet email

### Problème 3: Secret JWT différent

**Symptôme:** Erreur de parsing du token

**Solution:** Vérifier que `jwt.secret` dans `application.properties` est le même que celui utilisé pour générer le token

### Problème 4: Utilisateur non trouvé

**Symptôme:** `UsernameNotFoundException` dans les logs

**Solution:** 
1. Vérifier que l'utilisateur existe dans la table `users`
2. Vérifier que l'email dans le token correspond à un email dans la base

```sql
-- Vérifier les utilisateurs
SELECT * FROM users;

-- Créer un utilisateur de test si nécessaire
INSERT INTO users (nom, prenom, num_tel, adresse_email, mot_de_passe, date_naissance)
VALUES ('Test', 'User', '0612345678', 'abir@gmail.com', '$2a$10$...', '1990-01-01');
```

### Problème 5: 403 Forbidden persiste

**Causes possibles:**
1. Le token n'est pas envoyé correctement (vérifier le header Authorization)
2. Le token est mal formaté (doit commencer par "Bearer ")
3. L'endpoint n'est pas autorisé dans SecurityConfig

**Solution:**
Vérifier SecurityConfig:

```java
.authorizeHttpRequests(auth -> auth
    .requestMatchers("/api/auth/**").permitAll()
    .anyRequest().authenticated()  // ← Tous les autres endpoints nécessitent authentification
)
```

## Test avec Postman

### 1. Authentification

**POST** `http://localhost:8086/api/auth/authentification`

Headers:
```
Content-Type: application/json
```

Body:
```json
{
  "adresseEmail": "abir@gmail.com",
  "motDePasse": "votre_mot_de_passe"
}
```

Réponse:
```json
{
  "token": "eyJhbGciOiJIUzI1NiJ9...",
  "type": "Bearer",
  "userId": 1,
  "nom": "Abir",
  "prenom": "Test",
  "adresseEmail": "abir@gmail.com"
}
```

### 2. Récupérer les programmes

**GET** `http://localhost:8086/api/programmes/mes-programmes?userId=1`

Headers:
```
Authorization: Bearer eyJhbGciOiJIUzI1NiJ9...
```

Réponse attendue: `200 OK` avec la liste des programmes

## Vérification de la base de données

### Vérifier que l'utilisateur existe

```sql
SELECT id, nom, prenom, adresse_email FROM users WHERE adresse_email = 'abir@gmail.com';
```

### Créer un utilisateur de test

Si l'utilisateur n'existe pas, créez-le:

```sql
-- Le mot de passe doit être hashé avec BCrypt
-- Utilisez l'endpoint d'inscription ou hashez manuellement
INSERT INTO users (nom, prenom, num_tel, adresse_email, mot_de_passe, date_naissance)
VALUES ('Abir', 'Test', '0612345678', 'abir@gmail.com', 
        '$2a$10$YourBCryptHashedPasswordHere', '1990-01-01');
```

Ou utilisez l'endpoint d'inscription:

```bash
curl -X POST http://localhost:8086/api/auth/inscription \
  -H "Content-Type: application/json" \
  -d '{
    "nom": "Abir",
    "prenom": "Test",
    "numTel": "0612345678",
    "adresseEmail": "abir@gmail.com",
    "motDePasse": "password123",
    "dateNaissance": "1990-01-01"
  }'
```

## Configuration actuelle

### application.properties

```properties
spring.datasource.url=jdbc:postgresql://localhost:5432/BDMobile
spring.datasource.username=postgres
spring.datasource.password=abir
server.port=8086
jwt.secret=votreSecretKeyTresLongueEtSecuriseeQuiDoitFaireAuMoins256Bits
jwt.expiration=86400000
```

### Endpoints disponibles

#### Publics (pas d'authentification requise)
- POST `/api/auth/inscription`
- POST `/api/auth/authentification`

#### Protégés (authentification JWT requise)
- GET `/api/programmes/mes-programmes?userId={userId}`
- GET `/api/programmes/actif`
- GET `/api/programmes/historique`
- GET `/api/programmes/statistiques`
- POST `/api/programmes/assigner`
- PUT `/api/programmes/terminer`
- PUT `/api/programmes/pauser`
- PUT `/api/programmes/reprendre`

## Prochaines étapes

1. **Redémarrer le serveur** et observer les logs
2. **Tester avec Postman** pour voir les logs détaillés
3. **Vérifier la base de données** pour s'assurer que l'utilisateur existe
4. **Copier les logs** et les analyser pour identifier le problème exact

## Logs à surveiller

Recherchez dans les logs:
- `=== JWT Filter Debug ===` - Entrée dans le filtre JWT
- `Token is valid!` - Token validé avec succès
- `Token is NOT valid!` - Token rejeté
- `Error in JWT Filter:` - Erreur dans le filtre
- `JwtUtil - Error` - Erreur dans la validation du token
