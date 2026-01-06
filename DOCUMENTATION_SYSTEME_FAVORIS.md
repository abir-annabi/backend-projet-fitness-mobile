# 💖 SYSTÈME DE FAVORIS - DOCUMENTATION COMPLÈTE

## 🎯 **Vue d'ensemble**

Système complet de gestion des favoris permettant aux utilisateurs de :
- ✅ Ajouter/Retirer des programmes aux favoris
- ✅ Ajouter/Retirer des plats aux favoris
- ✅ Consulter leurs listes de favoris
- ✅ Vérifier le statut favori d'un élément
- ✅ Obtenir des statistiques de favoris

---

## 🔧 **API ENDPOINTS**

### **🏋️ FAVORIS PROGRAMMES**

#### **1. Ajouter/Retirer un Programme des Favoris**
```http
POST /api/favoris/programmes/{programmeId}
Authorization: Bearer {token}
```

**Réponse :**
```json
{
  "success": true,
  "message": "Programme ajouté aux favoris",
  "isFavorite": true,
  "totalFavorites": 15
}
```

#### **2. Vérifier le Statut Favori d'un Programme**
```http
GET /api/favoris/programmes/{programmeId}/status
Authorization: Bearer {token}
```

**Réponse :**
```json
{
  "isFavorite": true,
  "programmeId": 123
}
```

#### **3. Récupérer les Programmes Favoris (Paginé)**
```http
GET /api/favoris/programmes?page=0&size=20
Authorization: Bearer {token}
```

**Réponse :**
```json
{
  "content": [
    {
      "id": 1,
      "programmeId": 123,
      "nom": "Programme Perte de Poids",
      "description": "Programme intensif...",
      "dureeJours": 30,
      "objectif": "PERTE_POIDS",
      "imageUrl": "https://...",
      "dateAjout": "2026-01-06T10:30:00",
      "isFavorite": true
    }
  ],
  "totalElements": 5,
  "totalPages": 1,
  "size": 20,
  "number": 0
}
```

#### **4. Récupérer Tous les Programmes Favoris**
```http
GET /api/favoris/programmes/all
Authorization: Bearer {token}
```

### **🍽️ FAVORIS PLATS**

#### **1. Ajouter/Retirer un Plat des Favoris**
```http
POST /api/favoris/plats/{platId}
Authorization: Bearer {token}
```

**Réponse :**
```json
{
  "success": true,
  "message": "Plat ajouté aux favoris",
  "isFavorite": true,
  "totalFavorites": 8
}
```

#### **2. Vérifier le Statut Favori d'un Plat**
```http
GET /api/favoris/plats/{platId}/status
Authorization: Bearer {token}
```

**Réponse :**
```json
{
  "isFavorite": false,
  "platId": 456
}
```

#### **3. Récupérer les Plats Favoris (Paginé)**
```http
GET /api/favoris/plats?page=0&size=20
Authorization: Bearer {token}
```

**Réponse :**
```json
{
  "content": [
    {
      "id": 2,
      "platId": 456,
      "nom": "Salade César",
      "description": "Salade fraîche...",
      "calories": 350,
      "imageUrl": "https://...",
      "typePlat": "DEJEUNER",
      "dateAjout": "2026-01-06T12:15:00",
      "isFavorite": true
    }
  ],
  "totalElements": 3,
  "totalPages": 1,
  "size": 20,
  "number": 0
}
```

#### **4. Récupérer Tous les Plats Favoris**
```http
GET /api/favoris/plats/all
Authorization: Bearer {token}
```

### **📊 STATISTIQUES FAVORIS**

#### **Obtenir les Statistiques de Favoris**
```http
GET /api/favoris/stats
Authorization: Bearer {token}
```

**Réponse :**
```json
{
  "totalProgrammesFavoris": 5,
  "totalPlatsFavoris": 8,
  "totalFavoris": 13
}
```

---

## 📱 **IMPLÉMENTATION FRONTEND ANDROID**

### **1. Modèles de Données**

