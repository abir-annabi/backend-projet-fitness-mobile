# 💬 DOCUMENTATION MESSAGERIE COMMUNAUTAIRE

## 🎯 **Vue d'ensemble**

Système de messagerie communautaire permettant aux utilisateurs de :
- ✅ Publier des messages publics ou anonymes
- ✅ Répondre aux messages d'autres utilisateurs
- ✅ Liker/Unliker des messages
- ✅ Modifier/Supprimer leurs propres messages
- ✅ Rechercher dans les messages
- ✅ Voir les messages triés par popularité ou date

---

## 🔧 **API ENDPOINTS**

### **1. Créer un Message**
```http
POST /api/messages
Authorization: Bearer {token}
Content-Type: application/json

{
  "contenu": "Voici mon expérience avec le programme...",
  "anonyme": false,
  "parentMessageId": null  // null pour message principal, ID pour réponse
}
```

**Réponse :**
```json
{
  "id": 1,
  "contenu": "Voici mon expérience avec le programme...",
  "anonyme": false,
  "dateCreation": "2026-01-04T14:30:00",
  "dateModification": null,
  "nomAuteur": "Dupont",
  "prenomAuteur": "Jean",
  "nomAnonyme": null,
  "likesCount": 0,
  "repliesCount": 0,
  "likedByCurrentUser": false,
  "parentMessageId": null,
  "isOwner": true,
  "isDeleted": false
}
```

### **2. Récupérer les Messages**
```http
GET /api/messages?page=0&size=20&sort=recent
Authorization: Bearer {token}
```

**Paramètres :**
- `page` : Numéro de page (défaut: 0)
- `size` : Nombre d'éléments par page (défaut: 20)
- `sort` : `recent` (récents) ou `liked` (plus likés)

### **3. Rechercher des Messages**
```http
GET /api/messages/search?keyword=programme&page=0&size=20
Authorization: Bearer {token}
```

### **4. Récupérer les Réponses**
```http
GET /api/messages/{messageId}/replies
Authorization: Bearer {token}
```

### **5. Liker/Unliker un Message**
```http
POST /api/messages/{messageId}/like
Authorization: Bearer {token}
```

### **6. Modifier un Message**
```http
PUT /api/messages/{messageId}
Authorization: Bearer {token}
Content-Type: application/json

{
  "contenu": "Contenu modifié..."
}
```

### **7. Supprimer un Message**
```http
DELETE /api/messages/{messageId}
Authorization: Bearer {token}
```

### **8. Mes Messages**
```http
GET /api/messages/my-messages?page=0&size=20
Authorization: Bearer {token}
```

---

## 📱 **IMPLÉMENTATION FRONTEND ANDROID**

### **1. Modèles de Données**

```kotlin
// MessageRequest.kt
data class MessageRequest(
    val contenu: String,
    val anonyme: Boolean = false,
    val parentMessageId: Long? = null
)

// MessageResponse.kt
data class MessageResponse(
    val id: Long,
    val contenu: String,
    val anonyme: Boolean,
    val dateCreation: String,
    val dateModification: String?,
    val nomAuteur: String?,
    val prenomAuteur: String?,
    val nomAnonyme: String?,
    val likesCount: Int,
    val repliesCount: Int,
    val likedByCurrentUser: Boolean,
    val parentMessageId: Long?,
    val replies: List<MessageResponse>?,
    val isOwner: Boolean,
    val isDeleted: Boolean
)

// PageResponse.kt
data class PageResponse<T>(
    val content: List<T>,
    val totalElements: Long,
    val totalPages: Int,
    val size: Int,
    val number: Int,
    val first: Boolean,
    val last: Boolean
)
```

### **2. Interface API**

```kotlin
// MessageApiService.kt
interface MessageApiService {
    
    @POST("messages")
    suspend fun creerMessage(@Body request: MessageRequest): MessageResponse
    
    @GET("messages")
    suspend fun getMessages(
        @Query("page") page: Int = 0,
        @Query("size") size: Int = 20,
        @Query("sort") sort: String = "recent"
    ): PageResponse<MessageResponse>
    
    @GET("messages/search")
    suspend fun searchMessages(
        @Query("keyword") keyword: String,
        @Query("page") page: Int = 0,
        @Query("size") size: Int = 20
    ): PageResponse<MessageResponse>
    
    @GET("messages/{messageId}/replies")
    suspend fun getReplies(@Path("messageId") messageId: Long): List<MessageResponse>
    
    @POST("messages/{messageId}/like")
    suspend fun toggleLike(@Path("messageId") messageId: Long): MessageResponse
    
    @PUT("messages/{messageId}")
    suspend fun modifierMessage(
        @Path("messageId") messageId: Long,
        @Body request: MessageRequest
    ): MessageResponse
    
    @DELETE("messages/{messageId}")
    suspend fun supprimerMessage(@Path("messageId") messageId: Long)
    
    @GET("messages/my-messages")
    suspend fun getMyMessages(
        @Query("page") page: Int = 0,
        @Query("size") size: Int = 20
    ): PageResponse<MessageResponse>
}
```

