# 🏋️ API Système de Programme et Évolution Utilisateur

## 📖 Description

API REST complète pour la gestion de programmes de santé/fitness avec suivi de l'évolution des utilisateurs. Le système permet aux utilisateurs de s'inscrire à des programmes personnalisés, d'enregistrer leur progression quotidienne (repas, activités, poids), et de consulter des statistiques détaillées avec un système de gamification (badges).

---

## 🎯 Fonctionnalités Principales

### ✅ Authentification
- Inscription avec validation des données
- Connexion avec JWT
- Sécurisation des endpoints

### ✅ Gestion des Programmes
- Catalogue de programmes (perte de poids, prise de masse, maintien)
- Assignment de programme à un utilisateur
- Suivi de la progression dans le programme
- Historique des programmes

### ✅ Suivi Quotidien
- Enregistrement des repas consommés
- Enregistrement des activités sportives
- Suivi du poids
- Notes personnelles

### ✅ Statistiques et Évolution
- Calcul automatique de la progression globale
- Taux de complétion, assiduité aux repas et activités
- Évolution physique (poids)
- Streak (jours consécutifs)
- Graphiques d'évolution

### ✅ Gamification
- Système de badges automatique
- 6 badges différents à débloquer
- Motivation et engagement

---

## 🛠️ Technologies Utilisées

- **Java 17**
- **Spring Boot 3.4.1**
- **Spring Data JPA**
- **Spring Security**
- **PostgreSQL**
- **JWT (jjwt 0.11.5)**
- **Maven**

---

## 📁 Structure du Projet

```
src/main/java/com/project/api/
├── entity/                    # Entités JPA
│   ├── User.java
│   ├── Programme.java
│   ├── UserProgramme.java
│   ├── ProgressionJournaliere.java
│   ├── Badge.java
│   ├── ActiviteSportive.java
│   └── Plat.java
│
├── repository/                # Repositories Spring Data
│   ├── UserRepository.java
│   ├── ProgrammeRepository.java
│   ├── UserProgrammeRepository.java
│   ├── ProgressionJournaliereRepository.java
│   ├── BadgeRepository.java
│   ├── ActiviteSportiveRepository.java
│   └── PlatRepository.java
│
├── service/                   # Logique métier
│   ├── AuthService.java
│   ├── ProgrammeService.java
│   └── ProgressionService.java
│
├── controller/                # Controllers REST
│   ├── AuthController.java
│   ├── ProgrammeController.java
│   ├── ProgressionController.java
│   └── TestController.java
│
├── dto/                       # Data Transfer Objects
│   ├── InscriptionRequest.java
│   ├── AuthenticationRequest.java
│   ├── AuthenticationResponse.java
│   ├── UserProgrammeRequest.java
│   ├── ProgressionJournaliereRequest.java
│   ├── StatistiquesResponse.java
│   ├── BadgeResponse.java
│   └── MessageResponse.java
│
└── security/                  # Configuration sécurité
    ├── SecurityConfig.java
    ├── JwtUtil.java
    ├── JwtAuthenticationFilter.java
    └── CustomUserDetailsService.java
```

---

## 🚀 Démarrage Rapide

### 1. Prérequis
```bash
# Vérifier Java
java -version  # Doit être 17+

# Vérifier PostgreSQL
psql --version
```

### 2. Configuration Base de Données
```sql
-- Créer la base de données
CREATE DATABASE BDMobile;
```

### 3. Configuration Application
Modifier `src/main/resources/application.properties` si nécessaire:
```properties
spring.datasource.url=jdbc:postgresql://localhost:5432/BDMobile
spring.datasource.username=postgres
spring.datasource.password=VOTRE_MOT_DE_PASSE
server.port=8086
```

### 4. Démarrer l'Application
```bash
# Avec Maven Wrapper
./mvnw spring-boot:run

# Ou avec Maven
mvn spring-boot:run
```

### 5. Vérifier le Démarrage
```bash
# Test simple
curl http://localhost:8086/api/test/health
```