```kotlin
// FavoriResponse.kt
data class FavoriResponse(
    val success: Boolean,
    val message: String,
    val isFavorite: Boolean,
    val totalFavorites: Long? = null
)

// FavoriProgrammeResponse.kt
data class FavoriProgrammeResponse(
    val id: Long,
    val programmeId: Long,
    val nom: String,
    val description: String,
    val dureeJours: Int,
    val objectif: String,
    val imageUrl: String?,
    val dateAjout: String,
    val isFavorite: Boolean
)

// FavoriPlatResponse.kt
data class FavoriPlatResponse(
    val id: Long,
    val platId: Long,
    val nom: String,
    val description: String,
    val calories: Int,
    val imageUrl: String?,
    val typePlat: String,
    val dateAjout: String,
    val isFavorite: Boolean
)

// FavoriteStatusResponse.kt
data class FavoriteStatusResponse(
    val isFavorite: Boolean,
    val programmeId: Long? = null,
    val platId: Long? = null
)

// FavorisStatsResponse.kt
data class FavorisStatsResponse(
    val totalProgrammesFavoris: Long,
    val totalPlatsFavoris: Long,
    val totalFavoris: Long
)
```

### **2. Interface API**

```kotlin
// FavoriApiService.kt
interface FavoriApiService {
    
    // Programmes
    @POST("favoris/programmes/{programmeId}")
    suspend fun toggleFavoriProgramme(@Path("programmeId") programmeId: Long): FavoriResponse
    
    @GET("favoris/programmes/{programmeId}/status")
    suspend fun getProgrammeFavoriteStatus(@Path("programmeId") programmeId: Long): FavoriteStatusResponse
    
    @GET("favoris/programmes")
    suspend fun getFavorisProgrammes(
        @Query("page") page: Int = 0,
        @Query("size") size: Int = 20
    ): PageResponse<FavoriProgrammeResponse>
    
    @GET("favoris/programmes/all")
    suspend fun getAllFavorisProgrammes(): List<FavoriProgrammeResponse>
    
    // Plats
    @POST("favoris/plats/{platId}")
    suspend fun toggleFavoriPlat(@Path("platId") platId: Long): FavoriResponse
    
    @GET("favoris/plats/{platId}/status")
    suspend fun getPlatFavoriteStatus(@Path("platId") platId: Long): FavoriteStatusResponse
    
    @GET("favoris/plats")
    suspend fun getFavorisPlats(
        @Query("page") page: Int = 0,
        @Query("size") size: Int = 20
    ): PageResponse<FavoriPlatResponse>
    
    @GET("favoris/plats/all")
    suspend fun getAllFavorisPlats(): List<FavoriPlatResponse>
    
    // Statistiques
    @GET("favoris/stats")
    suspend fun getFavorisStats(): FavorisStatsResponse
}
```

### **3. Repository**

```kotlin
// FavoriRepository.kt
class FavoriRepository(private val apiService: FavoriApiService) {
    
    // Programmes
    suspend fun toggleFavoriProgramme(programmeId: Long): FavoriResponse {
        return apiService.toggleFavoriProgramme(programmeId)
    }
    
    suspend fun isProgrammeFavorite(programmeId: Long): Boolean {
        return try {
            val response = apiService.getProgrammeFavoriteStatus(programmeId)
            response.isFavorite
        } catch (e: Exception) {
            false
        }
    }
    
    suspend fun getFavorisProgrammes(page: Int = 0): PageResponse<FavoriProgrammeResponse> {
        return apiService.getFavorisProgrammes(page)
    }
    
    suspend fun getAllFavorisProgrammes(): List<FavoriProgrammeResponse> {
        return apiService.getAllFavorisProgrammes()
    }
    
    // Plats
    suspend fun toggleFavoriPlat(platId: Long): FavoriResponse {
        return apiService.toggleFavoriPlat(platId)
    }
    
    suspend fun isPlatFavorite(platId: Long): Boolean {
        return try {
            val response = apiService.getPlatFavoriteStatus(platId)
            response.isFavorite
        } catch (e: Exception) {
            false
        }
    }
    
    suspend fun getFavorisPlats(page: Int = 0): PageResponse<FavoriPlatResponse> {
        return apiService.getFavorisPlats(page)
    }
    
    suspend fun getAllFavorisPlats(): List<FavoriPlatResponse> {
        return apiService.getAllFavorisPlats()
    }
    
    // Statistiques
    suspend fun getFavorisStats(): FavorisStatsResponse {
        return apiService.getFavorisStats()
    }
}
```