### **3. Repository**

```kotlin
// MessageRepository.kt
class MessageRepository(private val apiService: MessageApiService) {
    
    suspend fun creerMessage(contenu: String, anonyme: Boolean, parentId: Long? = null): MessageResponse {
        return apiService.creerMessage(MessageRequest(contenu, anonyme, parentId))
    }
    
    suspend fun getMessages(page: Int = 0, sort: String = "recent"): PageResponse<MessageResponse> {
        return apiService.getMessages(page = page, sort = sort)
    }
    
    suspend fun searchMessages(keyword: String, page: Int = 0): PageResponse<MessageResponse> {
        return apiService.searchMessages(keyword, page)
    }
    
    suspend fun getReplies(messageId: Long): List<MessageResponse> {
        return apiService.getReplies(messageId)
    }
    
    suspend fun toggleLike(messageId: Long): MessageResponse {
        return apiService.toggleLike(messageId)
    }
    
    suspend fun modifierMessage(messageId: Long, contenu: String): MessageResponse {
        return apiService.modifierMessage(messageId, MessageRequest(contenu))
    }
    
    suspend fun supprimerMessage(messageId: Long) {
        apiService.supprimerMessage(messageId)
    }
    
    suspend fun getMyMessages(page: Int = 0): PageResponse<MessageResponse> {
        return apiService.getMyMessages(page)
    }
}
```

### **4. ViewModel**

```kotlin
// MessageViewModel.kt
class MessageViewModel(private val repository: MessageRepository) : ViewModel() {
    
    private val _messages = MutableLiveData<List<MessageResponse>>()
    val messages: LiveData<List<MessageResponse>> = _messages
    
    private val _isLoading = MutableLiveData<Boolean>()
    val isLoading: LiveData<Boolean> = _isLoading
    
    private val _error = MutableLiveData<String>()
    val error: LiveData<String> = _error
    
    private var currentPage = 0
    private var isLastPage = false
    private var currentSort = "recent"
    
    fun loadMessages(sort: String = "recent", refresh: Boolean = false) {
        if (refresh) {
            currentPage = 0
            isLastPage = false
            currentSort = sort
        }
        
        if (isLastPage) return
        
        viewModelScope.launch {
            try {
                _isLoading.value = true
                val response = repository.getMessages(currentPage, currentSort)
                
                val currentMessages = if (refresh) emptyList() else _messages.value ?: emptyList()
                _messages.value = currentMessages + response.content
                
                currentPage++
                isLastPage = response.last
                
            } catch (e: Exception) {
                _error.value = "Erreur lors du chargement: ${e.message}"
                Log.e("MessageViewModel", "Erreur loadMessages", e)
            } finally {
                _isLoading.value = false
            }
        }
    }
    
    fun creerMessage(contenu: String, anonyme: Boolean, parentId: Long? = null) {
        viewModelScope.launch {
            try {
                _isLoading.value = true
                val newMessage = repository.creerMessage(contenu, anonyme, parentId)
                
                // Ajouter le nouveau message en haut de la liste
                val currentMessages = _messages.value?.toMutableList() ?: mutableListOf()
                if (parentId == null) { // Message principal
                    currentMessages.add(0, newMessage)
                    _messages.value = currentMessages
                }
                
            } catch (e: Exception) {
                _error.value = "Erreur lors de la création: ${e.message}"
                Log.e("MessageViewModel", "Erreur creerMessage", e)
            } finally {
                _isLoading.value = false
            }
        }
    }
    
    fun toggleLike(messageId: Long) {
        viewModelScope.launch {
            try {
                val updatedMessage = repository.toggleLike(messageId)
                
                // Mettre à jour le message dans la liste
                val currentMessages = _messages.value?.toMutableList() ?: return@launch
                val index = currentMessages.indexOfFirst { it.id == messageId }
                if (index != -1) {
                    currentMessages[index] = updatedMessage
                    _messages.value = currentMessages
                }
                
            } catch (e: Exception) {
                _error.value = "Erreur lors du like: ${e.message}"
                Log.e("MessageViewModel", "Erreur toggleLike", e)
            }
        }
    }
    
    fun searchMessages(keyword: String) {
        viewModelScope.launch {
            try {
                _isLoading.value = true
                val response = repository.searchMessages(keyword)
                _messages.value = response.content
                
            } catch (e: Exception) {
                _error.value = "Erreur lors de la recherche: ${e.message}"
                Log.e("MessageViewModel", "Erreur searchMessages", e)
            } finally {
                _isLoading.value = false
            }
        }
    }
    
    fun supprimerMessage(messageId: Long) {
        viewModelScope.launch {
            try {
                repository.supprimerMessage(messageId)
                
                // Supprimer le message de la liste
                val currentMessages = _messages.value?.toMutableList() ?: return@launch
                currentMessages.removeAll { it.id == messageId }
                _messages.value = currentMessages
                
            } catch (e: Exception) {
                _error.value = "Erreur lors de la suppression: ${e.message}"
                Log.e("MessageViewModel", "Erreur supprimerMessage", e)
            }
        }
    }
}
```

