# 🧪 Tests des Endpoints API

## Base URL
```
http://localhost:8081
```

---

## 1. Test de Santé de l'API

### Endpoint Health Check
```
GET http://localhost:8081/api/test/health
```

**Réponse attendue:**
```json
{
  "status": "OK",
  "message": "API is running",
  "timestamp": "2024-01-20T15:30:00"
}
```

### Endpoint Ping
```
GET http://localhost:8081/api/test/ping
```

**Réponse attendue:**
```
pong
```

---

## 2. Test d'Inscription

```
POST http://localhost:8081/api/auth/inscription
Content-Type: application/json

{
  "nom": "Test",
  "prenom": "User",
  "numTel": "0612345678",
  "adresseEmail": "test@example.com",
  "motDePasse": "password123",
  "dateNaissance": "1990-01-15"
}
```

**Réponse attendue (201):**
```json
{
  "token": "eyJhbGciOiJIUzI1NiJ9...",
  "type": "Bearer",
  "userId": 1,
  "nom": "Test",
  "prenom": "User",
  "adresseEmail": "test@example.com"
}
```

---

## 3. Test d'Authentification

```
POST http://localhost:8081/api/auth/authentification
Content-Type: application/json

{
  "adresseEmail": "test@example.com",
  "motDePasse": "password123"
}
```

**Réponse attendue (200):**
```json
{
  "token": "eyJhbGciOiJIUzI1NiJ9...",
  "type": "Bearer",
  "userId": 1,
  "nom": "Test",
  "prenom": "User",
  "adresseEmail": "test@example.com"
}
```

---

## 4. Vérification de la Base de Données

Après le démarrage, vérifiez que les tables suivantes ont été créées:

### Tables Principales
- ✅ `users`
- ✅ `programmes`
- ✅ `plats`
- ✅ `activites_sportives`
- ✅ `user_programmes`
- ✅ `progression_journaliere`
- ✅ `badges`

### Tables de Liaison
- ✅ `programme_plats`
- ✅ `programme_activites`
- ✅ `progression_plats_consommes`
- ✅ `progression_activites_realisees`
- ✅ `programme_conseils`
- ✅ `plat_ingredients`

---

## 5. Commandes SQL de Vérification

```sql
-- Vérifier les tables créées
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public';

-- Vérifier les utilisateurs
SELECT * FROM users;

-- Vérifier les programmes
SELECT * FROM programmes;

-- Vérifier les user_programmes
SELECT * FROM user_programmes;
```

---

## 6. Ordre de Test Recommandé

1. ✅ **Health Check** - Vérifier que l'API démarre
2. ✅ **Inscription** - Créer un utilisateur
3. ✅ **Authentification** - Se connecter
4. ⏳ **Assigner Programme** - Nécessite des données de test
5. ⏳ **Enregistrer Progression** - Nécessite un programme actif
6. ⏳ **Consulter Statistiques** - Nécessite des progressions

---

## 7. Données de Test à Insérer

### Créer un Programme de Test

```sql
INSERT INTO programmes (nom, description, duree_jours, objectif, image_url)
VALUES (
  'Programme Test 30 jours',
  'Programme de test pour validation',
  30,
  'PERTE_POIDS',
  'https://example.com/image.jpg'
);
```

### Créer des Plats de Test

```sql
INSERT INTO plats (nom, description, calories, categorie, temps_preparation)
VALUES 
  ('Salade Verte', 'Salade fraîche', 150, 'DEJEUNER', 10),
  ('Poulet Grillé', 'Poulet avec légumes', 350, 'DINER', 30),
  ('Yaourt Fruits', 'Yaourt nature avec fruits', 120, 'COLLATION', 5);
```

### Créer des Activités de Test

```sql
INSERT INTO activites_sportives (nom, description, duree_minutes, calories_brulees, niveau, type)
VALUES 
  ('Course à pied', 'Course légère', 30, 300, 'DEBUTANT', 'CARDIO'),
  ('Yoga', 'Séance de yoga', 45, 150, 'DEBUTANT', 'YOGA'),
  ('HIIT', 'Entraînement intensif', 20, 250, 'INTERMEDIAIRE', 'HIIT');
```

