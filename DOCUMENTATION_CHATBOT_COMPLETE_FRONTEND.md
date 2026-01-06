# 🤖 Documentation Complète ChatBot - Pour l'Équipe Frontend

## 📋 Vue d'Ensemble

Le **ChatBot HealthyApp** est un assistant virtuel intelligent spécialisé en **santé, nutrition et fitness**. Il utilise l'API OpenAI (GPT-3.5-turbo) pour fournir des conseils personnalisés aux utilisateurs.

### 🎯 Objectifs du ChatBot
- Conseiller les utilisateurs sur la nutrition
- Aider à créer des programmes d'exercices
- Répondre aux questions sur la santé et le bien-être
- Motiver et encourager les utilisateurs dans leur parcours santé

### ✨ Fonctionnalités Principales
- ✅ **Conversations multiples** - Un utilisateur peut avoir plusieurs conversations
- ✅ **Historique persistant** - Toutes les conversations sont sauvegardées
- ✅ **Contexte conversationnel** - Le chatbot se souvient de la conversation
- ✅ **Réponses intelligentes** - Powered by OpenAI GPT-3.5-turbo
- ✅ **Spécialisation santé** - Assistant expert en nutrition et fitness

---

## 🏗️ Architecture Technique

### Backend (Déjà Implémenté)
```
📁 Backend Structure
├── 🗃️ Entités
│   ├── Conversation.java (conversations utilisateur)
│   └── Message.java (messages individuels)
├── 📦 DTOs
│   ├── ChatRequest.java (requête d'envoi de message)
│   ├── ChatResponse.java (réponse du chatbot)
│   ├── MessageDTO.java (message formaté)
│   └── ConversationResponse.java (conversation complète)
├── 🔧 Services
│   └── ChatBotService.java (logique métier + intégration OpenAI)
└── 🌐 Controllers
    └── ChatBotController.java (endpoints API)
```

### Base de Données
```sql
-- Table conversations
conversations (
    id BIGINT PRIMARY KEY,
    user_id BIGINT REFERENCES users(id),
    titre VARCHAR(255),
    date_creation TIMESTAMP,
    derniere_activite TIMESTAMP
)

-- Table messages
messages (
    id BIGINT PRIMARY KEY,
    conversation_id BIGINT REFERENCES conversations(id),
    role VARCHAR(50), -- "user" ou "assistant"
    contenu TEXT,
    timestamp TIMESTAMP
)
```

---

## 🔌 API Endpoints - Guide Complet

### 1. 💬 Envoyer un Message

**Endpoint:** `POST /api/chatbot/message/{userId}`

**Description:** Envoie un message au chatbot et reçoit une réponse intelligente.

**Headers:**
```http
Authorization: Bearer {jwt_token}
Content-Type: application/json
```

**URL Parameters:**
- `userId` (Long) - ID de l'utilisateur connecté

**Request Body:**
```json
{
  "conversationId": null,  // null = nouvelle conversation, sinon ID existant
  "message": "Bonjour, j'ai besoin de conseils nutritionnels"
}
```

**Response Success (200 OK):**
```json
{
  "conversationId": 1,
  "userMessage": "Bonjour, j'ai besoin de conseils nutritionnels",
  "assistantMessage": "Bonjour! Je serais ravi de vous aider avec vos questions nutritionnelles. Pour vous donner les meilleurs conseils, pourriez-vous me dire quel est votre objectif principal? (perte de poids, prise de masse, maintien, etc.)",
  "timestamp": "2025-12-29T20:30:15"
}
```

**Response Error (400 Bad Request):**
```json
{
  "message": "Utilisateur non trouvé"
}
```

**Temps de réponse:** 2-5 secondes (appel OpenAI)

**Exemple d'utilisation (Kotlin):**
```kotlin
// Nouvelle conversation
val request = ChatRequest(null, "Bonjour, j'ai besoin d'aide")

// Continuer une conversation existante
val request = ChatRequest(1L, "Merci pour ces conseils")
```

---

### 2. 📋 Liste des Conversations

**Endpoint:** `GET /api/chatbot/conversations/{userId}`

**Description:** Récupère toutes les conversations d'un utilisateur, triées par activité récente.

