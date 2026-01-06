# 📝 DOCUMENTATION INSCRIPTION BACKEND

## 🎯 **Endpoint d'Inscription**

```http
POST /api/auth/inscription
Content-Type: application/json
```

---

## 📋 **Format de Données Attendu (Request)**

### **Champs Obligatoires** ✅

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

### **Champs Optionnels** ⚪

```json
{
  "taille": 1.75,
  "poids": 70.5,
  "sexe": "HOMME",
  "objectif": "PERTE_POIDS",
  "niveauActivite": "MODERE"
}
```

---

## 🔍 **Détails des Champs**

### **1. Champs Obligatoires**

| Champ | Type | Validation | Exemple | Description |
|-------|------|------------|---------|-------------|
| `nom` | `String` | ❌ Non vide | `"Dupont"` | Nom de famille |
| `prenom` | `String` | ❌ Non vide | `"Jean"` | Prénom |
| `numTel` | `String` | ❌ Non vide, Unique | `"0123456789"` | Numéro de téléphone |
| `adresseEmail` | `String` | ❌ Non vide, Email valide, Unique | `"jean.dupont@email.com"` | Adresse email |
| `motDePasse` | `String` | ❌ Non vide | `"motdepasse123"` | Mot de passe |
| `dateNaissance` | `LocalDate` | ❌ Date passée | `"1990-05-15"` | Date de naissance (format ISO) |

### **2. Champs Optionnels**

| Champ | Type | Valeurs Possibles | Exemple | Description |
|-------|------|-------------------|---------|-------------|
| `taille` | `Double` | > 0 (en mètres) | `1.75` | Taille en mètres |
| `poids` | `Double` | > 0 (en kg) | `70.5` | Poids en kilogrammes |
| `sexe` | `String` | `"HOMME"`, `"FEMME"` | `"HOMME"` | Sexe de l'utilisateur |
| `objectif` | `String` | `"PERTE_POIDS"`, `"PRISE_MASSE"`, `"MAINTIEN"` | `"PERTE_POIDS"` | Objectif fitness |
| `niveauActivite` | `String` | `"SEDENTAIRE"`, `"LEGER"`, `"MODERE"`, `"INTENSE"`, `"TRES_INTENSE"` | `"MODERE"` | Niveau d'activité physique |

---

## 📤 **Exemple de Requête Complète**

```json
{
  "nom": "Dupont",
  "prenom": "Jean",
  "numTel": "0123456789",
  "adresseEmail": "jean.dupont@email.com",
  "motDePasse": "motdepasse123",
  "dateNaissance": "1990-05-15",
  "taille": 1.75,
  "poids": 70.5,
  "sexe": "HOMME",
  "objectif": "PERTE_POIDS",
  "niveauActivite": "MODERE"
}
```

## 📤 **Exemple de Requête Minimale**

```json
{
  "nom": "Dupont",
  "prenom": "Jean",
  "numTel": "0123456789",
  "adresseEmail": "jean.dupont@email.com",
  "motDePasse": "motdepasse123",
  "dateNaissance": "1990-05-15"
}
```

---

## 📥 **Format de Réponse (Response)**

### **✅ Succès (HTTP 201 Created)**

```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "type": "Bearer",
  "userId": 123,
  "nom": "Dupont",
  "prenom": "Jean",
  "adresseEmail": "jean.dupont@email.com"
}
```

### **❌ Erreur de Validation (HTTP 400 Bad Request)**

```json
{
  "message": "Le nom est obligatoire, L'adresse email doit être valide"
}
```

### **❌ Erreur d'Unicité (HTTP 400 Bad Request)**

```json
{
  "message": "Cette adresse email est déjà utilisée"
}
```

---

## 🔧 **Implémentation Frontend Android**

### **1. Modèle de Données**

```kotlin
// InscriptionRequest.kt
data class InscriptionRequest(
    val nom: String,
    val prenom: String,
    val numTel: String,
    val adresseEmail: String,
    val motDePasse: String,
    val dateNaissance: String, // Format: "YYYY-MM-DD"
    val taille: Double? = null,
    val poids: Double? = null,
    val sexe: String? = null,
    val objectif: String? = null,
    val niveauActivite: String? = null
)

// AuthenticationResponse.kt
data class AuthenticationResponse(
    val token: String,
    val type: String,
    val userId: Long,
    val nom: String,
    val prenom: String,
    val adresseEmail: String
)

// MessageResponse.kt (pour les erreurs)
data class MessageResponse(
    val message: String
)
```

### **2. Interface API**

```kotlin
// AuthApiService.kt
interface AuthApiService {
    
    @POST("auth/inscription")
    suspend fun inscription(@Body request: InscriptionRequest): AuthenticationResponse
    
    @POST("auth/authentification")
    suspend fun authentification(@Body request: AuthenticationRequest): AuthenticationResponse
}
```

