# 🔧 Guide de Dépannage

## Problèmes Courants et Solutions

---

## 1. Erreur au Démarrage

### Erreur: "Error creating bean"

**Symptômes:**
```
Error creating bean with name 'jwtAuthenticationFilter'
UnsatisfiedDependencyException
```

**Causes possibles:**
1. Dépendance circulaire entre beans
2. Repository manquant
3. Annotation manquante

**Solutions:**
```bash
# 1. Vérifier que tous les repositories existent
- UserRepository ✓
- UserProgrammeRepository ✓
- ProgrammeRepository ✓
- ProgressionJournaliereRepository ✓
- BadgeRepository ✓
- PlatRepository ✓
- ActiviteSportiveRepository ✓

# 2. Vérifier les annotations @Repository sur chaque repository

# 3. Nettoyer et recompiler
./mvnw clean install
```

---

### Erreur: "Circular reference"

**Symptômes:**
```
BeanCurrentlyInCreationException
Circular dependency detected
```

**Solution:**
Les annotations `@JsonIgnoreProperties` ont été ajoutées pour éviter ce problème.

Vérifier dans:
- `UserProgramme.java`
- `Badge.java`
- `ProgressionJournaliere.java`

---

## 2. Erreurs de Base de Données

### Erreur: "Connection refused"

**Symptômes:**
```
Connection to localhost:5432 refused
PSQLException: Connection refused
```

**Solutions:**
```bash
# Windows - Vérifier le statut
pg_ctl status

# Démarrer PostgreSQL
pg_ctl start -D "C:\Program Files\PostgreSQL\XX\data"

# Ou via Services
services.msc → PostgreSQL → Démarrer

# Vérifier la connexion
psql -U postgres -d BDMobile
```

---

### Erreur: "Database does not exist"

**Symptômes:**
```
PSQLException: database "BDMobile" does not exist
```

**Solution:**
```sql
-- Se connecter à PostgreSQL
psql -U postgres

-- Créer la base
CREATE DATABASE BDMobile;

-- Vérifier
\l
```

---

### Erreur: "Authentication failed"

**Symptômes:**
```
PSQLException: password authentication failed for user "postgres"
```

**Solution:**
Modifier `application.properties`:
```properties
spring.datasource.password=VOTRE_VRAI_MOT_DE_PASSE
```

---

### Erreur: "Table doesn't exist"

**Symptômes:**
```
PSQLException: relation "users" does not exist
```

**Solution:**
Vérifier `application.properties`:
```properties
spring.jpa.hibernate.ddl-auto=update
```

Si le problème persiste:
```properties
# Temporairement, pour recréer les tables
spring.jpa.hibernate.ddl-auto=create-drop

# Puis remettre à update
spring.jpa.hibernate.ddl-auto=update
```

⚠️ **Attention:** `create-drop` supprime toutes les données!

---

## 3. Erreurs d'API

### Erreur: "404 Not Found"

**Symptômes:**
```
GET http://localhost:8086/api/test/health → 404
```

**Solutions:**
```bash
# 1. Vérifier que l'application est démarrée
# Chercher dans les logs: "Started SecurityApplication"

# 2. Vérifier le port
# Dans application.properties: server.port=8086

# 3. Vérifier l'URL
http://localhost:8086/api/test/health  ✓
http://localhost:8081/api/test/health  ✗ (mauvais port)

# 4. Vérifier le mapping du controller
@RequestMapping("/api/test")  ✓
```

---

### Erreur: "401 Unauthorized"

**Symptômes:**
```
POST /api/programmes/assigner → 401 Unauthorized
```

**Causes:**
1. Token manquant
2. Token expiré
3. Token invalide

**Solutions:**
```bash
# 1. Vérifier que le token est dans l'en-tête
Authorization: Bearer eyJhbGciOiJIUzI1NiJ9...

# 2. Se reconnecter pour obtenir un nouveau token
POST /api/auth/authentification

# 3. Vérifier que le token n'a pas expiré (24h)
```

---

### Erreur: "400 Bad Request"

**Symptômes:**
```
POST /api/auth/inscription → 400
{
  "message": "Cette adresse email est déjà utilisée"
}
```

**Causes:**
1. Email déjà utilisé
2. Numéro de téléphone déjà utilisé
3. Données invalides

**Solutions:**
```bash
# 1. Utiliser un email différent
# 2. Utiliser un numéro différent
# 3. Vérifier le format des données:
- dateNaissance: "YYYY-MM-DD"
- email: format valide
- numTel: 10 chiffres
```

