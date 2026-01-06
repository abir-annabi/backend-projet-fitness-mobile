# 📦 Code Complet - Système des Programmes HealthyApp

## 📋 Vue d'Ensemble

Cette documentation contient **TOUS les codes complets** des 25 classes qui composent le système des programmes HealthyApp.

---

## 🗃️ PARTIE 1: ENTITÉS (Entity)

### 1. User.java

```java
package com.project.api.entity;

import jakarta.persistence.*;
import java.time.LocalDate;

@Entity
@Table(name = "users")
public class User {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(nullable = false)
    private String nom;
    
    @Column(nullable = false)
    private String prenom;
    
    @Column(nullable = false, unique = true)
    private String numTel;
    
    @Column(nullable = false, unique = true)
    private String adresseEmail;
    
    @Column(nullable = false)
    private String motDePasse;
    
    @Column(nullable = false)
    private LocalDate dateNaissance;
    
    // Caractéristiques physiques
    @Column
    private Double taille; // en mètres (ex: 1.75)
    
    @Column
    private Double poids; // en kg
    
    @Column
    private String sexe; // "HOMME" ou "FEMME"
    
    @Column
    private String objectif; // "PERTE_POIDS", "PRISE_MASSE", "MAINTIEN"
    
    @Column
    private String niveauActivite; // "SEDENTAIRE", "LEGER", "MODERE", "INTENSE", "TRES_INTENSE"
    
    // Constructeurs
    public User() {
    }
    
    public User(Long id, String nom, String prenom, String numTel, String adresseEmail, String motDePasse, LocalDate dateNaissance) {
        this.id = id;
        this.nom = nom;
        this.prenom = prenom;
        this.numTel = numTel;
        this.adresseEmail = adresseEmail;
        this.motDePasse = motDePasse;
        this.dateNaissance = dateNaissance;
    }
    
    // Getters
    public Long getId() { return id; }
    public String getNom() { return nom; }
    public String getPrenom() { return prenom; }
    public String getNumTel() { return numTel; }
    public String getAdresseEmail() { return adresseEmail; }
    public String getMotDePasse() { return motDePasse; }
    public LocalDate getDateNaissance() { return dateNaissance; }
    public Double getTaille() { return taille; }
    public Double getPoids() { return poids; }
    public String getSexe() { return sexe; }
    public String getObjectif() { return objectif; }
    public String getNiveauActivite() { return niveauActivite; }
    
    // Setters
    public void setId(Long id) { this.id = id; }
    public void setNom(String nom) { this.nom = nom; }
    public void setPrenom(String prenom) { this.prenom = prenom; }
    public void setNumTel(String numTel) { this.numTel = numTel; }
    public void setAdresseEmail(String adresseEmail) { this.adresseEmail = adresseEmail; }
    public void setMotDePasse(String motDePasse) { this.motDePasse = motDePasse; }
    public void setDateNaissance(LocalDate dateNaissance) { this.dateNaissance = dateNaissance; }
    public void setTaille(Double taille) { this.taille = taille; }
    public void setPoids(Double poids) { this.poids = poids; }
    public void setSexe(String sexe) { this.sexe = sexe; }
    public void setObjectif(String objectif) { this.objectif = objectif; }
    public void setNiveauActivite(String niveauActivite) { this.niveauActivite = niveauActivite; }
    
    // Méthodes utiles
    public Double calculerIMC() {
        if (taille != null && poids != null && taille > 0) {
            return poids / (taille * taille);
        }
        return null;
    }
    
    public Integer calculerAge() {
        if (dateNaissance != null) {
            return LocalDate.now().getYear() - dateNaissance.getYear();
        }
        return null;
    }
}
```
    
    @Column(nullable = false)
    private LocalDate dateDebut;
    
    @Column(nullable = false)
    private LocalDate dateFinPrevue;
    
    @Column(nullable = false)
    private String statut; // EN_COURS, TERMINE, ABANDONNE, PAUSE
    
    @Column
    private Double poidsDebut;
    
    @Column
    private Double poidsActuel;
    
    @Column
    private Double poidsObjectif;
    
    @Column
    private LocalDate dateFin; // Date réelle de fin
    
    // Constructeurs
    public UserProgramme() {
    }
    
    public UserProgramme(User user, Programme programme, LocalDate dateDebut, Double poidsDebut, Double poidsObjectif) {
        this.user = user;
        this.programme = programme;
        this.dateDebut = dateDebut;
        this.dateFinPrevue = dateDebut.plusDays(programme.getDureeJours());
        this.statut = "EN_COURS";
        this.poidsDebut = poidsDebut;
        this.poidsActuel = poidsDebut;
        this.poidsObjectif = poidsObjectif;
    }
    
    // Getters
    public Long getId() { return id; }
    public User getUser() { return user; }
    public Programme getProgramme() { return programme; }
    public LocalDate getDateDebut() { return dateDebut; }
    public LocalDate getDateFinPrevue() { return dateFinPrevue; }
    public String getStatut() { return statut; }
    public Double getPoidsDebut() { return poidsDebut; }
    public Double getPoidsActuel() { return poidsActuel; }
    public Double getPoidsObjectif() { return poidsObjectif; }
    public LocalDate getDateFin() { return dateFin; }
    
    // Setters
    public void setId(Long id) { this.id = id; }
    public void setUser(User user) { this.user = user; }
    public void setProgramme(Programme programme) { this.programme = programme; }
    public void setDateDebut(LocalDate dateDebut) { this.dateDebut = dateDebut; }
    public void setDateFinPrevue(LocalDate dateFinPrevue) { this.dateFinPrevue = dateFinPrevue; }
    public void setStatut(String statut) { this.statut = statut; }
    public void setPoidsDebut(Double poidsDebut) { this.poidsDebut = poidsDebut; }
    public void setPoidsActuel(Double poidsActuel) { this.poidsActuel = poidsActuel; }
    public void setPoidsObjectif(Double poidsObjectif) { this.poidsObjectif = poidsObjectif; }
    public void setDateFin(LocalDate dateFin) { this.dateFin = dateFin; }
    
    // Méthodes utiles
    public Integer getJourActuel() {
        if (dateDebut == null) return 1;
        
        LocalDate aujourdhui = LocalDate.now();
        long joursEcoules = ChronoUnit.DAYS.between(dateDebut, aujourdhui) + 1;
        
        return (int) Math.min(joursEcoules, programme.getDureeJours());
    }

    public Integer getJoursRestants() {
        return Math.max(0, programme.getDureeJours() - getJourActuel());
    }
}
```
### 4. ProgressionJournaliere.java

```java
package com.project.api.entity;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import jakarta.persistence.*;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "progression_journaliere")
public class ProgressionJournaliere {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @ManyToOne
    @JoinColumn(name = "user_programme_id", nullable = false)
    @JsonIgnoreProperties({"progressions", "user"})
    private UserProgramme userProgramme;
    
