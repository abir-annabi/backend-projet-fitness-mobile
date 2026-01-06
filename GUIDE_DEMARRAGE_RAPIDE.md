# 🚀 Guide de Démarrage Rapide

## Prérequis

- ✅ Java 17 ou supérieur
- ✅ PostgreSQL installé et démarré
- ✅ Maven (ou utiliser mvnw inclus)
- ✅ Base de données `BDMobile` créée

---

## Étape 1: Vérifier PostgreSQL

```bash
# Vérifier que PostgreSQL est démarré
# Windows
pg_ctl status

# Vérifier la connexion
psql -U postgres -d BDMobile
```

Si la base n'existe pas:
```sql
CREATE DATABASE BDMobile;
```

---

## Étape 2: Configuration

Le fichier `application.properties` est déjà configuré:
```properties
spring.datasource.url=jdbc:postgresql://localhost:5432/BDMobile
spring.datasource.username=postgres
spring.datasource.password=abir
server.port=8086
```

⚠️ **Modifiez le mot de passe si nécessaire!**

---

## Étape 3: Démarrer l'Application

### Option A: Avec Maven Wrapper (Recommandé)
```bash
./mvnw spring-boot:run
```

### Option B: Avec Maven installé
```bash
mvn spring-boot:run
```

### Option C: Depuis l'IDE
1. Ouvrir `SecurityApplication.java`
2. Cliquer sur "Run" ou "Debug"

---

## Étape 4: Vérifier le Démarrage

### Logs de Succès
Vous devriez voir:
```
Started SecurityApplication in X.XXX seconds
Tomcat started on port(s): 8086
```

### Test Rapide
Ouvrir dans le navigateur ou Postman:
```
http://localhost:8086/api/test/health
```

Réponse attendue:
```json
{
  "status": "OK",
  "message": "API is running",
  "timestamp": "2024-01-20T..."
}
```

---

## Étape 5: Insérer les Données de Test

### Option A: Via pgAdmin ou psql
1. Ouvrir le fichier `test-data.sql`
2. Exécuter le script dans la base `BDMobile`

### Option B: Via ligne de commande
```bash
psql -U postgres -d BDMobile -f test-data.sql
```

---

## Étape 6: Tester l'API

### 1. Créer un Utilisateur
```bash
POST http://localhost:8086/api/auth/inscription
Content-Type: application/json

{
  "nom": "Dupont",
  "prenom": "Jean",
  "numTel": "0612345678",
  "adresseEmail": "jean.dupont@test.com",
  "motDePasse": "password123",
  "dateNaissance": "1990-05-15"
}
```

### 2. Se Connecter
```bash
POST http://localhost:8086/api/auth/authentification
Content-Type: application/json

{
  "adresseEmail": "jean.dupont@test.com",
  "motDePasse": "password123"
}
```

**Copier le token reçu!**

### 3. Assigner un Programme
```bash
POST http://localhost:8086/api/programmes/assigner
Authorization: Bearer {VOTRE_TOKEN}
Content-Type: application/json

{
  "programmeId": 1,
  "poidsDebut": 80.5,
  "poidsObjectif": 75.0
}
```

### 4. Enregistrer une Progression
```bash
POST http://localhost:8086/api/progression/enregistrer
Authorization: Bearer {VOTRE_TOKEN}
Content-Type: application/json

{
  "platIds": [1, 4, 7],
  "activiteIds": [1, 4],
  "poidsJour": 80.2,
  "notes": "Bonne journée!"
}
```

### 5. Consulter les Statistiques
```bash
GET http://localhost:8086/api/programmes/statistiques
Authorization: Bearer {VOTRE_TOKEN}
```

---

## Étape 7: Vérifier la Base de Données

```sql
-- Voir les utilisateurs
SELECT * FROM users;

-- Voir les programmes
SELECT * FROM programmes;

-- Voir les programmes assignés
SELECT * FROM user_programmes;

-- Voir les progressions
SELECT * FROM progression_journaliere;

-- Voir les badges
SELECT * FROM badges;
```

---

## 🎯 Endpoints Disponibles

### Authentification (Public)
- `POST /api/auth/inscription` - Créer un compte
- `POST /api/auth/authentification` - Se connecter

### Test (Public)
- `GET /api/test/health` - Vérifier l'état de l'API
- `GET /api/test/ping` - Test simple

### Programmes (Protégé - Token requis)
- `POST /api/programmes/assigner` - Assigner un programme
- `GET /api/programmes/actif` - Programme actif
- `GET /api/programmes/historique` - Historique des programmes
- `GET /api/programmes/statistiques` - Statistiques complètes
- `PUT /api/programmes/terminer` - Terminer le programme
- `PUT /api/programmes/pauser` - Mettre en pause
- `PUT /api/programmes/reprendre` - Reprendre

### Progression (Protégé - Token requis)
- `POST /api/progression/enregistrer` - Enregistrer la journée
- `GET /api/progression/historique` - Historique des progressions
- `GET /api/progression/aujourd-hui` - Progression du jour