---

### Erreur: "500 Internal Server Error"

**Symptômes:**
```
POST /api/progression/enregistrer → 500
```

**Solution:**
Consulter les logs de l'application pour voir l'erreur exacte:
```bash
# Chercher dans les logs:
ERROR ... Exception:
```

Erreurs courantes:
- NullPointerException → Vérifier les données nulles
- ClassCastException → Vérifier les types de données
- ConstraintViolationException → Vérifier les contraintes DB

---

## 4. Erreurs de Compilation

### Erreur: "Cannot resolve symbol"

**Symptômes:**
```java
Cannot resolve symbol 'UserProgrammeRepository'
```

**Solutions:**
```bash
# 1. Nettoyer et recompiler
./mvnw clean compile

# 2. Rafraîchir les dépendances Maven
./mvnw dependency:resolve

# 3. Dans l'IDE
- IntelliJ: File → Invalidate Caches / Restart
- Eclipse: Project → Clean
```

---

### Erreur: "Package does not exist"

**Symptômes:**
```java
package com.project.api.entity does not exist
```

**Solution:**
Vérifier la structure des packages:
```
src/main/java/com/project/api/
├── entity/
├── repository/
├── service/
├── controller/
├── dto/
└── security/
```

---

## 5. Erreurs de Données

### Erreur: "Vous avez déjà un programme en cours"

**Symptômes:**
```
POST /api/programmes/assigner → 400
{
  "message": "Vous avez déjà un programme en cours"
}
```

**Solution:**
```bash
# Option 1: Terminer le programme actuel
PUT /api/programmes/terminer

# Option 2: Mettre en pause
PUT /api/programmes/pauser

# Option 3: Supprimer manuellement (dev seulement)
DELETE FROM user_programmes WHERE user_id = X AND statut = 'EN_COURS';
```

---

### Erreur: "Aucun programme actif trouvé"

**Symptômes:**
```
GET /api/programmes/statistiques → 404
{
  "message": "Aucun programme actif trouvé"
}
```

**Solution:**
```bash
# Assigner un programme d'abord
POST /api/programmes/assigner
{
  "programmeId": 1,
  "poidsDebut": 80.0,
  "poidsObjectif": 75.0
}
```

---

## 6. Problèmes de Performance

### Problème: Requêtes lentes

**Symptômes:**
- Les statistiques prennent du temps à charger
- Timeout sur certaines requêtes

**Solutions:**
```sql
-- 1. Ajouter des index
CREATE INDEX idx_user_programmes_user_id ON user_programmes(user_id);
CREATE INDEX idx_user_programmes_statut ON user_programmes(statut);
CREATE INDEX idx_progression_user_programme ON progression_journaliere(user_programme_id);
CREATE INDEX idx_progression_date ON progression_journaliere(date);
CREATE INDEX idx_badges_user_id ON badges(user_id);

-- 2. Analyser les requêtes lentes
SET log_min_duration_statement = 1000;
```

---

## 7. Problèmes de Mémoire

### Erreur: "OutOfMemoryError"

**Symptômes:**
```
java.lang.OutOfMemoryError: Java heap space
```

**Solution:**
Augmenter la mémoire JVM:
```bash
# Dans application.properties
spring.jpa.properties.hibernate.jdbc.batch_size=20
spring.jpa.properties.hibernate.order_inserts=true

# Ou au démarrage
java -Xmx512m -jar application.jar
```

---

## 8. Commandes Utiles de Débogage

### Vérifier les Tables

```sql
-- Lister toutes les tables
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public';

-- Compter les enregistrements
SELECT 
  'users' as table_name, COUNT(*) as count FROM users
UNION ALL
SELECT 'programmes', COUNT(*) FROM programmes
UNION ALL
SELECT 'user_programmes', COUNT(*) FROM user_programmes
UNION ALL
SELECT 'progression_journaliere', COUNT(*) FROM progression_journaliere
UNION ALL
SELECT 'badges', COUNT(*) FROM badges;
```

### Vérifier les Données