    @Column(nullable = false)
    private LocalDate date;
    
    @Column(nullable = false)
    private Integer jourProgramme; // Ex: Jour 5 sur 30
    
    @ManyToMany
    @JoinTable(
        name = "progression_plats_consommes",
        joinColumns = @JoinColumn(name = "progression_id"),
        inverseJoinColumns = @JoinColumn(name = "plat_id")
    )
    private List<Plat> platsConsommes = new ArrayList<>();
    
    @ManyToMany
    @JoinTable(
        name = "progression_activites_realisees",
        joinColumns = @JoinColumn(name = "progression_id"),
        inverseJoinColumns = @JoinColumn(name = "activite_id")
    )
    private List<ActiviteSportive> activitesRealisees = new ArrayList<>();
    
    @Column
    private Double poidsJour;
    
    @Column(length = 1000)
    private String notes;
    
    @Column(nullable = false)
    private String statutJour; // COMPLETE, PARTIEL, NON_FAIT
    
    @Column
    private Integer scoreJour; // 0-100
    
    @Column
    private Integer caloriesConsommees;
    
    // Constructeurs
    public ProgressionJournaliere() {
    }
    
    public ProgressionJournaliere(UserProgramme userProgramme, LocalDate date, Integer jourProgramme) {
        this.userProgramme = userProgramme;
        this.date = date;
        this.jourProgramme = jourProgramme;
        this.statutJour = "NON_FAIT";
        this.scoreJour = 0;
    }
    
    // Getters
    public Long getId() { return id; }
    public UserProgramme getUserProgramme() { return userProgramme; }
    public LocalDate getDate() { return date; }
    public Integer getJourProgramme() { return jourProgramme; }
    public List<Plat> getPlatsConsommes() { return platsConsommes; }
    public List<ActiviteSportive> getActivitesRealisees() { return activitesRealisees; }
    public Double getPoidsJour() { return poidsJour; }
    public String getNotes() { return notes; }
    public String getStatutJour() { return statutJour; }
    public Integer getScoreJour() { return scoreJour; }
    public Integer getCaloriesConsommees() { return caloriesConsommees; }
    
    // Setters
    public void setId(Long id) { this.id = id; }
    public void setUserProgramme(UserProgramme userProgramme) { this.userProgramme = userProgramme; }
    public void setDate(LocalDate date) { this.date = date; }
    public void setJourProgramme(Integer jourProgramme) { this.jourProgramme = jourProgramme; }
    public void setPlatsConsommes(List<Plat> platsConsommes) { this.platsConsommes = platsConsommes; }
    public void setActivitesRealisees(List<ActiviteSportive> activitesRealisees) { this.activitesRealisees = activitesRealisees; }
    public void setPoidsJour(Double poidsJour) { this.poidsJour = poidsJour; }
    public void setNotes(String notes) { this.notes = notes; }
    public void setStatutJour(String statutJour) { this.statutJour = statutJour; }
    public void setScoreJour(Integer scoreJour) { this.scoreJour = scoreJour; }
    public void setCaloriesConsommees(Integer caloriesConsommees) { this.caloriesConsommees = caloriesConsommees; }
    
    // Méthode pour calculer les calories
    public void calculerCalories() {
        if (platsConsommes != null && !platsConsommes.isEmpty()) {
            this.caloriesConsommees = platsConsommes.stream()
                .mapToInt(Plat::getCalories)
                .sum();
        }
    }
}
```

### 5. Plat.java

```java
package com.project.api.entity;

import jakarta.persistence.*;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "plats")
public class Plat {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(nullable = false)
    private String nom;
    
    @Column(length = 2000)
    private String description;
    
    @ElementCollection
    @CollectionTable(name = "plat_ingredients", joinColumns = @JoinColumn(name = "plat_id"))
    @Column(name = "ingredient")
    private List<String> ingredients = new ArrayList<>();
    
    @Column(nullable = false)
    private Integer calories;
    
    @Column(nullable = false)
    private String categorie; // petit-dejeuner, dejeuner, diner, collation
    
    private String imageUrl;
    
    @Column(nullable = false)
    private Integer tempsPreparation; // en minutes
    
    // Constructeurs
    public Plat() {
    }
    
    public Plat(Long id, String nom, String description, List<String> ingredients, Integer calories, 
                String categorie, String imageUrl, Integer tempsPreparation) {
        this.id = id;
        this.nom = nom;
        this.description = description;
        this.ingredients = ingredients;
        this.calories = calories;
        this.categorie = categorie;
        this.imageUrl = imageUrl;
        this.tempsPreparation = tempsPreparation;
    }
    
    // Getters
    public Long getId() { return id; }
    public String getNom() { return nom; }
    public String getDescription() { return description; }
    public List<String> getIngredients() { return ingredients; }
    public Integer getCalories() { return calories; }
    public String getCategorie() { return categorie; }
    public String getImageUrl() { return imageUrl; }
    public Integer getTempsPreparation() { return tempsPreparation; }
    
    // Setters
    public void setId(Long id) { this.id = id; }
    public void setNom(String nom) { this.nom = nom; }
    public void setDescription(String description) { this.description = description; }
    public void setIngredients(List<String> ingredients) { this.ingredients = ingredients; }
    public void setCalories(Integer calories) { this.calories = calories; }
    public void setCategorie(String categorie) { this.categorie = categorie; }
    public void setImageUrl(String imageUrl) { this.imageUrl = imageUrl; }
    public void setTempsPreparation(Integer tempsPreparation) { this.tempsPreparation = tempsPreparation; }
}
```

### 6. ActiviteSportive.java

```java
package com.project.api.entity;

import jakarta.persistence.*;

@Entity
@Table(name = "activites_sportives")
public class ActiviteSportive {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(nullable = false)
    private String nom;
    