### 6. Insérer les Données de Test
```bash
psql -U postgres -d BDMobile -f test-data.sql
```

---

## 📡 Endpoints API

### Authentification (Public)
```
POST   /api/auth/inscription        - Créer un compte
POST   /api/auth/authentification   - Se connecter
```

### Test (Public)
```
GET    /api/test/health             - Vérifier l'état de l'API
GET    /api/test/ping               - Test simple
```

### Programmes (Protégé)
```
POST   /api/programmes/assigner     - Assigner un programme
GET    /api/programmes/actif        - Programme actif
GET    /api/programmes/historique   - Historique des programmes
GET    /api/programmes/statistiques - Statistiques complètes
PUT    /api/programmes/terminer     - Terminer le programme
PUT    /api/programmes/pauser       - Mettre en pause
PUT    /api/programmes/reprendre    - Reprendre
```

### Progression (Protégé)
```
POST   /api/progression/enregistrer - Enregistrer la journée
GET    /api/progression/historique  - Historique des progressions
GET    /api/progression/aujourd-hui - Progression du jour
```

---

## 📚 Documentation

### Pour les Développeurs Backend
- **RESUME_IMPLEMENTATION.md** - Résumé complet de l'implémentation
- **TROUBLESHOOTING.md** - Guide de dépannage
- **TEST_API_ENDPOINTS.md** - Tests et vérifications

### Pour les Développeurs Frontend
- **API_PROGRAMME_EVOLUTION_DOCUMENTATION.md** - Documentation complète
  - Tous les endpoints détaillés
  - Modèles TypeScript
  - Exemples d'intégration React
  - Recommandations UI/UX

### Pour Démarrer
- **GUIDE_DEMARRAGE_RAPIDE.md** - Guide pas à pas
- **test-data.sql** - Script SQL avec données de test

---

## 🧪 Tests

### Test Manuel avec Postman

1. **Inscription**
```json
POST http://localhost:8086/api/auth/inscription
{
  "nom": "Test",
  "prenom": "User",
  "numTel": "0612345678",
  "adresseEmail": "test@example.com",
  "motDePasse": "password123",
  "dateNaissance": "1990-01-15"
}
```

2. **Connexion**
```json
POST http://localhost:8086/api/auth/authentification
{
  "adresseEmail": "test@example.com",
  "motDePasse": "password123"
}
```

3. **Assigner un Programme** (avec token)
```json
POST http://localhost:8086/api/programmes/assigner
Authorization: Bearer {token}
{
  "programmeId": 1,
  "poidsDebut": 80.0,
  "poidsObjectif": 75.0
}
```

---

## 🎯 Logique de Calcul de Progression

### Score Global
```
Score = (Complétion × 40%) + (Repas × 30%) + (Activités × 20%) + (Poids × 10%)
```

### Critères
- **Complétion (40%)** - Jours complétés / Total jours
- **Repas (30%)** - Plats consommés / Plats prévus
- **Activités (20%)** - Activités réalisées / Activités prévues
- **Poids (10%)** - Progression vers l'objectif

### Badges
- 🔥 **Débutant** - 7 jours consécutifs
- ⭐ **Régulier** - 14 jours consécutifs
- 🏆 **Champion** - 30 jours consécutifs
- 💪 **Sportif** - 20 activités
- 🥗 **Nutritionniste** - 50 plats
- 🎯 **Objectif Atteint** - Programme terminé

---

## 🗄️ Base de Données

### Tables Principales
- `users` - Utilisateurs
- `programmes` - Catalogue de programmes
- `plats` - Catalogue de plats
- `activites_sportives` - Catalogue d'activités
- `user_programmes` - Programmes assignés
- `progression_journaliere` - Suivi quotidien
- `badges` - Badges obtenus

### Relations
- Un utilisateur peut avoir plusieurs programmes (historique)
- Un utilisateur a un seul programme actif
- Un programme contient plusieurs plats et activités
- Une progression journalière enregistre les plats et activités du jour