### **3. Exemple d'Utilisation**

```kotlin
// InscriptionRepository.kt
class InscriptionRepository(private val apiService: AuthApiService) {
    
    suspend fun inscrireUtilisateur(
        nom: String,
        prenom: String,
        numTel: String,
        email: String,
        motDePasse: String,
        dateNaissance: LocalDate,
        taille: Double? = null,
        poids: Double? = null,
        sexe: String? = null,
        objectif: String? = null,
        niveauActivite: String? = null
    ): AuthenticationResponse {
        
        val request = InscriptionRequest(
            nom = nom,
            prenom = prenom,
            numTel = numTel,
            adresseEmail = email,
            motDePasse = motDePasse,
            dateNaissance = dateNaissance.toString(), // Conversion en "YYYY-MM-DD"
            taille = taille,
            poids = poids,
            sexe = sexe,
            objectif = objectif,
            niveauActivite = niveauActivite
        )
        
        return apiService.inscription(request)
    }
}
```

### **4. ViewModel**

```kotlin
// InscriptionViewModel.kt
class InscriptionViewModel(private val repository: InscriptionRepository) : ViewModel() {
    
    private val _inscriptionResult = MutableLiveData<Result<AuthenticationResponse>>()
    val inscriptionResult: LiveData<Result<AuthenticationResponse>> = _inscriptionResult
    
    private val _isLoading = MutableLiveData<Boolean>()
    val isLoading: LiveData<Boolean> = _isLoading
    
    fun inscrireUtilisateur(
        nom: String,
        prenom: String,
        numTel: String,
        email: String,
        motDePasse: String,
        dateNaissance: LocalDate,
        taille: Double? = null,
        poids: Double? = null,
        sexe: String? = null,
        objectif: String? = null,
        niveauActivite: String? = null
    ) {
        viewModelScope.launch {
            try {
                _isLoading.value = true
                
                val response = repository.inscrireUtilisateur(
                    nom, prenom, numTel, email, motDePasse, dateNaissance,
                    taille, poids, sexe, objectif, niveauActivite
                )
                
                _inscriptionResult.value = Result.success(response)
                
            } catch (e: Exception) {
                _inscriptionResult.value = Result.failure(e)
                Log.e("InscriptionViewModel", "Erreur inscription", e)
            } finally {
                _isLoading.value = false
            }
        }
    }
}
```

---

## 🎨 **Valeurs Prédéfinies pour les Champs Optionnels**

### **Sexe**
```kotlin
enum class Sexe(val value: String, val displayName: String) {
    HOMME("HOMME", "Homme"),
    FEMME("FEMME", "Femme")
}
```

### **Objectif**
```kotlin
enum class Objectif(val value: String, val displayName: String) {
    PERTE_POIDS("PERTE_POIDS", "Perte de poids"),
    PRISE_MASSE("PRISE_MASSE", "Prise de masse"),
    MAINTIEN("MAINTIEN", "Maintien du poids")
}
```

### **Niveau d'Activité**
```kotlin
enum class NiveauActivite(val value: String, val displayName: String) {
    SEDENTAIRE("SEDENTAIRE", "Sédentaire"),
    LEGER("LEGER", "Activité légère"),
    MODERE("MODERE", "Activité modérée"),
    INTENSE("INTENSE", "Activité intense"),
    TRES_INTENSE("TRES_INTENSE", "Très intense")
}
```

---

## ⚠️ **Points Importants**

### **1. Format de Date**
- ✅ **Correct** : `"1990-05-15"` (ISO 8601)
- ❌ **Incorrect** : `"15/05/1990"`, `"05-15-1990"`

### **2. Validation Email**
- Le backend valide automatiquement le format email
- L'email doit être unique dans la base de données

### **3. Validation Téléphone**
- Le numéro de téléphone doit être unique
- Aucun format spécifique imposé côté backend

### **4. Gestion des Erreurs**
- HTTP 400 : Erreur de validation ou données dupliquées
- HTTP 201 : Inscription réussie avec token JWT

### **5. Token JWT**
- Le token retourné doit être stocké pour les futures requêtes
- Format : `"Bearer {token}"` dans l'header `Authorization`

---

## 🧪 **Test avec cURL**

```bash
curl -X POST http://localhost:8100/api/auth/inscription \
  -H "Content-Type: application/json" \
  -d '{
    "nom": "Dupont",
    "prenom": "Jean",
    "numTel": "0123456789",
    "adresseEmail": "jean.dupont@email.com",
    "motDePasse": "motdepasse123",
    "dateNaissance": "1990-05-15",
    "taille": 1.75,
    "poids": 70.5,
    "sexe": "HOMME",
    "objectif": "PERTE_POIDS",
    "niveauActivite": "MODERE"
  }'
```

**Le backend est prêt à recevoir les inscriptions selon ce format !** 🚀