    @Column(length = 1000)
    private String description;
    
    @Column(nullable = false)
    private Integer dureeMinutes;
    
    @Column(nullable = false)
    private Integer caloriesBrulees;
    
    @Column(nullable = false)
    private String niveau; // DEBUTANT, INTERMEDIAIRE, AVANCE
    
    @Column(nullable = false)
    private String type; // CARDIO, MUSCULATION, YOGA, STRETCHING, HIIT
    
    @Column
    private String videoUrl;
    
    @Column
    private String imageUrl;
    
    // Constructeurs
    public ActiviteSportive() {
    }
    
    public ActiviteSportive(String nom, String description, Integer dureeMinutes, Integer caloriesBrulees, 
                           String niveau, String type) {
        this.nom = nom;
        this.description = description;
        this.dureeMinutes = dureeMinutes;
        this.caloriesBrulees = caloriesBrulees;
        this.niveau = niveau;
        this.type = type;
    }
    
    // Getters
    public Long getId() { return id; }
    public String getNom() { return nom; }
    public String getDescription() { return description; }
    public Integer getDureeMinutes() { return dureeMinutes; }
    public Integer getCaloriesBrulees() { return caloriesBrulees; }
    public String getNiveau() { return niveau; }
    public String getType() { return type; }
    public String getVideoUrl() { return videoUrl; }
    public String getImageUrl() { return imageUrl; }
    
    // Setters
    public void setId(Long id) { this.id = id; }
    public void setNom(String nom) { this.nom = nom; }
    public void setDescription(String description) { this.description = description; }
    public void setDureeMinutes(Integer dureeMinutes) { this.dureeMinutes = dureeMinutes; }
    public void setCaloriesBrulees(Integer caloriesBrulees) { this.caloriesBrulees = caloriesBrulees; }
    public void setNiveau(String niveau) { this.niveau = niveau; }
    public void setType(String type) { this.type = type; }
    public void setVideoUrl(String videoUrl) { this.videoUrl = videoUrl; }
    public void setImageUrl(String imageUrl) { this.imageUrl = imageUrl; }
}
```

### 7. Badge.java

```java
package com.project.api.entity;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "badges")
public class Badge {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @ManyToOne
    @JoinColumn(name = "user_id", nullable = false)
    @JsonIgnoreProperties({"motDePasse", "badges", "programmes"})
    private User user;
    
    @Column(nullable = false)
    private String nom; // DEBUTANT, REGULIER, CHAMPION, SPORTIF, NUTRITIONNISTE, OBJECTIF_ATTEINT
    
    @Column(nullable = false)
    private String titre;
    
    @Column(length = 500)
    private String description;
    
    @Column(nullable = false)
    private LocalDateTime dateObtention;
    
    @Column
    private String icone; // emoji ou URL
    
    // Constructeurs
    public Badge() {
    }
    
    public Badge(User user, String nom, String titre, String description, String icone) {
        this.user = user;
        this.nom = nom;
        this.titre = titre;
        this.description = description;
        this.icone = icone;
        this.dateObtention = LocalDateTime.now();
    }
    
    // Getters
    public Long getId() { return id; }
    public User getUser() { return user; }
    public String getNom() { return nom; }
    public String getTitre() { return titre; }
    public String getDescription() { return description; }
    public LocalDateTime getDateObtention() { return dateObtention; }
    public String getIcone() { return icone; }
    
    // Setters
    public void setId(Long id) { this.id = id; }
    public void setUser(User user) { this.user = user; }
    public void setNom(String nom) { this.nom = nom; }
    public void setTitre(String titre) { this.titre = titre; }
    public void setDescription(String description) { this.description = description; }
    public void setDateObtention(LocalDateTime dateObtention) { this.dateObtention = dateObtention; }
    public void setIcone(String icone) { this.icone = icone; }
}
```

---

## 📦 PARTIE 2: DTOs (Data Transfer Objects)

### 8. UserProgrammeRequest.java

```java
package com.project.api.dto;

import jakarta.validation.constraints.NotNull;
import java.time.LocalDate;

public class UserProgrammeRequest {
    
    @NotNull(message = "L'ID du programme est obligatoire")
    private Long programmeId;
    
    private Double poidsDebut;
    
    private Double poidsObjectif;
    
    private LocalDate dateDebut;
    
    // Constructeurs
    public UserProgrammeRequest() {
    }
    
    public UserProgrammeRequest(Long programmeId, Double poidsDebut, Double poidsObjectif, LocalDate dateDebut) {
        this.programmeId = programmeId;
        this.poidsDebut = poidsDebut;
        this.poidsObjectif = poidsObjectif;
        this.dateDebut = dateDebut;
    }
    
    // Getters
    public Long getProgrammeId() { return programmeId; }
    public Double getPoidsDebut() { return poidsDebut; }
    public Double getPoidsObjectif() { return poidsObjectif; }
    public LocalDate getDateDebut() { return dateDebut; }
    
    // Setters
    public void setProgrammeId(Long programmeId) { this.programmeId = programmeId; }
    public void setPoidsDebut(Double poidsDebut) { this.poidsDebut = poidsDebut; }
    public void setPoidsObjectif(Double poidsObjectif) { this.poidsObjectif = poidsObjectif; }
    public void setDateDebut(LocalDate dateDebut) { this.dateDebut = dateDebut; }
}
```
### 9. ProgressionJournaliereRequest.java

```java
package com.project.api.dto;

import java.time.LocalDate;
import java.util.List;

public class ProgressionJournaliereRequest {
    
    private LocalDate date;
    private List<Long> platIds;
    private List<Long> activiteIds;
    private Double poidsJour;
    private String notes;
    
    // Constructeurs
    public ProgressionJournaliereRequest() {
    }
    
    // Getters
    public LocalDate getDate() { return date; }
    public List<Long> getPlatIds() { return platIds; }
    public List<Long> getActiviteIds() { return activiteIds; }
    public Double getPoidsJour() { return poidsJour; }
    public String getNotes() { return notes; }
    
    // Setters
    public void setDate(LocalDate date) { this.date = date; }
    public void setPlatIds(List<Long> platIds) { this.platIds = platIds; }
    public void setActiviteIds(List<Long> activiteIds) { this.activiteIds = activiteIds; }
    public void setPoidsJour(Double poidsJour) { this.poidsJour = poidsJour; }
    public void setNotes(String notes) { this.notes = notes; }
}
```

### 10. StatistiquesResponse.java

```java
package com.project.api.dto;