---

## 🔐 Sécurité

- Mots de passe hashés avec BCrypt
- Authentification JWT avec expiration 24h
- Endpoints protégés par token
- Validation des données d'entrée
- CORS configuré

---

## 📊 Données de Test Fournies

Le script `test-data.sql` contient:
- ✅ 3 programmes complets
- ✅ 12 plats variés
- ✅ 12 activités sportives
- ✅ Associations programmes-plats-activités
- ✅ Conseils et ingrédients

---

## 🐛 Dépannage

### Problèmes Courants

**Port déjà utilisé:**
```properties
# Changer dans application.properties
server.port=8087
```

**PostgreSQL non démarré:**
```bash
# Windows
pg_ctl start -D "C:\Program Files\PostgreSQL\XX\data"
```

**Tables non créées:**
```properties
# Vérifier dans application.properties
spring.jpa.hibernate.ddl-auto=update
```

Voir **TROUBLESHOOTING.md** pour plus de détails.

---

## 📈 Statistiques du Projet

- **7 Entités** JPA
- **7 Repositories** Spring Data
- **3 Services** métier
- **4 Controllers** REST
- **8 DTOs** pour les transferts
- **12 Endpoints** API
- **4 Classes** de sécurité

---

## 🎨 Intégration Frontend

### Technologies Recommandées
- React / Vue / Angular
- TypeScript
- Axios / Fetch
- Chart.js / Recharts (graphiques)
- TailwindCSS / Material-UI

### Fichiers à Consulter
1. `API_PROGRAMME_EVOLUTION_DOCUMENTATION.md` - Documentation complète
2. Modèles TypeScript fournis
3. Services API exemples
4. Composants React exemples

---

## 🚧 Améliorations Futures

### Backend
- [ ] Tests unitaires et d'intégration
- [ ] Documentation Swagger/OpenAPI
- [ ] Notifications push
- [ ] Export PDF des statistiques
- [ ] API de recommandation de programmes

### Frontend
- [ ] Dashboard interactif
- [ ] Graphiques d'évolution
- [ ] Calendrier de progression
- [ ] Partage social
- [ ] Mode hors ligne

### DevOps
- [ ] CI/CD
- [ ] Docker
- [ ] Monitoring
- [ ] Backups automatiques

---

## 👥 Contribution

### Structure des Commits
```
feat: Ajout de la fonctionnalité X
fix: Correction du bug Y
docs: Mise à jour de la documentation
refactor: Refactorisation du service Z
test: Ajout des tests pour X
```

### Branches
- `main` - Production
- `develop` - Développement
- `feature/nom-feature` - Nouvelles fonctionnalités
- `fix/nom-bug` - Corrections de bugs

---

## 📝 Licence

Ce projet est sous licence MIT.

---

## 📞 Contact et Support

### Documentation
- Consulter les fichiers `.md` à la racine du projet
- Voir les commentaires dans le code

### Ressources
- [Spring Boot Documentation](https://spring.io/projects/spring-boot)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
- [JWT.io](https://jwt.io/)

---

## ✅ Checklist de Déploiement

### Développement
- [x] Code implémenté
- [x] Documentation créée
- [ ] Tests unitaires
- [ ] Tests d'intégration

### Staging
- [ ] Base de données configurée
- [ ] Variables d'environnement
- [ ] Tests de charge
- [ ] Sécurité vérifiée

### Production
- [ ] Monitoring configuré
- [ ] Backups automatiques
- [ ] SSL/TLS activé
- [ ] Logs centralisés

---

## 🎉 Remerciements

Merci d'utiliser cette API! Pour toute question ou suggestion, n'hésitez pas à consulter la documentation ou à ouvrir une issue.

**Bon développement! 🚀**

---

**Version:** 1.0.0  
**Dernière mise à jour:** Janvier 2024  
**Base URL:** `http://localhost:8086`