---

## 🐛 Résolution des Problèmes

### Erreur: "Connection refused"
**Cause:** PostgreSQL n'est pas démarré
**Solution:**
```bash
# Windows
pg_ctl start -D "C:\Program Files\PostgreSQL\XX\data"

# Ou via Services Windows
services.msc → PostgreSQL → Démarrer
```

### Erreur: "Table doesn't exist"
**Cause:** Les tables ne sont pas créées
**Solution:** Vérifier `spring.jpa.hibernate.ddl-auto=update` dans `application.properties`

### Erreur: "Port 8086 already in use"
**Cause:** Le port est déjà utilisé
**Solution:** Changer le port dans `application.properties`:
```properties
server.port=8087
```

### Erreur: "Authentication failed"
**Cause:** Mauvais mot de passe PostgreSQL
**Solution:** Modifier dans `application.properties`:
```properties
spring.datasource.password=VOTRE_MOT_DE_PASSE
```

### Erreur: "Circular reference"
**Cause:** Relations bidirectionnelles
**Solution:** Déjà corrigé avec `@JsonIgnoreProperties`

---

## 📊 Structure de la Base de Données

```
users
├── id (PK)
├── nom
├── prenom
├── num_tel (unique)
├── adresse_email (unique)
├── mot_de_passe (hashé)
├── date_naissance
├── taille
├── poids
├── sexe
├── objectif
└── niveau_activite

programmes
├── id (PK)
├── nom
├── description
├── duree_jours
├── objectif
└── image_url

user_programmes
├── id (PK)
├── user_id (FK)
├── programme_id (FK)
├── date_debut
├── date_fin_prevue
├── statut
├── poids_debut
├── poids_actuel
├── poids_objectif
└── date_fin

progression_journaliere
├── id (PK)
├── user_programme_id (FK)
├── date
├── jour_programme
├── poids_jour
├── notes
├── statut_jour
├── score_jour
└── calories_consommees

badges
├── id (PK)
├── user_id (FK)
├── nom
├── titre
├── description
├── icone
└── date_obtention
```

---

## 🎨 Collection Postman

Importer cette collection dans Postman:

```json
{
  "info": {
    "name": "API Programme Evolution",
    "schema": "https://schema.getpostman.com/json/collection/v2.1.0/collection.json"
  },
  "variable": [
    {
      "key": "baseUrl",
      "value": "http://localhost:8086",
      "type": "string"
    },
    {
      "key": "token",
      "value": "",
      "type": "string"
    }
  ],
  "item": [
    {
      "name": "Auth",
      "item": [
        {
          "name": "Inscription",
          "request": {
            "method": "POST",
            "header": [{"key": "Content-Type", "value": "application/json"}],
            "body": {
              "mode": "raw",
              "raw": "{\n  \"nom\": \"Test\",\n  \"prenom\": \"User\",\n  \"numTel\": \"0612345678\",\n  \"adresseEmail\": \"test@example.com\",\n  \"motDePasse\": \"password123\",\n  \"dateNaissance\": \"1990-01-15\"\n}"
            },
            "url": "{{baseUrl}}/api/auth/inscription"
          }
        },
        {
          "name": "Authentification",
          "request": {
            "method": "POST",
            "header": [{"key": "Content-Type", "value": "application/json"}],
            "body": {
              "mode": "raw",
              "raw": "{\n  \"adresseEmail\": \"test@example.com\",\n  \"motDePasse\": \"password123\"\n}"
            },
            "url": "{{baseUrl}}/api/auth/authentification"
          }
        }
      ]
    },
    {
      "name": "Test",
      "item": [
        {
          "name": "Health Check",
          "request": {
            "method": "GET",
            "url": "{{baseUrl}}/api/test/health"
          }
        }
      ]
    }
  ]
}
```

---

## ✅ Checklist de Vérification

- [ ] PostgreSQL démarré
- [ ] Base de données `BDMobile` créée
- [ ] Application démarrée sans erreur
- [ ] `/api/test/health` retourne 200
- [ ] Inscription fonctionne
- [ ] Authentification fonctionne
- [ ] Token JWT généré
- [ ] Données de test insérées
- [ ] Programme assigné avec succès
- [ ] Progression enregistrée
- [ ] Statistiques affichées

---

## 📞 Support

Si vous rencontrez des problèmes:
1. Vérifier les logs de l'application
2. Vérifier les logs PostgreSQL
3. Consulter `TEST_API_ENDPOINTS.md`
4. Consulter `API_PROGRAMME_EVOLUTION_DOCUMENTATION.md`

---

## 🎉 Félicitations!

Votre API est maintenant opérationnelle! 

**Prochaines étapes:**
1. Tester tous les endpoints
2. Intégrer avec le frontend
3. Ajouter plus de données de test
4. Personnaliser selon vos besoins

**Base URL:** `http://localhost:8086`