import java.util.List;

public class StatistiquesResponse {
    
    private Integer progressionGlobale; // 0-100%
    private Integer tauxCompletion;
    private Integer tauxRepas;
    private Integer tauxActivites;
    private Integer evolutionPhysique;
    
    private Integer streakActuel;
    private Integer meilleurStreak;
    private Integer joursActifs;
    
    private Integer jourActuel;
    private Integer joursTotal;
    private Integer joursRestants;
    
    private Double poidsDebut;
    private Double poidsActuel;
    private Double poidsObjectif;
    private Double evolutionPoids;
    
    private Integer caloriesMoyennes;
    private Integer totalPlatsConsommes;
    private Integer totalActivitesRealisees;
    
    private List<BadgeResponse> badges;
    
    // Constructeurs
    public StatistiquesResponse() {
    }
    
    // Getters et Setters
    public Integer getProgressionGlobale() { return progressionGlobale; }
    public void setProgressionGlobale(Integer progressionGlobale) { this.progressionGlobale = progressionGlobale; }
    
    public Integer getTauxCompletion() { return tauxCompletion; }
    public void setTauxCompletion(Integer tauxCompletion) { this.tauxCompletion = tauxCompletion; }
    
    public Integer getTauxRepas() { return tauxRepas; }
    public void setTauxRepas(Integer tauxRepas) { this.tauxRepas = tauxRepas; }
    
    public Integer getTauxActivites() { return tauxActivites; }
    public void setTauxActivites(Integer tauxActivites) { this.tauxActivites = tauxActivites; }
    
    public Integer getEvolutionPhysique() { return evolutionPhysique; }
    public void setEvolutionPhysique(Integer evolutionPhysique) { this.evolutionPhysique = evolutionPhysique; }
    
    public Integer getStreakActuel() { return streakActuel; }
    public void setStreakActuel(Integer streakActuel) { this.streakActuel = streakActuel; }
    
    public Integer getMeilleurStreak() { return meilleurStreak; }
    public void setMeilleurStreak(Integer meilleurStreak) { this.meilleurStreak = meilleurStreak; }
    
    public Integer getJoursActifs() { return joursActifs; }
    public void setJoursActifs(Integer joursActifs) { this.joursActifs = joursActifs; }
    
    public Integer getJourActuel() { return jourActuel; }
    public void setJourActuel(Integer jourActuel) { this.jourActuel = jourActuel; }
    
    public Integer getJoursTotal() { return joursTotal; }
    public void setJoursTotal(Integer joursTotal) { this.joursTotal = joursTotal; }
    
    public Integer getJoursRestants() { return joursRestants; }
    public void setJoursRestants(Integer joursRestants) { this.joursRestants = joursRestants; }
    
    public Double getPoidsDebut() { return poidsDebut; }
    public void setPoidsDebut(Double poidsDebut) { this.poidsDebut = poidsDebut; }
    
    public Double getPoidsActuel() { return poidsActuel; }
    public void setPoidsActuel(Double poidsActuel) { this.poidsActuel = poidsActuel; }
    
    public Double getPoidsObjectif() { return poidsObjectif; }
    public void setPoidsObjectif(Double poidsObjectif) { this.poidsObjectif = poidsObjectif; }
    
    public Double getEvolutionPoids() { return evolutionPoids; }
    public void setEvolutionPoids(Double evolutionPoids) { this.evolutionPoids = evolutionPoids; }
    
    public Integer getCaloriesMoyennes() { return caloriesMoyennes; }
    public void setCaloriesMoyennes(Integer caloriesMoyennes) { this.caloriesMoyennes = caloriesMoyennes; }
    
    public Integer getTotalPlatsConsommes() { return totalPlatsConsommes; }
    public void setTotalPlatsConsommes(Integer totalPlatsConsommes) { this.totalPlatsConsommes = totalPlatsConsommes; }
    
    public Integer getTotalActivitesRealisees() { return totalActivitesRealisees; }
    public void setTotalActivitesRealisees(Integer totalActivitesRealisees) { this.totalActivitesRealisees = totalActivitesRealisees; }
    
    public List<BadgeResponse> getBadges() { return badges; }
    public void setBadges(List<BadgeResponse> badges) { this.badges = badges; }
}
```
### 11. BadgeResponse.java

```java
package com.project.api.dto;

import java.time.LocalDateTime;

public class BadgeResponse {
    
    private Long id;
    private String nom;
    private String titre;
    private String description;
    private LocalDateTime dateObtention;
    private String icone;
    
    // Constructeurs
    public BadgeResponse() {
    }
    
    public BadgeResponse(Long id, String nom, String titre, String description, LocalDateTime dateObtention, String icone) {
        this.id = id;
        this.nom = nom;
        this.titre = titre;
        this.description = description;
        this.dateObtention = dateObtention;
        this.icone = icone;
    }
    
    // Getters
    public Long getId() { return id; }
    public String getNom() { return nom; }
    public String getTitre() { return titre; }
    public String getDescription() { return description; }
    public LocalDateTime getDateObtention() { return dateObtention; }
    public String getIcone() { return icone; }
    
    // Setters
    public void setId(Long id) { this.id = id; }
    public void setNom(String nom) { this.nom = nom; }
    public void setTitre(String titre) { this.titre = titre; }
    public void setDescription(String description) { this.description = description; }
    public void setDateObtention(LocalDateTime dateObtention) { this.dateObtention = dateObtention; }
    public void setIcone(String icone) { this.icone = icone; }
}
```

### 12. MessageResponse.java

```java
package com.project.api.dto;

public class MessageResponse {
    
    private String message;
    
    // Constructeurs
    public MessageResponse() {
    }
    
    public MessageResponse(String message) {
        this.message = message;
    }
    
    // Getters
    public String getMessage() {
        return message;
    }
    
    // Setters
    public void setMessage(String message) {
        this.message = message;
    }
}
```

---

## 🗃️ PARTIE 3: REPOSITORIES

### 13. UserRepository.java

```java
package com.project.api.repository;