### **4. ViewModel**

```kotlin
// FavoriViewModel.kt
class FavoriViewModel(private val repository: FavoriRepository) : ViewModel() {
    
    private val _favorisProgrammes = MutableLiveData<List<FavoriProgrammeResponse>>()
    val favorisProgrammes: LiveData<List<FavoriProgrammeResponse>> = _favorisProgrammes
    
    private val _favorisPlats = MutableLiveData<List<FavoriPlatResponse>>()
    val favorisPlats: LiveData<List<FavoriPlatResponse>> = _favorisPlats
    
    private val _favorisStats = MutableLiveData<FavorisStatsResponse>()
    val favorisStats: LiveData<FavorisStatsResponse> = _favorisStats
    
    private val _isLoading = MutableLiveData<Boolean>()
    val isLoading: LiveData<Boolean> = _isLoading
    
    private val _error = MutableLiveData<String>()
    val error: LiveData<String> = _error
    
    fun toggleFavoriProgramme(programmeId: Long) {
        viewModelScope.launch {
            try {
                _isLoading.value = true
                val response = repository.toggleFavoriProgramme(programmeId)
                
                if (response.success) {
                    // Recharger la liste des favoris
                    loadFavorisProgrammes()
                    loadFavorisStats()
                }
                
            } catch (e: Exception) {
                _error.value = "Erreur lors de la modification des favoris: ${e.message}"
                Log.e("FavoriViewModel", "Erreur toggleFavoriProgramme", e)
            } finally {
                _isLoading.value = false
            }
        }
    }
    
    fun toggleFavoriPlat(platId: Long) {
        viewModelScope.launch {
            try {
                _isLoading.value = true
                val response = repository.toggleFavoriPlat(platId)
                
                if (response.success) {
                    // Recharger la liste des favoris
                    loadFavorisPlats()
                    loadFavorisStats()
                }
                
            } catch (e: Exception) {
                _error.value = "Erreur lors de la modification des favoris: ${e.message}"
                Log.e("FavoriViewModel", "Erreur toggleFavoriPlat", e)
            } finally {
                _isLoading.value = false
            }
        }
    }
    
    fun loadFavorisProgrammes() {
        viewModelScope.launch {
            try {
                _isLoading.value = true
                val favoris = repository.getAllFavorisProgrammes()
                _favorisProgrammes.value = favoris
                
            } catch (e: Exception) {
                _error.value = "Erreur lors du chargement des programmes favoris: ${e.message}"
                Log.e("FavoriViewModel", "Erreur loadFavorisProgrammes", e)
            } finally {
                _isLoading.value = false
            }
        }
    }
    
    fun loadFavorisPlats() {
        viewModelScope.launch {
            try {
                _isLoading.value = true
                val favoris = repository.getAllFavorisPlats()
                _favorisPlats.value = favoris
                
            } catch (e: Exception) {
                _error.value = "Erreur lors du chargement des plats favoris: ${e.message}"
                Log.e("FavoriViewModel", "Erreur loadFavorisPlats", e)
            } finally {
                _isLoading.value = false
            }
        }
    }
    
    fun loadFavorisStats() {
        viewModelScope.launch {
            try {
                val stats = repository.getFavorisStats()
                _favorisStats.value = stats
                
            } catch (e: Exception) {
                _error.value = "Erreur lors du chargement des statistiques: ${e.message}"
                Log.e("FavoriViewModel", "Erreur loadFavorisStats", e)
            }
        }
    }
    
    suspend fun isProgrammeFavorite(programmeId: Long): Boolean {
        return try {
            repository.isProgrammeFavorite(programmeId)
        } catch (e: Exception) {
            Log.e("FavoriViewModel", "Erreur isProgrammeFavorite", e)
            false
        }
    }
    
    suspend fun isPlatFavorite(platId: Long): Boolean {
        return try {
            repository.isPlatFavorite(platId)
        } catch (e: Exception) {
            Log.e("FavoriViewModel", "Erreur isPlatFavorite", e)
            false
        }
    }
}
```

### **5. Utilisation dans les Fragments/Activities**

