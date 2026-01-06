# Système de Progression Utilisateur - Documentation Complète

## Vue d'ensemble

Ce document explique en détail comment fonctionne le système de progression d'un utilisateur dans un programme de santé/fitness, comment les données sont structurées côté backend, et comment le frontend doit les consommer et les mettre à jour.

## Architecture des Données

### 1. Entités Principales

#### User (Utilisateur)
```java
User {
    id: Long
    nom: String
    prenom: String
    email: String
    poids: Double
    taille: Double
    dateNaissance: LocalDate
    sexe: String
    objectif: String  // "PERTE_POIDS", "PRISE_MASSE", "MAINTIEN"
    niveauActivite: String  // "SEDENTAIRE", "LEGER", "MODERE", "INTENSE"
}
```

#### Programme (Programme disponible)
```java
Programme {
    id: Long
    nom: String
    description: String
    objectif: String
    dureeJours: Integer
    niveauDifficulte: String
    plats: List<Plat>
    activites: List<ActiviteSportive>
}
```

#### UserProgramme (Programme assigné à un utilisateur)
```java
UserProgramme {
    id: Long
    user: User
    programme: Programme
    dateDebut: LocalDate
    dateFin: LocalDate
    dateFinPrevue: LocalDate
    poidsDebut: Double
    poidsActuel: Double
    poidsObjectif: Double
    statut: String  // "EN_COURS", "TERMINE", "PAUSE", "ABANDONNE"
}
```

#### ProgressionJournaliere (Progression quotidienne)
```java
ProgressionJournaliere {
    id: Long
    userProgramme: UserProgramme
    date: LocalDate
    jourProgramme: Integer  // Jour 1, 2, 3...
    platsConsommes: List<Plat>
    activitesRealisees: List<ActiviteSportive>
    caloriesConsommees: Integer
    caloriesBrulees: Integer
    poids: Double
    notes: String
    statutJour: String  // "COMPLETE", "PARTIEL", "NON_COMPLETE"
}
```

## Flux de Progression

### Phase 1: Inscription au Programme

```
1. L'utilisateur choisit un programme
2. Le système crée un UserProgramme
3. Calcul automatique de dateFinPrevue = dateDebut + programme.dureeJours
4. Enregistrement du poids de départ
5. Définition du poids objectif
```

**Endpoint Backend:**
```
POST /api/programmes/assigner
```

**Request:**
```json
{
  "programmeId": 1,
  "dateDebut": "2025-11-29",
  "poidsDebut": 85.5,
  "poidsObjectif": 75.0
}
```

**Response:**
```json
{
  "id": 1,
  "userId": 1,
  "programmeId": 1,
  "dateDebut": "2025-11-29",
  "dateFinPrevue": "2025-12-29",
  "poidsDebut": 85.5,
  "poidsActuel": 85.5,
  "poidsObjectif": 75.0,
  "statut": "EN_COURS"
}
```

### Phase 2: Suivi Quotidien

Chaque jour, l'utilisateur enregistre sa progression:

**2.1 Enregistrement des repas**
```
POST /api/progression/plats
```

**Request:**
```json
{
  "userProgrammeId": 1,
  "date": "2025-11-29",
  "platId": 5,
  "moment": "PETIT_DEJEUNER"  // ou DEJEUNER, DINER, COLLATION
}
```

**2.2 Enregistrement des activités**
```
POST /api/progression/activites
```

**Request:**
```json
{
  "userProgrammeId": 1,
  "date": "2025-11-29",
  "activiteId": 3,
  "dureeMinutes": 30,
  "intensite": "MODERE"
}
```

**2.3 Enregistrement du poids**
```
POST /api/progression/poids
```

**Request:**
```json
{
  "userProgrammeId": 1,
  "date": "2025-11-29",
  "poids": 84.8
}
```

### Phase 3: Calcul de la Progression

Le backend calcule automatiquement:

#### 3.1 Jour Actuel
```java
int jourActuel = ChronoUnit.DAYS.between(userProgramme.getDateDebut(), LocalDate.now()) + 1;
```

#### 3.2 Jours Restants
```java
int joursRestants = userProgramme.getProgramme().getDureeJours() - jourActuel;
```

#### 3.3 Taux de Complétion (40% du score global)
```java
long joursCompletes = progressionRepository.countByUserProgrammeIdAndStatutJour(
    userProgrammeId, "COMPLETE");
int tauxCompletion = (int) ((joursCompletes * 100.0) / programme.getDureeJours());
```

#### 3.4 Taux de Repas (30% du score global)
```java
int platsAttendus = programme.getPlats().size() * jourActuel;
int platsConsommes = getTotalPlatsConsommes(userProgrammeId);
int tauxRepas = (int) ((platsConsommes * 100.0) / platsAttendus);
```

#### 3.5 Taux d'Activités (20% du score global)
```java
int activitesAttendues = programme.getActivites().size() * jourActuel;
int activitesRealisees = getTotalActivitesRealisees(userProgrammeId);
int tauxActivites = (int) ((activitesRealisees * 100.0) / activitesAttendues);
```

#### 3.6 Évolution Physique (10% du score global)
```java
double objectifTotal = Math.abs(poidsObjectif - poidsDebut);
double progressionRealisee = Math.abs(poidsActuel - poidsDebut);
int evolutionPhysique = (int) ((progressionRealisee / objectifTotal) * 100);
```

#### 3.7 Score Global
```java
int progressionGlobale = (int) (
    (tauxCompletion * 0.4) + 
    (tauxRepas * 0.3) + 
    (tauxActivites * 0.2) + 
    (evolutionPhysique * 0.1)
);
```

### Phase 4: Récupération des Statistiques

**Endpoint:**
```
GET /api/programmes/statistiques
```

**Response:**
```json
{
  "jourActuel": 15,
  "joursTotal": 30,
  "joursRestants": 15,
  "progressionGlobale": 67,
  "tauxCompletion": 80,
  "tauxRepas": 75,
  "tauxActivites": 60,
  "evolutionPhysique": 40,
  "poidsDebut": 85.5,
  "poidsActuel": 82.3,
  "poidsObjectif": 75.0,
  "evolutionPoids": -3.2,
  "totalPlatsConsommes": 45,
  "totalActivitesRealisees": 18,
  "caloriesMoyennes": 1850,
  "streakActuel": 7,
  "meilleurStreak": 12,
  "joursActifs": 24,
  "badges": [
    {
      "id": 1,
      "nom": "PREMIER_PAS",
      "titre": "Premier Pas",
      "description": "Vous avez commencé votre programme!",
      "icone": "🎯",
      "dateObtention": "2025-11-29"
    }
  ]
}
```

## Mise à Jour en Temps Réel

### Stratégie de Synchronisation

#### Option 1: Polling (Simple)
Le frontend interroge le backend toutes les X secondes:

```kotlin
// Android - Kotlin
lifecycleScope.launch {
    while (isActive) {
        val stats = api.getStatistiques()
        updateUI(stats)
        delay(30000) // 30 secondes
    }
}
```

#### Option 2: WebSocket (Temps réel)
Le backend envoie les mises à jour automatiquement:

```java
// Backend
@MessageMapping("/progression/{userId}")
@SendTo("/topic/progression/{userId}")
public StatistiquesResponse sendProgression(Long userId) {
    return programmeService.getStatistiques(userId);
}
```

```kotlin
// Frontend
val client = StompClient()
client.connect("ws://localhost:8089/ws")
client.subscribe("/topic/progression/$userId") { message ->
    val stats = Json.decodeFromString<StatistiquesResponse>(message)
    updateUI(stats)
}
```

#### Option 3: Pull-to-Refresh (Recommandé)
L'utilisateur rafraîchit manuellement:

```kotlin
swipeRefreshLayout.setOnRefreshListener {
    lifecycleScope.launch {
        val stats = api.getStatistiques()
        updateUI(stats)
        swipeRefreshLayout.isRefreshing = false
    }
}
```

## Endpoints Backend Complets

### 1. Gestion des Programmes


```
GET    /api/programmes                    - Liste tous les programmes disponibles
GET    /api/programmes/{id}               - Détails d'un programme
POST   /api/programmes/assigner           - Assigner un programme à l'utilisateur
GET    /api/programmes/actif              - Programme actif de l'utilisateur
GET    /api/programmes/historique         - Historique des programmes
GET    /api/programmes/statistiques       - Statistiques de progression
PUT    /api/programmes/terminer           - Terminer le programme actif
PUT    /api/programmes/pauser             - Mettre en pause
PUT    /api/programmes/reprendre          - Reprendre après pause
```

### 2. Gestion de la Progression Quotidienne

```
POST   /api/progression/jour              - Créer/Mettre à jour la progression du jour
GET    /api/progression/jour/{date}       - Récupérer la progression d'un jour
POST   /api/progression/plats             - Ajouter un plat consommé
DELETE /api/progression/plats/{id}        - Retirer un plat
POST   /api/progression/activites         - Ajouter une activité
DELETE /api/progression/activites/{id}    - Retirer une activité
POST   /api/progression/poids             - Enregistrer le poids
GET    /api/progression/historique        - Historique complet
```

### 3. Gestion des Badges

```
GET    /api/badges                        - Liste des badges de l'utilisateur
GET    /api/badges/disponibles            - Badges disponibles à débloquer
```

## Logique de Calcul des Badges

### Badges Automatiques

Le backend attribue automatiquement des badges selon les critères:

```java
// Badge "Premier Pas" - Démarrer un programme
if (userProgramme.getJourActuel() == 1) {
    attribuerBadge(userId, "PREMIER_PAS", "Premier Pas", 
        "Vous avez commencé votre programme!", "🎯");
}

// Badge "Une Semaine" - 7 jours consécutifs
if (streakActuel >= 7) {
    attribuerBadge(userId, "UNE_SEMAINE", "Une Semaine", 
        "7 jours consécutifs!", "🔥");
}

// Badge "Régularité" - 30 jours consécutifs
if (streakActuel >= 30) {
    attribuerBadge(userId, "REGULARITE", "Régularité", 
        "30 jours consécutifs!", "💪");
}

// Badge "Objectif Atteint" - Terminer le programme
if (userProgramme.getStatut().equals("TERMINE")) {
    attribuerBadge(userId, "OBJECTIF_ATTEINT", "Objectif Atteint", 
        "Vous avez terminé votre programme!", "🏆");
}

// Badge "Perte de Poids" - Perdre 5kg
if (evolutionPoids <= -5.0) {
    attribuerBadge(userId, "PERTE_5KG", "Perte de 5kg", 
        "Vous avez perdu 5kg!", "⚖️");
}

// Badge "Sportif" - 50 activités réalisées
if (totalActivitesRealisees >= 50) {
    attribuerBadge(userId, "SPORTIF", "Sportif", 
        "50 activités réalisées!", "🏃");
}
```

## Structure des Données Frontend

### Models Kotlin/Java

