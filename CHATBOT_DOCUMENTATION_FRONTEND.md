# 🤖 Documentation ChatBot - Frontend

## ⚠️ SÉCURITÉ IMPORTANTE

**VOTRE CLÉ API A ÉTÉ COMPROMISE!**

La clé que vous avez partagée doit être **IMMÉDIATEMENT RÉVOQUÉE**:
1. Allez sur: https://platform.openai.com/api-keys
2. Révoquez la clé: `sk-proj-fsfOvYF1aOgJJLHR92oc...`
3. Créez une nouvelle clé
4. Ne la partagez JAMAIS publiquement

## 📋 Vue d'ensemble

Le chatbot utilise l'API OpenAI (GPT-3.5-turbo) pour fournir un assistant virtuel spécialisé en:
- Santé et nutrition
- Programmes de fitness
- Conseils sur l'exercice physique
- Bien-être général

## 🏗️ Architecture

### Backend
- **Entités:** `Conversation`, `Message`
- **Service:** `ChatBotService` (intégration OpenAI)
- **Controller:** `ChatBotController`
- **Base de données:** PostgreSQL (historique des conversations)

### Fonctionnalités
- ✅ Conversations multiples par utilisateur
- ✅ Historique persistant
- ✅ Contexte conversationnel
- ✅ Réponses personnalisées
- ✅ Suppression de conversations

## 🔌 Endpoints API

### 1. Envoyer un Message

**POST** `/api/chatbot/message/{userId}`

**Headers:**
```
Authorization: Bearer {token}
Content-Type: application/json
```

**Body:**
```json
{
  "conversationId": null,  // null pour nouvelle conversation, ou ID existant
  "message": "Bonjour, j'ai besoin de conseils nutritionnels"
}
```

**Response (200 OK):**
```json
{
  "conversationId": 1,
  "userMessage": "Bonjour, j'ai besoin de conseils nutritionnels",
  "assistantMessage": "Bonjour! Je serais ravi de vous aider avec vos questions nutritionnelles...",
  "timestamp": "2025-11-29T12:30:00"
}
```

---

### 2. Liste des Conversations

**GET** `/api/chatbot/conversations/{userId}`

**Headers:**
```
Authorization: Bearer {token}
```

**Response (200 OK):**
```json
[
  {
    "id": 1,
    "titre": "Conseils nutritionnels",
    "dateCreation": "2025-11-29T10:00:00",
    "derniereActivite": "2025-11-29T12:30:00",
    "messages": [
      {
        "id": 1,
        "role": "user",
        "contenu": "Bonjour, j'ai besoin de conseils nutritionnels",
        "timestamp": "2025-11-29T10:00:00"
      },
      {
        "id": 2,
        "role": "assistant",
        "contenu": "Bonjour! Je serais ravi de vous aider...",
        "timestamp": "2025-11-29T10:00:05"
      }
    ]
  }
]
```

---

### 3. Détails d'une Conversation

**GET** `/api/chatbot/conversation/{conversationId}`

**Headers:**
```
Authorization: Bearer {token}
```

**Response (200 OK):**
```json
{
  "id": 1,
  "titre": "Conseils nutritionnels",
  "dateCreation": "2025-11-29T10:00:00",
  "derniereActivite": "2025-11-29T12:30:00",
  "messages": [...]
}
```

---

### 4. Supprimer une Conversation

**DELETE** `/api/chatbot/conversation/{conversationId}`

**Headers:**
```
Authorization: Bearer {token}
```

**Response (200 OK):**
```json
{
  "message": "Conversation supprimée avec succès"
}
```

---

## 📱 Implémentation Frontend (Android/Kotlin)

### 1. Models

```kotlin
// Message.kt
data class Message(
    val id: Long,
    val role: String,  // "user" ou "assistant"
    val contenu: String,
    val timestamp: String
)

// Conversation.kt
data class Conversation(
    val id: Long,
    val titre: String,
    val dateCreation: String,
    val derniereActivite: String,
    val messages: List<Message>
)

// ChatRequest.kt
data class ChatRequest(
    val conversationId: Long?,  // null pour nouvelle conversation
    val message: String
)

// ChatResponse.kt
data class ChatResponse(
    val conversationId: Long,
    val userMessage: String,
    val assistantMessage: String,
    val timestamp: String
)
```

### 2. API Service

```kotlin
interface ChatBotApi {
    @POST("api/chatbot/message/{userId}")
    suspend fun sendMessage(
        @Path("userId") userId: Long,
        @Body request: ChatRequest
    ): ChatResponse
    
    @GET("api/chatbot/conversations/{userId}")
    suspend fun getConversations(
        @Path("userId") userId: Long
    ): List<Conversation>
    
    @GET("api/chatbot/conversation/{conversationId}")
    suspend fun getConversation(
        @Path("conversationId") conversationId: Long
    ): Conversation
    
    @DELETE("api/chatbot/conversation/{conversationId}")
    suspend fun deleteConversation(
        @Path("conversationId") conversationId: Long
    ): MessageResponse
}
```