---

## 8. Test Complet avec Postman

### Collection Postman

```json
{
  "info": {
    "name": "API Programme Evolution",
    "schema": "https://schema.getpostman.com/json/collection/v2.1.0/collection.json"
  },
  "item": [
    {
      "name": "Health Check",
      "request": {
        "method": "GET",
        "header": [],
        "url": {
          "raw": "http://localhost:8081/api/test/health",
          "protocol": "http",
          "host": ["localhost"],
          "port": "8081",
          "path": ["api", "test", "health"]
        }
      }
    },
    {
      "name": "Inscription",
      "request": {
        "method": "POST",
        "header": [
          {
            "key": "Content-Type",
            "value": "application/json"
          }
        ],
        "body": {
          "mode": "raw",
          "raw": "{\n  \"nom\": \"Test\",\n  \"prenom\": \"User\",\n  \"numTel\": \"0612345678\",\n  \"adresseEmail\": \"test@example.com\",\n  \"motDePasse\": \"password123\",\n  \"dateNaissance\": \"1990-01-15\"\n}"
        },
        "url": {
          "raw": "http://localhost:8081/api/auth/inscription",
          "protocol": "http",
          "host": ["localhost"],
          "port": "8081",
          "path": ["api", "auth", "inscription"]
        }
      }
    },
    {
      "name": "Authentification",
      "request": {
        "method": "POST",
        "header": [
          {
            "key": "Content-Type",
            "value": "application/json"
          }
        ],
        "body": {
          "mode": "raw",
          "raw": "{\n  \"adresseEmail\": \"test@example.com\",\n  \"motDePasse\": \"password123\"\n}"
        },
        "url": {
          "raw": "http://localhost:8081/api/auth/authentification",
          "protocol": "http",
          "host": ["localhost"],
          "port": "8081",
          "path": ["api", "auth", "authentification"]
        }
      }
    }
  ]
}
```

---

## 9. Checklist de Vérification

### Démarrage
- [ ] Le serveur démarre sans erreur
- [ ] Port 8081 est accessible
- [ ] Connexion à PostgreSQL réussie
- [ ] Tables créées automatiquement

### Endpoints de Base
- [ ] `/api/test/health` retourne 200
- [ ] `/api/test/ping` retourne "pong"
- [ ] `/api/auth/inscription` fonctionne
- [ ] `/api/auth/authentification` fonctionne

### Base de Données
- [ ] Table `users` existe
- [ ] Table `programmes` existe
- [ ] Table `user_programmes` existe
- [ ] Table `progression_journaliere` existe
- [ ] Table `badges` existe

### Sécurité
- [ ] Les mots de passe sont hashés
- [ ] Les tokens JWT sont générés
- [ ] Les endpoints protégés nécessitent un token

---

## 10. Résolution des Problèmes Courants

### Erreur: "Table doesn't exist"
**Solution:** Vérifier `spring.jpa.hibernate.ddl-auto=update` dans `application.properties`

### Erreur: "Connection refused"
**Solution:** Vérifier que PostgreSQL est démarré et accessible

### Erreur: "Circular reference"
**Solution:** Les annotations `@JsonIgnoreProperties` ont été ajoutées

### Erreur: "Bean creation failed"
**Solution:** Vérifier que tous les repositories sont créés

---

## 11. Logs à Surveiller

### Logs de Succès
```
Started SecurityApplication in X seconds
Tomcat started on port(s): 8081
HikariPool-1 - Start completed
```

### Logs d'Erreur à Éviter
```
Error creating bean
Circular dependency
Table not found
Connection refused
```

---

## 12. Commande de Démarrage

```bash
# Avec Maven Wrapper
./mvnw spring-boot:run

# Ou avec Maven installé
mvn spring-boot:run

# Ou depuis l'IDE
Run SecurityApplication.java
```

---

## ✅ Statut Actuel

- ✅ Entités créées
- ✅ Repositories créés
- ✅ Services créés
- ✅ Controllers créés
- ✅ DTOs créés
- ✅ Annotations JSON ajoutées
- ✅ Endpoint de test créé

**Le projet est prêt à être testé!**