```kotlin
// Programme.kt
data class Programme(
    val id: Long,
    val nom: String,
    val description: String,
    val objectif: String,
    val dureeJours: Int,
    val niveauDifficulte: String,
    val imageUrl: String?,
    val plats: List<Plat>,
    val activites: List<ActiviteSportive>
)

// UserProgramme.kt
data class UserProgramme(
    val id: Long,
    val userId: Long,
    val programmeId: Long,
    val dateDebut: String,
    val dateFin: String?,
    val dateFinPrevue: String,
    val poidsDebut: Double,
    val poidsActuel: Double,
    val poidsObjectif: Double,
    val statut: String
)

// StatistiquesResponse.kt
data class StatistiquesResponse(
    val jourActuel: Int,
    val joursTotal: Int,
    val joursRestants: Int,
    val progressionGlobale: Int,
    val tauxCompletion: Int,
    val tauxRepas: Int,
    val tauxActivites: Int,
    val evolutionPhysique: Int,
    val poidsDebut: Double,
    val poidsActuel: Double,
    val poidsObjectif: Double,
    val evolutionPoids: Double,
    val totalPlatsConsommes: Int,
    val totalActivitesRealisees: Int,
    val caloriesMoyennes: Int,
    val streakActuel: Int,
    val meilleurStreak: Int,
    val joursActifs: Int,
    val badges: List<Badge>
)

// ProgressionJournaliere.kt
data class ProgressionJournaliere(
    val id: Long,
    val userProgrammeId: Long,
    val date: String,
    val jourProgramme: Int,
    val platsConsommes: List<Plat>,
    val activitesRealisees: List<ActiviteSportive>,
    val caloriesConsommees: Int,
    val caloriesBrulees: Int,
    val poids: Double?,
    val notes: String?,
    val statutJour: String
)
```

### Service API Kotlin

```kotlin
interface ApiService {
    // Programmes
    @GET("api/programmes")
    suspend fun getProgrammes(): List<Programme>
    
    @POST("api/programmes/assigner")
    suspend fun assignerProgramme(
        @Body request: UserProgrammeRequest
    ): UserProgramme
    
    @GET("api/programmes/actif")
    suspend fun getProgrammeActif(): UserProgramme
    
    @GET("api/programmes/statistiques")
    suspend fun getStatistiques(): StatistiquesResponse
    
    // Progression
    @POST("api/progression/plats")
    suspend fun ajouterPlat(
        @Body request: AjouterPlatRequest
    ): ProgressionJournaliere
    
    @POST("api/progression/activites")
    suspend fun ajouterActivite(
        @Body request: AjouterActiviteRequest
    ): ProgressionJournaliere
    
    @POST("api/progression/poids")
    suspend fun enregistrerPoids(
        @Body request: EnregistrerPoidsRequest
    ): ProgressionJournaliere
    
    @GET("api/progression/jour/{date}")
    suspend fun getProgressionJour(
        @Path("date") date: String
    ): ProgressionJournaliere
}
```

## Scénarios d'Utilisation

### Scénario 1: Démarrage d'un Programme

**Étapes:**
1. L'utilisateur consulte la liste des programmes
2. Sélectionne un programme
3. Remplit le formulaire (date début, poids actuel, poids objectif)
4. Confirme l'inscription

**Appels API:**
```kotlin
// 1. Récupérer les programmes
val programmes = api.getProgrammes()

// 2. Assigner le programme choisi
val request = UserProgrammeRequest(
    programmeId = selectedProgramme.id,
    dateDebut = LocalDate.now().toString(),
    poidsDebut = 85.5,
    poidsObjectif = 75.0
)
val userProgramme = api.assignerProgramme(request)

// 3. Naviguer vers l'écran de suivi
navigateToSuivi(userProgramme.id)
```

### Scénario 2: Enregistrement Quotidien

**Étapes:**
1. L'utilisateur ouvre l'app
2. Voit le programme du jour
3. Coche les repas consommés
4. Enregistre les activités réalisées
5. Entre son poids (optionnel)