import com.project.api.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface UserRepository extends JpaRepository<User, Long> {
    Optional<User> findByAdresseEmail(String adresseEmail);
    Optional<User> findByNumTel(String numTel);
    boolean existsByAdresseEmail(String adresseEmail);
    boolean existsByNumTel(String numTel);
}
```
### 14. ProgrammeRepository.java

```java
package com.project.api.repository;

import com.project.api.entity.Programme;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ProgrammeRepository extends JpaRepository<Programme, Long> {
    List<Programme> findByObjectif(String objectif);
}
```

### 15. UserProgrammeRepository.java

```java
package com.project.api.repository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import com.project.api.entity.UserProgramme;

@Repository
public interface UserProgrammeRepository extends JpaRepository<UserProgramme, Long> {
    List<UserProgramme> findByUserId(Long userId);
    List<UserProgramme> findByUserIdAndStatut(Long userId, String statut);
    boolean existsByUserIdAndStatut(Long userId, String statut);
}
```

### 16. ProgressionJournaliereRepository.java

```java
package com.project.api.repository;

import com.project.api.entity.ProgressionJournaliere;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

@Repository
public interface ProgressionJournaliereRepository extends JpaRepository<ProgressionJournaliere, Long> {
    List<ProgressionJournaliere> findByUserProgrammeId(Long userProgrammeId);
    Optional<ProgressionJournaliere> findByUserProgrammeIdAndDate(Long userProgrammeId, LocalDate date);
    List<ProgressionJournaliere> findByUserProgrammeIdOrderByDateDesc(Long userProgrammeId);
    long countByUserProgrammeIdAndStatutJour(Long userProgrammeId, String statutJour);
}
```

### 17. PlatRepository.java

```java
package com.project.api.repository;

import com.project.api.entity.Plat;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface PlatRepository extends JpaRepository<Plat, Long> {
    List<Plat> findByCategorie(String categorie);
    List<Plat> findByCaloriesLessThanEqual(Integer calories);
    List<Plat> findByTempsPreparationLessThanEqual(Integer tempsPreparation);
}
```

### 18. ActiviteSportiveRepository.java

```java
package com.project.api.repository;

import com.project.api.entity.ActiviteSportive;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ActiviteSportiveRepository extends JpaRepository<ActiviteSportive, Long> {
    List<ActiviteSportive> findByType(String type);
    List<ActiviteSportive> findByNiveau(String niveau);
    List<ActiviteSportive> findByTypeAndNiveau(String type, String niveau);
    List<ActiviteSportive> findByDureeMinutesLessThanEqual(Integer dureeMinutes);
}
```
### 19. BadgeRepository.java

```java
package com.project.api.repository;

import com.project.api.entity.Badge;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface BadgeRepository extends JpaRepository<Badge, Long> {
    List<Badge> findByUserId(Long userId);
    boolean existsByUserIdAndNom(Long userId, String nom);
}
```

---

## 🔧 PARTIE 4: SERVICES

### 20. ProgrammeService.java

```java
package com.project.api.service;

import java.time.LocalDate;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.project.api.dto.BadgeResponse;
import com.project.api.dto.StatistiquesResponse;
import com.project.api.dto.UserProgrammeRequest;
import com.project.api.entity.Badge;
import com.project.api.entity.Programme;
import com.project.api.entity.ProgressionJournaliere;
import com.project.api.entity.User;
import com.project.api.entity.UserProgramme;
import com.project.api.exception.ResourceNotFoundException;
import com.project.api.repository.BadgeRepository;
import com.project.api.repository.ProgrammeRepository;
import com.project.api.repository.ProgressionJournaliereRepository;
import com.project.api.repository.UserProgrammeRepository;
import com.project.api.repository.UserRepository;

@Service
public class ProgrammeService {
    
    private final UserProgrammeRepository userProgrammeRepository;
    private final ProgrammeRepository programmeRepository;
    private final UserRepository userRepository;
    private final ProgressionJournaliereRepository progressionRepository;
    private final BadgeRepository badgeRepository;
    
    @Autowired
    public ProgrammeService(UserProgrammeRepository userProgrammeRepository,
                           ProgrammeRepository programmeRepository,
                           UserRepository userRepository,
                           ProgressionJournaliereRepository progressionRepository,
                           BadgeRepository badgeRepository) {
        this.userProgrammeRepository = userProgrammeRepository;
        this.programmeRepository = programmeRepository;
        this.userRepository = userRepository;
        this.progressionRepository = progressionRepository;
        this.badgeRepository = badgeRepository;
    }
    
    public List<Programme> getAllProgrammes() {
        return programmeRepository.findAll();
    }
    