### **5. Adapter RecyclerView**

```kotlin
// MessageAdapter.kt
class MessageAdapter(
    private val onLikeClick: (MessageResponse) -> Unit,
    private val onReplyClick: (MessageResponse) -> Unit,
    private val onMenuClick: (MessageResponse) -> Unit
) : RecyclerView.Adapter<MessageAdapter.MessageViewHolder>() {
    
    private var messages = listOf<MessageResponse>()
    
    fun updateMessages(newMessages: List<MessageResponse>) {
        messages = newMessages
        notifyDataSetChanged()
    }
    
    override fun onCreateViewHolder(parent: ViewGroup, viewType: Int): MessageViewHolder {
        val binding = ItemMessageBinding.inflate(
            LayoutInflater.from(parent.context), parent, false
        )
        return MessageViewHolder(binding)
    }
    
    override fun onBindViewHolder(holder: MessageViewHolder, position: Int) {
        holder.bind(messages[position])
    }
    
    override fun getItemCount() = messages.size
    
    inner class MessageViewHolder(private val binding: ItemMessageBinding) : 
        RecyclerView.ViewHolder(binding.root) {
        
        fun bind(message: MessageResponse) {
            // Nom de l'auteur
            binding.textAuteur.text = if (message.anonyme) {
                message.nomAnonyme ?: "Utilisateur Anonyme"
            } else {
                "${message.prenomAuteur} ${message.nomAuteur}"
            }
            
            // Contenu du message
            binding.textContenu.text = message.contenu
            
            // Date
            binding.textDate.text = formatDate(message.dateCreation)
            
            // Statistiques
            binding.textLikes.text = "${message.likesCount}"
            binding.textReplies.text = "${message.repliesCount}"
            
            // État du like
            binding.buttonLike.setImageResource(
                if (message.likedByCurrentUser) R.drawable.ic_heart_filled 
                else R.drawable.ic_heart_outline
            )
            
            // Indicateur de modification
            binding.textModified.visibility = if (message.dateModification != null) {
                View.VISIBLE
            } else {
                View.GONE
            }
            
            // Menu (visible seulement pour ses propres messages)
            binding.buttonMenu.visibility = if (message.isOwner) {
                View.VISIBLE
            } else {
                View.GONE
            }
            
            // Listeners
            binding.buttonLike.setOnClickListener { onLikeClick(message) }
            binding.buttonReply.setOnClickListener { onReplyClick(message) }
            binding.buttonMenu.setOnClickListener { onMenuClick(message) }
        }
        
        private fun formatDate(dateString: String): String {
            // Formater la date selon vos besoins
            return try {
                val date = LocalDateTime.parse(dateString)
                val formatter = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm")
                date.format(formatter)
            } catch (e: Exception) {
                dateString
            }
        }
    }
}
```

### **6. Layout XML**