**Headers:**
```http
Authorization: Bearer {jwt_token}
```

**URL Parameters:**
- `userId` (Long) - ID de l'utilisateur

**Response Success (200 OK):**
```json
[
  {
    "id": 1,
    "titre": "Conseils nutritionnels",
    "dateCreation": "2025-12-29T08:45:30",
    "derniereActivite": "2025-12-29T12:30:00",
    "messages": [
      {
        "id": 1,
        "role": "user",
        "contenu": "Bonjour, j'ai besoin de conseils nutritionnels",
        "timestamp": "2025-12-29T08:45:30"
      },
      {
        "id": 2,
        "role": "assistant",
        "contenu": "Bonjour! Je serais ravi de vous aider...",
        "timestamp": "2025-12-29T08:45:35"
      }
    ]
  },
  {
    "id": 2,
    "titre": "Programme d'exercices",
    "dateCreation": "2025-12-28T14:20:00",
    "derniereActivite": "2025-12-28T14:35:10",
    "messages": [...]
  }
]
```

**Ordre:** Les conversations sont triées par `derniereActivite` (plus récente en premier)

---

### 3. 🔍 Détails d'une Conversation

**Endpoint:** `GET /api/chatbot/conversation/{conversationId}`

**Description:** Récupère tous les messages d'une conversation spécifique.

**Headers:**
```http
Authorization: Bearer {jwt_token}
```

**URL Parameters:**
- `conversationId` (Long) - ID de la conversation

**Response Success (200 OK):**
```json
{
  "id": 1,
  "titre": "Conseils nutritionnels",
  "dateCreation": "2025-12-29T08:45:30",
  "derniereActivite": "2025-12-29T12:30:00",
  "messages": [
    {
      "id": 1,
      "role": "user",
      "contenu": "Bonjour, j'ai besoin de conseils nutritionnels",
      "timestamp": "2025-12-29T08:45:30"
    },
    {
      "id": 2,
      "role": "assistant",
      "contenu": "Bonjour! Je serais ravi de vous aider avec vos questions nutritionnelles...",
      "timestamp": "2025-12-29T08:45:35"
    }
  ]
}
```

---

### 4. 🗑️ Supprimer une Conversation

**Endpoint:** `DELETE /api/chatbot/conversation/{conversationId}`

**Description:** Supprime définitivement une conversation et tous ses messages.

**Headers:**
```http
Authorization: Bearer {jwt_token}
```

**URL Parameters:**
- `conversationId` (Long) - ID de la conversation à supprimer

**Response Success (200 OK):**
```json
{
  "message": "Conversation supprimée avec succès"
}
```

**Response Error (400 Bad Request):**
```json
{
  "message": "Conversation non trouvée avec ID: 123"
}
```

---

## 📱 Implémentation Frontend - Guide Détaillé

### 1. 📦 Models Kotlin

```kotlin
// Message.kt
data class Message(
    val id: Long,
    val role: String,  // "user" ou "assistant"
    val contenu: String,
    val timestamp: String
) {
    fun isFromUser(): Boolean = role == "user"
    fun isFromAssistant(): Boolean = role == "assistant"
    
    fun getFormattedTime(): String {
        return try {
            val dateTime = LocalDateTime.parse(timestamp)
            dateTime.format(DateTimeFormatter.ofPattern("HH:mm"))
        } catch (e: Exception) {
            ""
        }
    }
}

// Conversation.kt
data class Conversation(
    val id: Long,
    val titre: String,
    val dateCreation: String,
    val derniereActivite: String,
    val messages: List<Message>
) {
    fun getLastMessage(): Message? = messages.lastOrNull()
    
    fun getFormattedDate(): String {
        return try {
            val dateTime = LocalDateTime.parse(derniereActivite)
            val now = LocalDateTime.now()
            val duration = Duration.between(dateTime, now)
            
            when {
                duration.toMinutes() < 60 -> "Il y a ${duration.toMinutes()} min"
                duration.toHours() < 24 -> "Il y a ${duration.toHours()}h"
                duration.toDays() == 1L -> "Hier"
                duration.toDays() < 7 -> "Il y a ${duration.toDays()} jours"
                else -> dateTime.format(DateTimeFormatter.ofPattern("dd/MM/yyyy"))
            }
        } catch (e: Exception) {
            derniereActivite
        }
    }
}

// ChatRequest.kt
data class ChatRequest(
    val conversationId: Long?,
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

### 2. 🌐 API Service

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

### 3. 🏪 Repository

```kotlin
class ChatBotRepository(private val api: ChatBotApi) {
    