    public Programme getProgrammeById(Long id) {
        return programmeRepository.findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("Programme non trouvé avec l'ID: " + id));
    }
    
    @Transactional
    public UserProgramme assignerProgramme(Long userId, UserProgrammeRequest request) {
        User user = userRepository.findById(userId)
            .orElseThrow(() -> new RuntimeException("Utilisateur non trouvé"));
        
        Programme programme = programmeRepository.findById(request.getProgrammeId())
            .orElseThrow(() -> new RuntimeException("Programme non trouvé"));
        
        // Vérifier qu'il n'y a pas déjà un programme en cours
        if (userProgrammeRepository.existsByUserIdAndStatut(userId, "EN_COURS")) {
            throw new RuntimeException("Vous avez déjà un programme en cours");
        }
        
        LocalDate dateDebut = request.getDateDebut() != null ? request.getDateDebut() : LocalDate.now();
        
        UserProgramme userProgramme = new UserProgramme(
            user, 
            programme, 
            dateDebut,
            request.getPoidsDebut(),
            request.getPoidsObjectif()
        );
        
        // Générer les progressions journalières
        for (int jour = 1; jour <= programme.getDureeJours(); jour++) {
            LocalDate dateJour = dateDebut.plusDays(jour - 1);
            ProgressionJournaliere progression = new ProgressionJournaliere(userProgramme, dateJour, jour);
            progressionRepository.save(progression);
        }
        
        return userProgrammeRepository.save(userProgramme);
    }
    
    @Transactional(readOnly = true)
    public StatistiquesResponse getStatistiques(Long userId) {
        UserProgramme userProgramme = getProgrammeActif(userId);
        List<ProgressionJournaliere> progressions = progressionRepository
            .findByUserProgrammeId(userProgramme.getId());
        
        StatistiquesResponse stats = new StatistiquesResponse();
        
        // Calcul des taux
        int joursTotal = userProgramme.getProgramme().getDureeJours();
        int jourActuel = userProgramme.getJourActuel();
        long joursCompletes = progressionRepository.countByUserProgrammeIdAndStatutJour(
            userProgramme.getId(), "COMPLETE");
        
        stats.setProgressionGlobale((int) ((jourActuel * 100) / joursTotal));
        stats.setTauxCompletion((int) ((joursCompletes * 100) / jourActuel));
        stats.setJourActuel(jourActuel);
        stats.setJoursTotal(joursTotal);
        stats.setJoursRestants(userProgramme.getJoursRestants());
        stats.setPoidsDebut(userProgramme.getPoidsDebut());
        stats.setPoidsActuel(userProgramme.getPoidsActuel());
        stats.setPoidsObjectif(userProgramme.getPoidsObjectif());
        
        if (userProgramme.getPoidsDebut() != null && userProgramme.getPoidsActuel() != null) {
            stats.setEvolutionPoids(userProgramme.getPoidsActuel() - userProgramme.getPoidsDebut());
        }
        
        // Calcul des moyennes
        int totalCalories = progressions.stream()
            .mapToInt(p -> p.getCaloriesConsommees() != null ? p.getCaloriesConsommees() : 0)
            .sum();
        stats.setCaloriesMoyennes(jourActuel > 0 ? totalCalories / jourActuel : 0);
        
        int totalPlats = progressions.stream()
            .mapToInt(p -> p.getPlatsConsommes().size())
            .sum();
        stats.setTotalPlatsConsommes(totalPlats);
        
        int totalActivites = progressions.stream()
            .mapToInt(p -> p.getActivitesRealisees().size())
            .sum();
        stats.setTotalActivitesRealisees(totalActivites);
        
        // Badges
        List<Badge> badges = badgeRepository.findByUserId(userId);
        List<BadgeResponse> badgeResponses = badges.stream()
            .map(b -> new BadgeResponse(b.getId(), b.getNom(), b.getTitre(), 
                                      b.getDescription(), b.getDateObtention(), b.getIcone()))
            .toList();
        stats.setBadges(badgeResponses);
        
        return stats;
    }
    
    public UserProgramme getProgrammeActif(Long userId) {
        List<UserProgramme> programmes = userProgrammeRepository.findByUserIdAndStatut(userId, "EN_COURS");
        if (programmes.isEmpty()) {
            throw new RuntimeException("Aucun programme actif trouvé");
        }
        return programmes.get(0);
    }
    
    public List<UserProgramme> getHistoriqueProgrammes(Long userId) {
        return userProgrammeRepository.findByUserId(userId);
    }
    
    @Transactional
    public void terminerProgramme(Long userId) {
        UserProgramme userProgramme = getProgrammeActif(userId);
        userProgramme.setStatut("TERMINE");
        userProgramme.setDateFin(LocalDate.now());
        userProgrammeRepository.save(userProgramme);
        
        // Attribuer badge objectif atteint
        verifierEtAttribuerBadge(userId, "OBJECTIF_ATTEINT", "Objectif Atteint!", 
                                "Félicitations! Vous avez terminé votre programme", "🏆");
    }
    
    @Transactional
    public void pauserProgramme(Long userId) {
        UserProgramme userProgramme = getProgrammeActif(userId);
        userProgramme.setStatut("PAUSE");
        userProgrammeRepository.save(userProgramme);
    }
    
    @Transactional
    public void reprendreProgramme(Long userId) {
        List<UserProgramme> programmes = userProgrammeRepository.findByUserIdAndStatut(userId, "PAUSE");
        if (programmes.isEmpty()) {
            throw new RuntimeException("Aucun programme en pause trouvé");
        }
        UserProgramme userProgramme = programmes.get(0);
        userProgramme.setStatut("EN_COURS");
        userProgrammeRepository.save(userProgramme);
    }
    
    private void verifierEtAttribuerBadge(Long userId, String nomBadge, String titre, 
                                         String description, String icone) {
        if (!badgeRepository.existsByUserIdAndNom(userId, nomBadge)) {
            User user = userRepository.findById(userId).orElseThrow();
            Badge badge = new Badge(user, nomBadge, titre, description, icone);
            badgeRepository.save(badge);
        }
    }
}
```

### 21. ProgressionService.java

```java
package com.project.api.service;

import com.project.api.entity.*;
import com.project.api.repository.*;
import com.project.api.dto.ProgressionJournaliereRequest;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;

@Service
public class ProgressionService {
    
    private final ProgressionJournaliereRepository progressionRepository;
    private final UserProgrammeRepository userProgrammeRepository;
    private final UserRepository userRepository;
    private final BadgeRepository badgeRepository;
    private final PlatRepository platRepository;
    private final ActiviteSportiveRepository activiteSportiveRepository;
    
    @Autowired
    public ProgressionService(ProgressionJournaliereRepository progressionRepository,
                             UserProgrammeRepository userProgrammeRepository,
                             UserRepository userRepository,
                             BadgeRepository badgeRepository,
                             PlatRepository platRepository,
                             ActiviteSportiveRepository activiteSportiveRepository) {
        this.progressionRepository = progressionRepository;
        this.userProgrammeRepository = userProgrammeRepository;
        this.userRepository = userRepository;
        this.badgeRepository = badgeRepository;
        this.platRepository = platRepository;
        this.activiteSportiveRepository = activiteSportiveRepository;
    }
    