```xml
<!-- item_message.xml -->
<androidx.cardview.widget.CardView
    xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:layout_width="match_parent"
    android:layout_height="wrap_content"
    android:layout_margin="8dp"
    app:cardCornerRadius="8dp"
    app:cardElevation="2dp">
    
    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:orientation="vertical"
        android:padding="16dp">
        
        <!-- En-tête -->
        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="horizontal"
            android:gravity="center_vertical">
            
            <TextView
                android:id="@+id/textAuteur"
                android:layout_width="0dp"
                android:layout_height="wrap_content"
                android:layout_weight="1"
                android:textStyle="bold"
                android:textSize="14sp" />
            
            <TextView
                android:id="@+id/textDate"
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:textSize="12sp"
                android:textColor="@color/text_secondary" />
            
            <ImageButton
                android:id="@+id/buttonMenu"
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:background="?attr/selectableItemBackgroundBorderless"
                android:src="@drawable/ic_more_vert"
                android:layout_marginStart="8dp" />
        </LinearLayout>
        
        <!-- Contenu -->
        <TextView
            android:id="@+id/textContenu"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="8dp"
            android:textSize="16sp"
            android:lineSpacingExtra="2dp" />
        
        <!-- Indicateur de modification -->
        <TextView
            android:id="@+id/textModified"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:text="(modifié)"
            android:textSize="12sp"
            android:textStyle="italic"
            android:textColor="@color/text_secondary"
            android:layout_marginTop="4dp"
            android:visibility="gone" />
        
        <!-- Actions -->
        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="horizontal"
            android:layout_marginTop="12dp"
            android:gravity="center_vertical">
            
            <ImageButton
                android:id="@+id/buttonLike"
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:background="?attr/selectableItemBackgroundBorderless"
                android:src="@drawable/ic_heart_outline" />
            
            <TextView
                android:id="@+id/textLikes"
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:layout_marginStart="4dp"
                android:textSize="14sp" />
            
            <ImageButton
                android:id="@+id/buttonReply"
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:background="?attr/selectableItemBackgroundBorderless"
                android:src="@drawable/ic_reply"
                android:layout_marginStart="16dp" />
            
            <TextView
                android:id="@+id/textReplies"
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:layout_marginStart="4dp"
                android:textSize="14sp" />
            
        </LinearLayout>
        
    </LinearLayout>
    
</androidx.cardview.widget.CardView>
```

### **7. Activity/Fragment Principal**