### 3. Repository

```kotlin
class ChatBotRepository(private val api: ChatBotApi) {
    
    suspend fun sendMessage(userId: Long, conversationId: Long?, message: String): ChatResponse {
        val request = ChatRequest(conversationId, message)
        return api.sendMessage(userId, request)
    }
    
    suspend fun getConversations(userId: Long): List<Conversation> {
        return api.getConversations(userId)
    }
    
    suspend fun getConversation(conversationId: Long): Conversation {
        return api.getConversation(conversationId)
    }
    
    suspend fun deleteConversation(conversationId: Long) {
        api.deleteConversation(conversationId)
    }
}
```

### 4. ViewModel

```kotlin
class ChatBotViewModel(
    private val repository: ChatBotRepository,
    private val userId: Long
) : ViewModel() {
    
    private val _messages = MutableLiveData<List<Message>>()
    val messages: LiveData<List<Message>> = _messages
    
    private val _isLoading = MutableLiveData<Boolean>()
    val isLoading: LiveData<Boolean> = _isLoading
    
    private val _error = MutableLiveData<String?>()
    val error: LiveData<String?> = _error
    
    private var currentConversationId: Long? = null
    
    fun sendMessage(message: String) {
        viewModelScope.launch {
            try {
                _isLoading.value = true
                _error.value = null
                
                // Ajouter le message de l'utilisateur immédiatement
                val userMsg = Message(0, "user", message, LocalDateTime.now().toString())
                _messages.value = _messages.value.orEmpty() + userMsg
                
                // Envoyer au backend
                val response = repository.sendMessage(userId, currentConversationId, message)
                
                // Mettre à jour l'ID de conversation
                currentConversationId = response.conversationId
                
                // Ajouter la réponse de l'assistant
                val assistantMsg = Message(
                    0,
                    "assistant",
                    response.assistantMessage,
                    response.timestamp
                )
                _messages.value = _messages.value.orEmpty() + assistantMsg
                
            } catch (e: Exception) {
                _error.value = "Erreur: ${e.message}"
            } finally {
                _isLoading.value = false
            }
        }
    }
    
    fun loadConversation(conversationId: Long) {
        viewModelScope.launch {
            try {
                _isLoading.value = true
                val conversation = repository.getConversation(conversationId)
                currentConversationId = conversationId
                _messages.value = conversation.messages
            } catch (e: Exception) {
                _error.value = "Erreur: ${e.message}"
            } finally {
                _isLoading.value = false
            }
        }
    }
    
    fun newConversation() {
        currentConversationId = null
        _messages.value = emptyList()
    }
}
```

### 5. UI Activity/Fragment

```kotlin
class ChatBotActivity : AppCompatActivity() {
    
    private lateinit var binding: ActivityChatBotBinding
    private lateinit var viewModel: ChatBotViewModel
    private lateinit var adapter: MessagesAdapter
    
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityChatBotBinding.inflate(layoutInflater)
        setContentView(binding.root)
        
        setupViewModel()
        setupRecyclerView()
        setupListeners()
        observeViewModel()
    }
    
    private fun setupViewModel() {
        val userId = getUserId() // Récupérer depuis SharedPreferences
        viewModel = ViewModelProvider(
            this,
            ChatBotViewModelFactory(repository, userId)
        )[ChatBotViewModel::class.java]
    }
    
    private fun setupRecyclerView() {
        adapter = MessagesAdapter()
        binding.recyclerViewMessages.apply {
            layoutManager = LinearLayoutManager(this@ChatBotActivity)
            adapter = this@ChatBotActivity.adapter
        }
    }
    
    private fun setupListeners() {
        binding.buttonSend.setOnClickListener {
            val message = binding.editTextMessage.text.toString().trim()
            if (message.isNotEmpty()) {
                viewModel.sendMessage(message)
                binding.editTextMessage.text.clear()
            }
        }
        
        binding.buttonNewConversation.setOnClickListener {
            viewModel.newConversation()
        }
    }
    
    private fun observeViewModel() {
        viewModel.messages.observe(this) { messages ->
            adapter.submitList(messages)
            binding.recyclerViewMessages.scrollToPosition(messages.size - 1)
        }
        
        viewModel.isLoading.observe(this) { isLoading ->
            binding.progressBar.visibility = if (isLoading) View.VISIBLE else View.GONE
            binding.buttonSend.isEnabled = !isLoading
        }
        
        viewModel.error.observe(this) { error ->
            error?.let {
                Toast.makeText(this, it, Toast.LENGTH_LONG).show()
            }
        }
    }
}
```