    @Transactional
    public ProgressionJournaliere enregistrerProgression(Long userId, ProgressionJournaliereRequest request) {
        UserProgramme userProgramme = userProgrammeRepository.findByUserIdAndStatut(userId, "EN_COURS")
            .stream()
            .findFirst()
            .orElseThrow(() -> new RuntimeException("Aucun programme actif trouvé"));
        
        ProgressionJournaliere progression = progressionRepository
            .findByUserProgrammeIdAndDate(userProgramme.getId(), request.getDate())
            .orElse(new ProgressionJournaliere(userProgramme, request.getDate(), 
                    userProgramme.getJourActuel()));
        
        // Charger les plats
        if (request.getPlatIds() != null && !request.getPlatIds().isEmpty()) {
            List<Plat> plats = platRepository.findAllById(request.getPlatIds());
            progression.setPlatsConsommes(plats);
        }
        
        // Charger les activités
        if (request.getActiviteIds() != null && !request.getActiviteIds().isEmpty()) {
            List<ActiviteSportive> activites = activiteSportiveRepository.findAllById(request.getActiviteIds());
            progression.setActivitesRealisees(activites);
        }
        
        // Mettre à jour le poids
        if (request.getPoidsJour() != null) {
            progression.setPoidsJour(request.getPoidsJour());
            userProgramme.setPoidsActuel(request.getPoidsJour());
            userProgrammeRepository.save(userProgramme);
        }
        
        progression.setNotes(request.getNotes());
        
        // Calculer le statut et le score
        calculerStatutEtScore(progression);
        
        // Calculer les calories
        progression.calculerCalories();
        
        ProgressionJournaliere saved = progressionRepository.save(progression);
        
        // Vérifier et attribuer des badges
        verifierBadges(userId, saved);
        
        return saved;
    }
    
    private void calculerStatutEtScore(ProgressionJournaliere progression) {
        int score = 0;
        
        // Points pour les plats (50%)
        if (!progression.getPlatsConsommes().isEmpty()) {
            score += 50;
        }
        
        // Points pour les activités (30%)
        if (!progression.getActivitesRealisees().isEmpty()) {
            score += 30;
        }
        
        // Points pour le poids (20%)
        if (progression.getPoidsJour() != null) {
            score += 20;
        }
        
        progression.setScoreJour(score);
        
        // Déterminer le statut
        if (score >= 80) {
            progression.setStatutJour("COMPLETE");
        } else if (score >= 30) {
            progression.setStatutJour("PARTIEL");
        } else {
            progression.setStatutJour("NON_FAIT");
        }
    }
    
    private void verifierBadges(Long userId, ProgressionJournaliere progression) {
        // Badge première progression
        if (progression.getScoreJour() > 0) {
            attribuerBadge(userId, "DEBUTANT", "Premier Pas", 
                          "Félicitations pour votre première progression!", "🌟");
        }
        
        // Badge journée complète
        if ("COMPLETE".equals(progression.getStatutJour())) {
            attribuerBadge(userId, "REGULIER", "Journée Parfaite", 
                          "Vous avez complété une journée parfaite!", "⭐");
        }
        
        // Vérifier les streaks
        UserProgramme userProgramme = progression.getUserProgramme();
        List<ProgressionJournaliere> progressions = progressionRepository
            .findByUserProgrammeIdOrderByDateDesc(userProgramme.getId());
        
        long streak = progressions.stream()
            .takeWhile(p -> "COMPLETE".equals(p.getStatutJour()))
            .count();
        
        if (streak >= 7) {
            attribuerBadge(userId, "CHAMPION", "Semaine Parfaite", 
                          "7 jours consécutifs de progression complète!", "🏆");
        }
    }
    
    private void attribuerBadge(Long userId, String nomBadge, String titre, String description, String icone) {
        if (!badgeRepository.existsByUserIdAndNom(userId, nomBadge)) {
            User user = userRepository.findById(userId).orElseThrow();
            Badge badge = new Badge(user, nomBadge, titre, description, icone);
            badgeRepository.save(badge);
        }
    }
    
    public List<ProgressionJournaliere> getHistoriqueProgression(Long userId) {
        UserProgramme userProgramme = userProgrammeRepository.findByUserIdAndStatut(userId, "EN_COURS")
            .stream()
            .findFirst()
            .orElseThrow(() -> new RuntimeException("Aucun programme actif trouvé"));
        
        return progressionRepository.findByUserProgrammeIdOrderByDateDesc(userProgramme.getId());
    }
    
    public ProgressionJournaliere getProgressionDuJour(Long userId) {
        UserProgramme userProgramme = userProgrammeRepository.findByUserIdAndStatut(userId, "EN_COURS")
            .stream()
            .findFirst()
            .orElseThrow(() -> new RuntimeException("Aucun programme actif trouvé"));
        
        return progressionRepository.findByUserProgrammeIdAndDate(userProgramme.getId(), LocalDate.now())
            .orElse(null);
    }
}
```

### 22. UserService.java

```java
package com.project.api.service;

import com.project.api.entity.User;
import com.project.api.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;

@Service
public class UserService {
    
    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    
    @Autowired
    public UserService(UserRepository userRepository, PasswordEncoder passwordEncoder) {
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
    }
    
    public List<User> getAllUsers() {
        return userRepository.findAll();
    }
    
    public Optional<User> getUserById(Long id) {
        return userRepository.findById(id);
    }
    
    public Optional<User> getUserByEmail(String email) {
        return userRepository.findByAdresseEmail(email);
    }
    
    @Transactional
    public User createUser(User user) {
        // Vérifier si l'email existe déjà
        if (userRepository.existsByAdresseEmail(user.getAdresseEmail())) {
            throw new RuntimeException("Un utilisateur avec cet email existe déjà");
        }
        
        // Vérifier si le numéro de téléphone existe déjà
        if (userRepository.existsByNumTel(user.getNumTel())) {
            throw new RuntimeException("Un utilisateur avec ce numéro de téléphone existe déjà");
        }
        
        // Encoder le mot de passe
        user.setMotDePasse(passwordEncoder.encode(user.getMotDePasse()));
        
        return userRepository.save(user);
    }
    
    @Transactional
    public User updateUser(Long id, User userDetails) {
        User user = userRepository.findById(id)
            .orElseThrow(() -> new RuntimeException("Utilisateur non trouvé"));
        
        user.setNom(userDetails.getNom());
        user.setPrenom(userDetails.getPrenom());
        user.setTaille(userDetails.getTaille());
        user.setPoids(userDetails.getPoids());
        user.setSexe(userDetails.getSexe());
        user.setObjectif(userDetails.getObjectif());
        user.setNiveauActivite(userDetails.getNiveauActivite());
        
        return userRepository.save(user);
    }
    
    @Transactional
    public void deleteUser(Long id) {
        if (!userRepository.existsById(id)) {
            throw new RuntimeException("Utilisateur non trouvé");
        }
        userRepository.deleteById(id);
    }
}
```

### 23. PlatService.java

```java
package com.project.api.service;

import com.project.api.entity.Plat;
import com.project.api.repository.PlatRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;

@Service
public class PlatService {
    
    private final PlatRepository platRepository;
    