```kotlin
// MessageActivity.kt
class MessageActivity : AppCompatActivity() {
    
    private lateinit var binding: ActivityMessageBinding
    private lateinit var viewModel: MessageViewModel
    private lateinit var adapter: MessageAdapter
    
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityMessageBinding.inflate(layoutInflater)
        setContentView(binding.root)
        
        setupRecyclerView()
        setupViewModel()
        setupUI()
        
        // Charger les messages initiaux
        viewModel.loadMessages(refresh = true)
    }
    
    private fun setupRecyclerView() {
        adapter = MessageAdapter(
            onLikeClick = { message -> viewModel.toggleLike(message.id) },
            onReplyClick = { message -> showReplyDialog(message) },
            onMenuClick = { message -> showMessageMenu(message) }
        )
        
        binding.recyclerViewMessages.adapter = adapter
        binding.recyclerViewMessages.layoutManager = LinearLayoutManager(this)
        
        // Pagination
        binding.recyclerViewMessages.addOnScrollListener(object : RecyclerView.OnScrollListener() {
            override fun onScrolled(recyclerView: RecyclerView, dx: Int, dy: Int) {
                super.onScrolled(recyclerView, dx, dy)
                
                val layoutManager = recyclerView.layoutManager as LinearLayoutManager
                val visibleItemCount = layoutManager.childCount
                val totalItemCount = layoutManager.itemCount
                val firstVisibleItemPosition = layoutManager.findFirstVisibleItemPosition()
                
                if ((visibleItemCount + firstVisibleItemPosition) >= totalItemCount
                    && firstVisibleItemPosition >= 0) {
                    viewModel.loadMessages() // Charger plus
                }
            }
        })
    }
    
    private fun setupViewModel() {
        viewModel.messages.observe(this) { messages ->
            adapter.updateMessages(messages)
        }
        
        viewModel.isLoading.observe(this) { isLoading ->
            binding.progressBar.visibility = if (isLoading) View.VISIBLE else View.GONE
        }
        
        viewModel.error.observe(this) { error ->
            if (error.isNotEmpty()) {
                Toast.makeText(this, error, Toast.LENGTH_LONG).show()
            }
        }
    }
    
    private fun setupUI() {
        // Bouton nouveau message
        binding.fabNewMessage.setOnClickListener {
            showNewMessageDialog()
        }
        
        // Tri des messages
        binding.chipRecent.setOnClickListener {
            viewModel.loadMessages("recent", refresh = true)
        }
        
        binding.chipPopular.setOnClickListener {
            viewModel.loadMessages("liked", refresh = true)
        }
        
        // Recherche
        binding.searchView.setOnQueryTextListener(object : SearchView.OnQueryTextListener {
            override fun onQueryTextSubmit(query: String?): Boolean {
                query?.let { viewModel.searchMessages(it) }
                return true
            }
            
            override fun onQueryTextChange(newText: String?): Boolean {
                return false
            }
        })
    }
    
    private fun showNewMessageDialog() {
        val dialogBinding = DialogNewMessageBinding.inflate(layoutInflater)
        
        AlertDialog.Builder(this)
            .setTitle("Nouveau message")
            .setView(dialogBinding.root)
            .setPositiveButton("Publier") { _, _ ->
                val contenu = dialogBinding.editTextMessage.text.toString()
                val anonyme = dialogBinding.checkBoxAnonymous.isChecked
                
                if (contenu.isNotBlank()) {
                    viewModel.creerMessage(contenu, anonyme)
                }
            }
            .setNegativeButton("Annuler", null)
            .show()
    }
    
    private fun showReplyDialog(parentMessage: MessageResponse) {
        val dialogBinding = DialogReplyBinding.inflate(layoutInflater)
        dialogBinding.textParentMessage.text = parentMessage.contenu
        
        AlertDialog.Builder(this)
            .setTitle("Répondre")
            .setView(dialogBinding.root)
            .setPositiveButton("Répondre") { _, _ ->
                val contenu = dialogBinding.editTextReply.text.toString()
                val anonyme = dialogBinding.checkBoxAnonymous.isChecked
                
                if (contenu.isNotBlank()) {
                    viewModel.creerMessage(contenu, anonyme, parentMessage.id)
                }
            }
            .setNegativeButton("Annuler", null)
            .show()
    }
    
    private fun showMessageMenu(message: MessageResponse) {
        val options = arrayOf("Modifier", "Supprimer")
        
        AlertDialog.Builder(this)
            .setTitle("Options")
            .setItems(options) { _, which ->
                when (which) {
                    0 -> showEditDialog(message)
                    1 -> confirmDelete(message)
                }
            }
            .show()
    }
    
    private fun showEditDialog(message: MessageResponse) {
        val dialogBinding = DialogEditMessageBinding.inflate(layoutInflater)
        dialogBinding.editTextMessage.setText(message.contenu)
        
        AlertDialog.Builder(this)
            .setTitle("Modifier le message")
            .setView(dialogBinding.root)
            .setPositiveButton("Modifier") { _, _ ->
                val nouveauContenu = dialogBinding.editTextMessage.text.toString()
                if (nouveauContenu.isNotBlank()) {
                    // Appeler l'API de modification
                    // viewModel.modifierMessage(message.id, nouveauContenu)
                }
            }
            .setNegativeButton("Annuler", null)
            .show()
    }
    
    private fun confirmDelete(message: MessageResponse) {
        AlertDialog.Builder(this)
            .setTitle("Supprimer le message")
            .setMessage("Êtes-vous sûr de vouloir supprimer ce message ?")
            .setPositiveButton("Supprimer") { _, _ ->
                viewModel.supprimerMessage(message.id)
            }
            .setNegativeButton("Annuler", null)
            .show()
    }
}
```

---

## 🎨 **FONCTIONNALITÉS CLÉS**

### **✅ Messages Anonymes**
- L'utilisateur peut choisir de publier anonymement
- Nom affiché : "Utilisateur123" (basé sur l'ID utilisateur)
- L'identité réelle reste cachée

### **✅ Système de Likes**
- Chaque utilisateur peut liker/unliker
- Compteur de likes en temps réel
- Tri par popularité disponible

### **✅ Réponses aux Messages**
- Système de réponses hiérarchiques
- Compteur de réponses
- Affichage des conversations

### **✅ Gestion des Messages**
- Modification de ses propres messages
- Suppression (soft delete)
- Historique des modifications

### **✅ Recherche et Tri**
- Recherche par mots-clés
- Tri par date ou popularité
- Pagination automatique

---

## 🚀 **PROCHAINES ÉTAPES**

1. **Créer les tables en base** (automatique avec JPA)
2. **Redémarrer le serveur backend**
3. **Implémenter le frontend Android** selon cette documentation
4. **Tester les fonctionnalités**
5. **Ajouter des améliorations** (notifications, modération, etc.)

**Le backend est prêt ! Vous pouvez maintenant implémenter le frontend selon cette documentation complète.** 🎉