### 6. Adapter pour RecyclerView

```kotlin
class MessagesAdapter : ListAdapter<Message, MessagesAdapter.MessageViewHolder>(MessageDiffCallback()) {
    
    override fun onCreateViewHolder(parent: ViewGroup, viewType: Int): MessageViewHolder {
        val inflater = LayoutInflater.from(parent.context)
        val binding = if (viewType == VIEW_TYPE_USER) {
            ItemMessageUserBinding.inflate(inflater, parent, false)
        } else {
            ItemMessageAssistantBinding.inflate(inflater, parent, false)
        }
        return MessageViewHolder(binding)
    }
    
    override fun onBindViewHolder(holder: MessageViewHolder, position: Int) {
        holder.bind(getItem(position))
    }
    
    override fun getItemViewType(position: Int): Int {
        return if (getItem(position).role == "user") VIEW_TYPE_USER else VIEW_TYPE_ASSISTANT
    }
    
    class MessageViewHolder(private val binding: ViewBinding) : RecyclerView.ViewHolder(binding.root) {
        fun bind(message: Message) {
            when (binding) {
                is ItemMessageUserBinding -> {
                    binding.textViewMessage.text = message.contenu
                    binding.textViewTime.text = formatTime(message.timestamp)
                }
                is ItemMessageAssistantBinding -> {
                    binding.textViewMessage.text = message.contenu
                    binding.textViewTime.text = formatTime(message.timestamp)
                }
            }
        }
        
        private fun formatTime(timestamp: String): String {
            // Formater le timestamp
            return try {
                val dateTime = LocalDateTime.parse(timestamp)
                dateTime.format(DateTimeFormatter.ofPattern("HH:mm"))
            } catch (e: Exception) {
                ""
            }
        }
    }
    
    companion object {
        private const val VIEW_TYPE_USER = 1
        private const val VIEW_TYPE_ASSISTANT = 2
    }
}

class MessageDiffCallback : DiffUtil.ItemCallback<Message>() {
    override fun areItemsTheSame(oldItem: Message, newItem: Message) = oldItem.id == newItem.id
    override fun areContentsTheSame(oldItem: Message, newItem: Message) = oldItem == newItem
}
```

---

## 🎨 Layout XML

### activity_chat_bot.xml

```xml
<?xml version="1.0" encoding="utf-8"?>
<androidx.constraintlayout.widget.ConstraintLayout
    xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:layout_width="match_parent"
    android:layout_height="match_parent">
    
    <androidx.recyclerview.widget.RecyclerView
        android:id="@+id/recyclerViewMessages"
        android:layout_width="0dp"
        android:layout_height="0dp"
        android:padding="16dp"
        app:layout_constraintTop_toTopOf="parent"
        app:layout_constraintBottom_toTopOf="@id/layoutInput"
        app:layout_constraintStart_toStartOf="parent"
        app:layout_constraintEnd_toEndOf="parent" />
    
    <ProgressBar
        android:id="@+id/progressBar"
        android:layout_width="wrap_content"
        android:layout_height="wrap_content"
        android:visibility="gone"
        app:layout_constraintTop_toTopOf="parent"
        app:layout_constraintBottom_toBottomOf="parent"
        app:layout_constraintStart_toStartOf="parent"
        app:layout_constraintEnd_toEndOf="parent" />
    
    <LinearLayout
        android:id="@+id/layoutInput"
        android:layout_width="0dp"
        android:layout_height="wrap_content"
        android:orientation="horizontal"
        android:padding="8dp"
        android:background="@color/white"
        android:elevation="4dp"
        app:layout_constraintBottom_toBottomOf="parent"
        app:layout_constraintStart_toStartOf="parent"
        app:layout_constraintEnd_toEndOf="parent">
        
        <EditText
            android:id="@+id/editTextMessage"
            android:layout_width="0dp"
            android:layout_height="wrap_content"
            android:layout_weight="1"
            android:hint="Tapez votre message..."
            android:padding="12dp"
            android:background="@drawable/bg_message_input"
            android:maxLines="4" />
        
        <ImageButton
            android:id="@+id/buttonSend"
            android:layout_width="48dp"
            android:layout_height="48dp"
            android:layout_marginStart="8dp"
            android:src="@drawable/ic_send"
            android:background="?attr/selectableItemBackgroundBorderless"
            android:contentDescription="Envoyer" />
    </LinearLayout>
    
</androidx.constraintlayout.widget.ConstraintLayout>
```

### item_message_user.xml