    @Autowired
    public PlatService(PlatRepository platRepository) {
        this.platRepository = platRepository;
    }
    
    public List<Plat> getAllPlats() {
        return platRepository.findAll();
    }
    
    public Optional<Plat> getPlatById(Long id) {
        return platRepository.findById(id);
    }
    
    public List<Plat> getPlatsByCategorie(String categorie) {
        return platRepository.findByCategorie(categorie);
    }
    
    public List<Plat> getPlatsByMaxCalories(Integer maxCalories) {
        return platRepository.findByCaloriesLessThanEqual(maxCalories);
    }
    
    public List<Plat> getPlatsByMaxTempsPreparation(Integer maxTemps) {
        return platRepository.findByTempsPreparationLessThanEqual(maxTemps);
    }
    
    public Plat createPlat(Plat plat) {
        return platRepository.save(plat);
    }
    
    public Plat updatePlat(Long id, Plat platDetails) {
        Plat plat = platRepository.findById(id)
            .orElseThrow(() -> new RuntimeException("Plat non trouvé"));
        
        plat.setNom(platDetails.getNom());
        plat.setDescription(platDetails.getDescription());
        plat.setIngredients(platDetails.getIngredients());
        plat.setCalories(platDetails.getCalories());
        plat.setCategorie(platDetails.getCategorie());
        plat.setImageUrl(platDetails.getImageUrl());
        plat.setTempsPreparation(platDetails.getTempsPreparation());
        
        return platRepository.save(plat);
    }
    
    public void deletePlat(Long id) {
        if (!platRepository.existsById(id)) {
            throw new RuntimeException("Plat non trouvé");
        }
        platRepository.deleteById(id);
    }
}
```
---

## 🌐 PARTIE 5: CONTROLLERS

### 24. ProgrammeController.java

```java
package com.project.api.controller;

import java.time.LocalDateTime;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.project.api.dto.ErroroResponse;
import com.project.api.dto.MessageResponse;
import com.project.api.dto.StatistiquesResponse;
import com.project.api.dto.UserProgrammeRequest;
import com.project.api.entity.Programme;
import com.project.api.entity.UserProgramme;
import com.project.api.exception.ResourceNotFoundException;
import com.project.api.service.ProgrammeService;

import jakarta.validation.Valid;

@RestController
@RequestMapping("/api/programmes")
@CrossOrigin(origins = "*")
public class ProgrammeController {
    
    private final ProgrammeService programmeService;
    
    @Autowired
    public ProgrammeController(ProgrammeService programmeService) {
        this.programmeService = programmeService;
    }
    
    @GetMapping
    public ResponseEntity<?> getAllProgrammes() {
        try {
            List<Programme> programmes = programmeService.getAllProgrammes();
            return ResponseEntity.ok(programmes);
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(new MessageResponse(e.getMessage()));
        }
    }
    
    @GetMapping("/{id}")
    public ResponseEntity<?> getProgrammeById(@PathVariable Long id) {
        try {
            Programme programme = programmeService.getProgrammeById(id);
            return ResponseEntity.ok(programme);
        } catch (ResourceNotFoundException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                    .body(new ErroroResponse(
                            LocalDateTime.now(),
                            HttpStatus.NOT_FOUND.value(),
                            "Not Found",
                            e.getMessage(),
                            "/api/programmes/" + id
                    ));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(new ErroroResponse(
                            LocalDateTime.now(),
                            HttpStatus.INTERNAL_SERVER_ERROR.value(),
                            "Internal Server Error",
                            "Erreur lors de la récupération du programme: " + e.getMessage(),
                            "/api/programmes/" + id
                    ));
        }
    }
    
    @PostMapping("/assigner")
    public ResponseEntity<?> assignerProgramme(@Valid @RequestBody UserProgrammeRequest request) {
        try {
            Long userId = com.project.api.security.SecurityUtils.getCurrentUserId();
            UserProgramme userProgramme = programmeService.assignerProgramme(userId, request);
            return ResponseEntity.status(HttpStatus.CREATED).body(userProgramme);
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(new MessageResponse(e.getMessage()));
        }
    }
    
    @GetMapping("/actif")
    public ResponseEntity<?> getProgrammeActif() {
        try {
            Long userId = com.project.api.security.SecurityUtils.getCurrentUserId();
            UserProgramme userProgramme = programmeService.getProgrammeActif(userId);
            return ResponseEntity.ok(userProgramme);
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(new MessageResponse(e.getMessage()));
        }
    }
    
    @GetMapping("/historique")
    public ResponseEntity<?> getHistoriqueProgrammes() {
        try {
            Long userId = com.project.api.security.SecurityUtils.getCurrentUserId();
            List<UserProgramme> programmes = programmeService.getHistoriqueProgrammes(userId);
            return ResponseEntity.ok(programmes);
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(new MessageResponse(e.getMessage()));
        }
    }
    
    @GetMapping("/statistiques")
    public ResponseEntity<?> getStatistiques() {
        try {
            Long userId = com.project.api.security.SecurityUtils.getCurrentUserId();
            StatistiquesResponse stats = programmeService.getStatistiques(userId);
            return ResponseEntity.ok(stats);
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(new MessageResponse(e.getMessage()));
        }
    }
    
    @PutMapping("/terminer")
    public ResponseEntity<?> terminerProgramme() {
        try {
            Long userId = com.project.api.security.SecurityUtils.getCurrentUserId();
            programmeService.terminerProgramme(userId);
            return ResponseEntity.ok(new MessageResponse("Programme terminé avec succès"));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(new MessageResponse(e.getMessage()));
        }
    }
    
    @PutMapping("/pauser")
    public ResponseEntity<?> pauserProgramme() {
        try {
            Long userId = com.project.api.security.SecurityUtils.getCurrentUserId();
            programmeService.pauserProgramme(userId);
            return ResponseEntity.ok(new MessageResponse("Programme mis en pause"));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(new MessageResponse(e.getMessage()));
        }
    }
    
    @PutMapping("/reprendre")
    public ResponseEntity<?> reprendreProgramme() {
        try {
            Long userId = com.project.api.security.SecurityUtils.getCurrentUserId();
            programmeService.reprendreProgramme(userId);
            return ResponseEntity.ok(new MessageResponse("Programme repris"));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(new MessageResponse(e.getMessage()));
        }
    }
}
```