```kotlin
// Dans ProgrammeDetailFragment.kt
class ProgrammeDetailFragment : Fragment() {
    
    private lateinit var favoriViewModel: FavoriViewModel
    private var programmeId: Long = 0
    
    override fun onViewCreated(view: View, savedInstanceState: Bundle?) {
        super.onViewCreated(view, savedInstanceState)
        
        // Vérifier le statut favori au chargement
        checkFavoriteStatus()
        
        // Bouton favori
        binding.buttonFavorite.setOnClickListener {
            favoriViewModel.toggleFavoriProgramme(programmeId)
        }
    }
    
    private fun checkFavoriteStatus() {
        lifecycleScope.launch {
            val isFavorite = favoriViewModel.isProgrammeFavorite(programmeId)
            updateFavoriteButton(isFavorite)
        }
    }
    
    private fun updateFavoriteButton(isFavorite: Boolean) {
        binding.buttonFavorite.setImageResource(
            if (isFavorite) R.drawable.ic_heart_filled 
            else R.drawable.ic_heart_outline
        )
    }
}

// Dans FavorisFragment.kt
class FavorisFragment : Fragment() {
    
    private lateinit var favoriViewModel: FavoriViewModel
    private lateinit var programmesAdapter: FavorisProgrammesAdapter
    private lateinit var platsAdapter: FavorisPlatsAdapter
    
    override fun onViewCreated(view: View, savedInstanceState: Bundle?) {
        super.onViewCreated(view, savedInstanceState)
        
        setupRecyclerViews()
        observeViewModel()
        
        // Charger les données
        favoriViewModel.loadFavorisProgrammes()
        favoriViewModel.loadFavorisPlats()
        favoriViewModel.loadFavorisStats()
    }
    
    private fun observeViewModel() {
        favoriViewModel.favorisProgrammes.observe(viewLifecycleOwner) { programmes ->
            programmesAdapter.updateList(programmes)
        }
        
        favoriViewModel.favorisPlats.observe(viewLifecycleOwner) { plats ->
            platsAdapter.updateList(plats)
        }
        
        favoriViewModel.favorisStats.observe(viewLifecycleOwner) { stats ->
            binding.textTotalProgrammes.text = "${stats.totalProgrammesFavoris}"
            binding.textTotalPlats.text = "${stats.totalPlatsFavoris}"
            binding.textTotalFavoris.text = "${stats.totalFavoris}"
        }
    }
}
```

---

## 🎨 **FONCTIONNALITÉS CLÉS**

### **✅ Gestion Intelligente des Favoris**
- Toggle automatique (ajouter/retirer en un clic)
- Vérification du statut en temps réel
- Compteurs de favoris par élément

### **✅ Listes de Favoris**
- Pagination pour de meilleures performances
- Tri par date d'ajout (plus récents en premier)
- Données complètes des programmes et plats

### **✅ Statistiques**
- Nombre total de programmes favoris
- Nombre total de plats favoris
- Statistiques globales

### **✅ Sécurité**
- Authentification JWT requise
- Isolation des données par utilisateur
- Contraintes d'unicité en base

---

## 🧪 **TESTS DES ENDPOINTS**

### **Test avec cURL**

```bash
# Ajouter un programme aux favoris
curl -X POST http://localhost:8100/api/favoris/programmes/1 \
  -H "Authorization: Bearer YOUR_TOKEN"

# Vérifier le statut favori
curl -X GET http://localhost:8100/api/favoris/programmes/1/status \
  -H "Authorization: Bearer YOUR_TOKEN"

# Récupérer les favoris
curl -X GET http://localhost:8100/api/favoris/programmes \
  -H "Authorization: Bearer YOUR_TOKEN"

# Statistiques
curl -X GET http://localhost:8100/api/favoris/stats \
  -H "Authorization: Bearer YOUR_TOKEN"
```

---

## 🚀 **PROCHAINES ÉTAPES**

1. **Compiler et redémarrer le serveur**
2. **Tester les endpoints avec Postman/cURL**
3. **Implémenter le frontend Android** selon cette documentation
4. **Ajouter des icônes de favoris dans l'interface**
5. **Créer une page dédiée aux favoris**

**Le système de favoris est maintenant prêt à être utilisé !** 💖