```sql
-- Voir les utilisateurs
SELECT id, nom, prenom, adresse_email FROM users;

-- Voir les programmes actifs
SELECT up.id, u.nom, u.prenom, p.nom as programme, up.statut
FROM user_programmes up
JOIN users u ON up.user_id = u.id
JOIN programmes p ON up.programme_id = p.id
WHERE up.statut = 'EN_COURS';

-- Voir les progressions récentes
SELECT pj.date, pj.jour_programme, pj.statut_jour, pj.score_jour
FROM progression_journaliere pj
ORDER BY pj.date DESC
LIMIT 10;

-- Voir les badges obtenus
SELECT u.nom, u.prenom, b.titre, b.date_obtention
FROM badges b
JOIN users u ON b.user_id = u.id
ORDER BY b.date_obtention DESC;
```

### Nettoyer les Données de Test

```sql
-- ⚠️ ATTENTION: Supprime toutes les données!

-- Supprimer dans l'ordre (contraintes FK)
DELETE FROM progression_activites_realisees;
DELETE FROM progression_plats_consommes;
DELETE FROM progression_journaliere;
DELETE FROM badges;
DELETE FROM user_programmes;
DELETE FROM programme_activites;
DELETE FROM programme_plats;
DELETE FROM programme_conseils;
DELETE FROM plat_ingredients;
DELETE FROM users;
DELETE FROM programmes;
DELETE FROM plats;
DELETE FROM activites_sportives;

-- Réinitialiser les séquences
ALTER SEQUENCE users_id_seq RESTART WITH 1;
ALTER SEQUENCE programmes_id_seq RESTART WITH 1;
ALTER SEQUENCE plats_id_seq RESTART WITH 1;
ALTER SEQUENCE activites_sportives_id_seq RESTART WITH 1;
ALTER SEQUENCE user_programmes_id_seq RESTART WITH 1;
ALTER SEQUENCE progression_journaliere_id_seq RESTART WITH 1;
ALTER SEQUENCE badges_id_seq RESTART WITH 1;
```

---

## 9. Logs à Surveiller

### Logs de Succès

```
✓ Started SecurityApplication in X.XXX seconds
✓ Tomcat started on port(s): 8086
✓ HikariPool-1 - Start completed
✓ Hibernate: create table if not exists...
```

### Logs d'Erreur

```
✗ Error creating bean
✗ Connection refused
✗ Table not found
✗ Circular dependency
✗ NullPointerException
✗ ConstraintViolationException
```

---

## 10. Checklist de Diagnostic

Quand quelque chose ne fonctionne pas:

- [ ] PostgreSQL est démarré
- [ ] Base de données `BDMobile` existe
- [ ] Mot de passe correct dans `application.properties`
- [ ] Port 8086 est libre
- [ ] Application démarrée sans erreur
- [ ] Tables créées dans la base
- [ ] Données de test insérées
- [ ] Token JWT valide (si endpoint protégé)
- [ ] Format des données correct
- [ ] Logs consultés pour erreurs

---

## 11. Outils de Débogage

### Postman
- Tester les endpoints
- Voir les réponses détaillées
- Gérer les tokens

### pgAdmin
- Visualiser les tables
- Exécuter des requêtes SQL
- Voir les contraintes

### Logs Application
```bash
# Voir les logs en temps réel
tail -f logs/spring.log

# Ou dans la console
./mvnw spring-boot:run
```

### Activer les Logs SQL
```properties
# Dans application.properties
spring.jpa.show-sql=true
spring.jpa.properties.hibernate.format_sql=true
logging.level.org.hibernate.SQL=DEBUG
logging.level.org.hibernate.type.descriptor.sql.BasicBinder=TRACE
```

---

## 12. Contacts et Ressources

### Documentation
- `API_PROGRAMME_EVOLUTION_DOCUMENTATION.md`
- `GUIDE_DEMARRAGE_RAPIDE.md`
- `TEST_API_ENDPOINTS.md`
- `RESUME_IMPLEMENTATION.md`

### Ressources Externes
- [Spring Boot Docs](https://spring.io/projects/spring-boot)
- [PostgreSQL Docs](https://www.postgresql.org/docs/)
- [JWT.io](https://jwt.io/)

---

## ✅ Si Tout Échoue

1. **Sauvegarder vos modifications**
2. **Nettoyer complètement:**
   ```bash
   ./mvnw clean
   ```
3. **Supprimer les tables:**
   ```sql
   DROP SCHEMA public CASCADE;
   CREATE SCHEMA public;
   ```
4. **Redémarrer PostgreSQL**
5. **Recompiler:**
   ```bash
   ./mvnw clean install
   ```
6. **Redémarrer l'application**
7. **Réinsérer les données de test**

---

**Bonne chance! 🍀**