```xml
<?xml version="1.0" encoding="utf-8"?>
<androidx.constraintlayout.widget.ConstraintLayout
    xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:layout_width="match_parent"
    android:layout_height="wrap_content"
    android:padding="8dp">
    
    <TextView
        android:id="@+id/textViewMessage"
        android:layout_width="0dp"
        android:layout_height="wrap_content"
        android:layout_marginStart="64dp"
        android:background="@drawable/bg_message_user"
        android:padding="12dp"
        android:textColor="@color/white"
        app:layout_constraintEnd_toEndOf="parent"
        app:layout_constraintTop_toTopOf="parent" />
    
    <TextView
        android:id="@+id/textViewTime"
        android:layout_width="wrap_content"
        android:layout_height="wrap_content"
        android:layout_marginTop="4dp"
        android:textSize="12sp"
        android:textColor="@color/gray"
        app:layout_constraintEnd_toEndOf="@id/textViewMessage"
        app:layout_constraintTop_toBottomOf="@id/textViewMessage" />
    
</androidx.constraintlayout.widget.ConstraintLayout>
```

### item_message_assistant.xml

```xml
<?xml version="1.0" encoding="utf-8"?>
<androidx.constraintlayout.widget.ConstraintLayout
    xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:layout_width="match_parent"
    android:layout_height="wrap_content"
    android:padding="8dp">
    
    <TextView
        android:id="@+id/textViewMessage"
        android:layout_width="0dp"
        android:layout_height="wrap_content"
        android:layout_marginEnd="64dp"
        android:background="@drawable/bg_message_assistant"
        android:padding="12dp"
        android:textColor="@color/black"
        app:layout_constraintStart_toStartOf="parent"
        app:layout_constraintTop_toTopOf="parent" />
    
    <TextView
        android:id="@+id/textViewTime"
        android:layout_width="wrap_content"
        android:layout_height="wrap_content"
        android:layout_marginTop="4dp"
        android:textSize="12sp"
        android:textColor="@color/gray"
        app:layout_constraintStart_toStartOf="@id/textViewMessage"
        app:layout_constraintTop_toBottomOf="@id/textViewMessage" />
    
</androidx.constraintlayout.widget.ConstraintLayout>
```

---

## 🎯 Fonctionnalités Recommandées

### 1. Indicateur de Frappe
Afficher "L'assistant est en train d'écrire..." pendant l'attente de la réponse.

### 2. Suggestions de Questions
Proposer des questions fréquentes:
- "Quels sont les meilleurs aliments pour perdre du poids?"
- "Comment créer un programme d'exercices?"
- "Conseils pour rester motivé"

### 3. Historique des Conversations
Afficher la liste des conversations précédentes avec possibilité de les reprendre.

### 4. Mode Hors Ligne
Afficher un message si pas de connexion internet.

### 5. Copier/Partager
Permettre de copier ou partager les réponses de l'assistant.

---

## 🔒 Sécurité

### Configuration Backend

**IMPORTANT:** La clé API OpenAI doit être stockée côté backend uniquement!

1. **Créez une nouvelle clé** sur https://platform.openai.com/api-keys
2. **Stockez-la de manière sécurisée:**

```bash
# Linux/Mac
export OPENAI_API_KEY="votre-nouvelle-cle"

# Windows
set OPENAI_API_KEY=votre-nouvelle-cle
```

3. **Ou dans application.properties:**
```properties
openai.api.key=${OPENAI_API_KEY:votre-cle-par-defaut}
```

### Ne JAMAIS:
- ❌ Mettre la clé dans le code source
- ❌ Commiter la clé dans Git
- ❌ Partager la clé publiquement
- ❌ Envoyer la clé au frontend

---

## 💰 Coûts OpenAI

### GPT-3.5-turbo
- **Input:** $0.0015 / 1K tokens
- **Output:** $0.002 / 1K tokens

### Estimation
- 1 conversation (10 messages) ≈ 5000 tokens ≈ $0.01
- 100 utilisateurs actifs/jour ≈ $1/jour ≈ $30/mois

### Optimisations
- Limiter `maxTokens` à 500
- Nettoyer l'historique ancien
- Implémenter un cache pour questions fréquentes

---

## 🐛 Gestion des Erreurs

### Erreurs Courantes

```kotlin
try {
    val response = api.sendMessage(userId, request)
} catch (e: HttpException) {
    when (e.code()) {
        401 -> "Token expiré, reconnectez-vous"
        429 -> "Trop de requêtes, attendez un moment"
        500 -> "Erreur serveur, réessayez"
        else -> "Erreur: ${e.message}"
    }
} catch (e: IOException) {
    "Pas de connexion internet"
}
```

---

## 📊 Résumé

Le chatbot est maintenant prêt côté backend. Pour le frontend:

1. ✅ Créer les models Kotlin
2. ✅ Implémenter l'API service
3. ✅ Créer le ViewModel
4. ✅ Concevoir l'UI (Activity + Layouts)
5. ✅ Tester avec différents scénarios

**Bon développement! 🚀**