**Appels API:**
```kotlin
// 1. Récupérer la progression du jour
val today = LocalDate.now().toString()
val progression = try {
    api.getProgressionJour(today)
} catch (e: Exception) {
    null // Pas encore de progression pour aujourd'hui
}

// 2. Ajouter un plat
val platRequest = AjouterPlatRequest(
    userProgrammeId = userProgramme.id,
    date = today,
    platId = selectedPlat.id,
    moment = "DEJEUNER"
)
api.ajouterPlat(platRequest)

// 3. Ajouter une activité
val activiteRequest = AjouterActiviteRequest(
    userProgrammeId = userProgramme.id,
    date = today,
    activiteId = selectedActivite.id,
    dureeMinutes = 30,
    intensite = "MODERE"
)
api.ajouterActivite(activiteRequest)

// 4. Enregistrer le poids
val poidsRequest = EnregistrerPoidsRequest(
    userProgrammeId = userProgramme.id,
    date = today,
    poids = 84.2
)
api.enregistrerPoids(poidsRequest)

// 5. Rafraîchir les statistiques
val stats = api.getStatistiques()
updateUI(stats)
```

### Scénario 3: Consultation des Statistiques

**Étapes:**
1. L'utilisateur ouvre l'onglet "Progression"
2. Voit les graphiques et statistiques
3. Peut consulter l'historique

**Appels API:**
```kotlin
// Récupérer les statistiques
val stats = api.getStatistiques()

// Afficher dans l'UI
binding.apply {
    progressBar.progress = stats.progressionGlobale
    tvJourActuel.text = "${stats.jourActuel}/${stats.joursTotal}"
    tvPoidsActuel.text = "${stats.poidsActuel} kg"
    tvEvolutionPoids.text = "${stats.evolutionPoids} kg"
    tvStreak.text = "${stats.streakActuel} jours"
    
    // Afficher les badges
    badgesAdapter.submitList(stats.badges)
}
```

## Gestion des Erreurs

### Erreurs Courantes

```kotlin
try {
    val stats = api.getStatistiques()
    updateUI(stats)
} catch (e: HttpException) {
    when (e.code()) {
        401 -> {
            // Token expiré, rediriger vers login
            navigateToLogin()
        }
        404 -> {
            // Aucun programme actif
            showMessage("Vous n'avez pas de programme actif")
            navigateToProgrammes()
        }
        500 -> {
            // Erreur serveur
            showMessage("Erreur serveur, réessayez plus tard")
        }
    }
} catch (e: IOException) {
    // Pas de connexion internet
    showMessage("Vérifiez votre connexion internet")
}
```

## Optimisations

### Cache Local

```kotlin
// Utiliser Room pour le cache local
@Entity
data class StatistiquesCache(
    @PrimaryKey val userId: Long,
    val data: String, // JSON sérialisé
    val timestamp: Long
)

// Stratégie: Cache-First avec TTL de 5 minutes
suspend fun getStatistiques(): StatistiquesResponse {
    val cache = database.statistiquesDao().get(userId)
    val now = System.currentTimeMillis()
    
    if (cache != null && (now - cache.timestamp) < 300000) {
        // Cache valide (< 5 minutes)
        return Json.decodeFromString(cache.data)
    }
    
    // Cache expiré ou inexistant, appel API
    val stats = api.getStatistiques()
    
    // Sauvegarder dans le cache
    database.statistiquesDao().insert(
        StatistiquesCache(
            userId = userId,
            data = Json.encodeToString(stats),
            timestamp = now
        )
    )
    
    return stats
}
```

### Pagination

Pour l'historique:

```kotlin
@GET("api/progression/historique")
suspend fun getHistorique(
    @Query("page") page: Int,
    @Query("size") size: Int = 20
): Page<ProgressionJournaliere>
```

## Résumé

Le système de progression fonctionne en 4 phases:
1. **Inscription** - L'utilisateur choisit et démarre un programme
2. **Suivi quotidien** - Enregistrement des repas, activités et poids
3. **Calcul automatique** - Le backend calcule les statistiques en temps réel
4. **Visualisation** - Le frontend affiche la progression avec graphiques et badges

Les données sont synchronisées via des appels API REST, avec possibilité de cache local pour améliorer les performances.