    suspend fun sendMessage(
        userId: Long,
        conversationId: Long?,
        message: String
    ): Result<ChatResponse> {
        return try {
            val request = ChatRequest(conversationId, message)
            val response = api.sendMessage(userId, request)
            Result.success(response)
        } catch (e: Exception) {
            Result.failure(e)
        }
    }
    
    suspend fun getConversations(userId: Long): Result<List<Conversation>> {
        return try {
            val conversations = api.getConversations(userId)
            Result.success(conversations)
        } catch (e: Exception) {
            Result.failure(e)
        }
    }
    
    suspend fun getConversation(conversationId: Long): Result<Conversation> {
        return try {
            val conversation = api.getConversation(conversationId)
            Result.success(conversation)
        } catch (e: Exception) {
            Result.failure(e)
        }
    }
    
    suspend fun deleteConversation(conversationId: Long): Result<Unit> {
        return try {
            api.deleteConversation(conversationId)
            Result.success(Unit)
        } catch (e: Exception) {
            Result.failure(e)
        }
    }
}
```

---

## 🎨 Interfaces Utilisateur à Créer

### Interface 1: 📋 Liste des Conversations

**Nom suggéré:** `ConversationsListActivity` ou `ConversationsFragment`

**Éléments UI:**
- RecyclerView avec liste des conversations
- FloatingActionButton "Nouvelle conversation" (+)
- SwipeRefreshLayout pour rafraîchir
- Menu contextuel (long-press) pour supprimer
- SearchView pour rechercher dans les conversations

**Layout suggéré:**
```
┌─────────────────────────────┐
│  💬 Mes Conversations  [+]  │
├─────────────────────────────┤
│ 🔍 [Rechercher...]          │
├─────────────────────────────┤
│ 📝 Conseils nutritionnels   │
│    Il y a 2 heures          │
│    "Merci pour ces..."      │
├─────────────────────────────┤
│ 💪 Programme d'exercices    │
│    Hier à 14:35             │
│    "Comment créer un..."    │
├─────────────────────────────┤
│ 🥗 Recettes saines          │
│    Il y a 3 jours           │
│    "Quelles sont les..."    │
└─────────────────────────────┘
```

**Actions:**
- **Tap** → Ouvrir la conversation
- **Long-press** → Menu contextuel (Supprimer, Renommer)
- **FAB (+)** → Nouvelle conversation
- **Pull-to-refresh** → Actualiser la liste

---

### Interface 2: 💬 Chat (Conversation)

**Nom suggéré:** `ChatActivity` ou `ChatFragment`

**Éléments UI:**
- Toolbar avec titre de la conversation
- RecyclerView avec messages (scroll automatique vers le bas)
- EditText pour saisir le message
- ImageButton pour envoyer
- ProgressBar pendant l'attente de la réponse
- Indicateur "L'assistant écrit..." avec animation

**Layout suggéré:**
```
┌─────────────────────────────┐
│ ← 📝 Conseils nutritionnels │
├─────────────────────────────┤
│                             │
│                             │
│  ┌─────────────────────┐   │ ← Message utilisateur
│  │ Bonjour, j'ai       │   │   (aligné à droite,
│  │ besoin de conseils  │   │    bulle bleue)
│  │ nutritionnels       │   │
│  └─────────────────────┘   │
│                      08:45  │
│                             │
│ ┌─────────────────────┐     │ ← Message assistant
│ │ 🤖 Bonjour! Je      │     │   (aligné à gauche,
│ │ serais ravi de vous │     │    bulle grise)
│ │ aider avec vos      │     │
│ │ questions...        │     │
│ └─────────────────────┘     │
│ 08:45                       │
│                             │
│ [💭 L'assistant écrit...]   │ ← Indicateur de frappe
│                             │
├─────────────────────────────┤
│ [Tapez votre message...] 📤│ ← Zone de saisie
└─────────────────────────────┘
```

**États de l'interface:**
- **Normal:** Afficher les messages
- **Envoi:** Désactiver le bouton, afficher ProgressBar
- **Réception:** Afficher "L'assistant écrit..." avec animation
- **Erreur:** Afficher message d'erreur, bouton "Réessayer"

---

### Interface 3: 🆕 Nouvelle Conversation (Optionnel)

**Nom suggéré:** `NewChatActivity` ou Dialog

**Éléments UI:**
- Titre "Nouvelle Conversation"
- Suggestions de questions fréquentes
- EditText pour message initial
- Button "Démarrer la conversation"

**Layout suggéré:**
```
┌─────────────────────────────┐
│  🆕 Nouvelle Conversation   │
├─────────────────────────────┤
│                             │
│  💡 Suggestions:            │
│  ┌─────────────────────┐   │
│  │ 🥗 Conseils         │   │
│  │    nutritionnels    │   │
│  └─────────────────────┘   │
│  ┌─────────────────────┐   │
│  │ 💪 Programme        │   │
│  │    d'exercices      │   │
│  └─────────────────────┘   │
│  ┌─────────────────────┐   │
│  │ 🏃 Motivation       │   │
│  │    quotidienne      │   │
│  └─────────────────────┘   │
│                             │
│  ✏️ Ou posez votre question:│
│  ┌─────────────────────┐   │
│  │                     │   │
│  │                     │   │
│  └─────────────────────┘   │
│                             │
│      [Démarrer] [Annuler]   │
└─────────────────────────────┘
```

---

## 🔄 Flux d'Utilisation Complet

### Scénario 1: Première Utilisation

```
1. User ouvre l'app ChatBot
   ↓
2. Écran vide avec message "Aucune conversation"
   ↓
3. User clique sur FAB (+) "Nouvelle conversation"
   ↓
4. User tape: "Bonjour, j'ai besoin de conseils nutritionnels"
   ↓
5. Frontend envoie: POST /api/chatbot/message/{userId}
   Body: { "conversationId": null, "message": "..." }
   ↓
6. Backend:
   - Crée nouvelle conversation avec titre auto-généré
   - Sauvegarde message user
   - Appelle OpenAI avec contexte système santé/fitness
   - Reçoit réponse IA personnalisée
   - Sauvegarde réponse assistant
   - Retourne ChatResponse
   ↓
7. Frontend affiche:
   - Message user (bulle bleue, droite)
   - Message assistant (bulle grise, gauche)
   ↓
8. User continue la conversation...
```

### Scénario 2: Utilisateur Régulier

```
1. User ouvre l'app ChatBot
   ↓
2. Frontend appelle: GET /api/chatbot/conversations/{userId}
   ↓
3. Affichage liste des conversations:
   - "Conseils nutritionnels" (Il y a 2h)
   - "Programme d'exercices" (Hier)
   - "Recettes saines" (Il y a 3 jours)
   ↓
4. User clique sur "Conseils nutritionnels"
   ↓
5. Frontend appelle: GET /api/chatbot/conversation/{conversationId}
   ↓
6. Affichage de tous les messages de cette conversation
   ↓
7. User tape nouveau message: "Et pour le petit-déjeuner?"
   ↓
8. Frontend envoie: POST /api/chatbot/message/{userId}
   Body: { "conversationId": 1, "message": "Et pour le petit-déjeuner?" }
   ↓
9. Backend utilise l'historique de la conversation pour contexte
   ↓
10. Réponse personnalisée basée sur la conversation précédente
```

---

## 🎯 Fonctionnalités Avancées Recommandées

### 1. 💭 Indicateur de Frappe Animé

```kotlin
class TypingIndicatorView : LinearLayout {
    private val dots = mutableListOf<View>()
    private var animator: ValueAnimator? = null
    
    fun startAnimation() {
        // Animation des 3 points qui apparaissent/disparaissent
        animator = ValueAnimator.ofFloat(0f, 1f).apply {
            duration = 1500
            repeatCount = ValueAnimator.INFINITE
            addUpdateListener { animation ->
                val progress = animation.animatedValue as Float
                updateDots(progress)
            }
            start()
        }
    }
    
    fun stopAnimation() {
        animator?.cancel()
        visibility = View.GONE
    }
}
```

### 2. 💡 Suggestions de Questions

```kotlin
val suggestions = listOf(
    "Quels sont les meilleurs aliments pour perdre du poids?",
    "Comment créer un programme d'exercices pour débutant?",
    "Quelles recettes saines pour le petit-déjeuner?",
    "Comment rester motivé dans mon programme?",
    "Combien de calories dois-je consommer par jour?",
    "Quels exercices pour renforcer les abdos?",
    "Comment bien s'hydrater pendant le sport?",
    "Que manger avant et après l'entraînement?"
)
```

### 3. 📋 Copier/Partager Messages

```kotlin
fun shareConversation(conversation: Conversation) {
    val text = buildString {
        appendLine("Conversation: ${conversation.titre}")
        appendLine()
        conversation.messages.forEach { message ->
            val prefix = if (message.isFromUser()) "Moi" else "Assistant"
            appendLine("$prefix: ${message.contenu}")
            appendLine()
        }
    }
    
    val intent = Intent(Intent.ACTION_SEND).apply {
        type = "text/plain"
        putExtra(Intent.EXTRA_TEXT, text)
    }
    startActivity(Intent.createChooser(intent, "Partager la conversation"))
}

fun copyMessage(message: Message) {
    val clipboard = getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
    val clip = ClipData.newPlainText("message", message.contenu)
    clipboard.setPrimaryClip(clip)
    Toast.makeText(this, "Message copié", Toast.LENGTH_SHORT).show()
}
```

### 4. 🔍 Recherche dans l'Historique

```kotlin
fun searchInConversations(query: String): List<Conversation> {
    return conversations.filter { conversation ->
        conversation.titre.contains(query, ignoreCase = true) ||
        conversation.messages.any { it.contenu.contains(query, ignoreCase = true) }
    }
}
```

---

## 🎨 Guide de Design

### Couleurs Suggérées
- **Message User:** Bleu (#2196F3)
- **Message Assistant:** Gris clair (#F5F5F5)
- **Texte User:** Blanc
- **Texte Assistant:** Noir
- **Background:** Blanc ou gris très clair

### Typographie
- **Message:** 16sp, Regular
- **Timestamp:** 12sp, Light
- **Titre conversation:** 16sp, Medium
- **Date conversation:** 12sp, Regular

### Espacements
- **Padding message:** 12dp
- **Margin entre messages:** 8dp
- **Padding écrans:** 16dp

---

## 🐛 Gestion des Erreurs

### Erreurs Réseau

```kotlin
try {
    val response = api.sendMessage(userId, request)
    // Succès
} catch (e: HttpException) {
    when (e.code()) {
        401 -> showError("Session expirée, reconnectez-vous")
        429 -> showError("Trop de requêtes, attendez un moment")
        500 -> showError("Erreur serveur, réessayez plus tard")
        else -> showError("Erreur: ${e.message}")
    }
} catch (e: IOException) {
    // Pas de connexion internet
    showError("Vérifiez votre connexion internet")
}
```

### Retry Logic

```kotlin
suspend fun <T> retryIO(
    times: Int = 3,
    initialDelay: Long = 100,
    maxDelay: Long = 1000,
    factor: Double = 2.0,
    block: suspend () -> T
): T {
    var currentDelay = initialDelay
    repeat(times - 1) {
        try {
            return block()
        } catch (e: IOException) {
            delay(currentDelay)
            currentDelay = (currentDelay * factor).toLong().coerceAtMost(maxDelay)
        }
    }
    return block() // Last attempt
}
```

---

## ⚡ Optimisations Performance

### 1. Cache Local (Room Database)

```kotlin
@Entity(tableName = "conversations")
data class ConversationEntity(
    @PrimaryKey val id: Long,
    val titre: String,
    val dateCreation: String,
    val derniereActivite: String
)

@Entity(tableName = "messages")
data class MessageEntity(
    @PrimaryKey val id: Long,
    val conversationId: Long,
    val role: String,
    val contenu: String,
    val timestamp: String
)
```

### 2. Timeout Configuration

```kotlin
val okHttpClient = OkHttpClient.Builder()
    .connectTimeout(30, TimeUnit.SECONDS)
    .readTimeout(30, TimeUnit.SECONDS)
    .writeTimeout(30, TimeUnit.SECONDS)
    .build()
```

### 3. Pagination (Optionnel)

```kotlin
// Pour les conversations avec beaucoup de messages
@GET("api/chatbot/conversation/{conversationId}")
suspend fun getConversation(
    @Path("conversationId") conversationId: Long,
    @Query("page") page: Int = 0,
    @Query("size") size: Int = 50
): ConversationResponse
```

---

## 📊 Analytics (Optionnel)

```kotlin
// Tracker les événements
analytics.logEvent("chat_message_sent", bundleOf(
    "conversation_id" to conversationId,
    "message_length" to message.length
))

analytics.logEvent("conversation_created", bundleOf(
    "user_id" to userId,
    "message_count" to messageCount
))
```

---

## 🔒 Sécurité et Configuration

### Configuration Backend (Important)

Le chatbot utilise OpenAI et nécessite une clé API sécurisée:

```properties
# application.properties
openai.api.key=${OPENAI_API_KEY}
openai.model=gpt-3.5-turbo
openai.max.tokens=500
openai.temperature=0.7
```

**⚠️ IMPORTANT:** La clé API OpenAI doit être configurée côté backend uniquement, jamais côté frontend!

### Variables d'Environnement

```bash
# Windows
set OPENAI_API_KEY=votre-cle-api-openai

# Linux/Mac
export OPENAI_API_KEY="votre-cle-api-openai"
```

---

## 💰 Coûts OpenAI (Information)

### GPT-3.5-turbo Pricing
- **Input:** $0.0015 / 1K tokens
- **Output:** $0.002 / 1K tokens

### Estimation d'Usage
- 1 conversation (10 messages) ≈ 5000 tokens ≈ $0.01
- 100 utilisateurs actifs/jour ≈ $1/jour ≈ $30/mois

---

## ✅ Checklist d'Implémentation

### Phase 1: Setup
- [ ] Créer les models (Message, Conversation, ChatRequest, ChatResponse)
- [ ] Créer l'interface API (ChatBotApi)
- [ ] Configurer Retrofit avec intercepteur d'authentification
- [ ] Créer le Repository

### Phase 2: UI Liste
- [ ] Créer ConversationsListActivity/Fragment
- [ ] Implémenter le RecyclerView
- [ ] Ajouter FloatingActionButton
- [ ] Implémenter SwipeRefreshLayout

### Phase 3: UI Chat
- [ ] Créer ChatActivity/Fragment
- [ ] Implémenter le RecyclerView messages
- [ ] Ajouter EditText + Button d'envoi
- [ ] Gérer les états (loading, error, success)

### Phase 4: Logique
- [ ] Implémenter ChatViewModel
- [ ] Implémenter sendMessage()
- [ ] Implémenter loadConversation()
- [ ] Gérer la navigation entre écrans

### Phase 5: Fonctionnalités
- [ ] Indicateur de frappe
- [ ] Suggestions de questions
- [ ] Copier un message
- [ ] Supprimer une conversation
- [ ] Partager une conversation

### Phase 6: Optimisations
- [ ] Gestion des erreurs
- [ ] Messages d'erreur user-friendly
- [ ] Animations
- [ ] Tests
- [ ] Polissage UI

---

## 🚀 Résumé

Le chatbot HealthyApp est **prêt côté backend** avec:

**✅ Fonctionnalités implémentées:**
- 4 endpoints API complets
- Intégration OpenAI GPT-3.5-turbo
- Base de données PostgreSQL
- Gestion des conversations multiples
- Historique persistant

**📱 Pour le frontend:**
- 2-3 écrans à créer (Liste, Chat, optionnel Nouvelle conversation)
- 4 endpoints API à intégrer
- Models simples (Conversation, Message, ChatRequest/Response)
- Architecture recommandée: MVVM

**⏱️ Temps d'implémentation estimé:** 2-3 jours

**Bon développement! 🎉**