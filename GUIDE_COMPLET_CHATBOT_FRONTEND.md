# 🤖 Guide Complet ChatBot - Frontend

## 📋 Vue d'Ensemble

Ce guide explique **tout le processus** du chatbot pour que l'équipe frontend puisse créer les interfaces nécessaires.

### Fonctionnalités du ChatBot

✅ **Conversations multiples** - Un utilisateur peut avoir plusieurs conversations  
✅ **Historique persistant** - Les conversations sont sauvegardées en base de données  
✅ **Contexte conversationnel** - Le chatbot se souvient de la conversation  
✅ **Spécialisation santé/fitness** - Assistant expert en nutrition et exercice  
✅ **Réponses en temps réel** - Powered by OpenAI GPT-3.5-turbo  

---

## 🔄 Flux Complet du Processus

### Scénario 1: Nouvelle Conversation

```
1. User ouvre l'app ChatBot
   ↓
2. User tape un message: "Bonjour, j'ai besoin de conseils nutritionnels"
   ↓
3. Frontend envoie: POST /api/chatbot/message/{userId}
   Body: { "conversationId": null, "message": "..." }
   ↓
4. Backend:
   - Crée une nouvelle conversation
   - Sauvegarde le message user
   - Appelle OpenAI avec contexte système
   - Reçoit la réponse IA
   - Sauvegarde la réponse
   - Retourne tout au frontend
   ↓
5. Frontend affiche:
   - Message user (aligné à droite, bulle bleue)
   - Message assistant (aligné à gauche, bulle grise)
   ↓
6. User continue la conversation avec le même conversationId
```

### Scénario 2: Reprendre une Conversation

```
1. User ouvre la liste des conversations
   ↓
2. Frontend appelle: GET /api/chatbot/conversations/{userId}
   ↓
3. Backend retourne toutes les conversations avec leurs messages
   ↓
4. Frontend affiche la liste (titre, date, dernier message)
   ↓
5. User clique sur une conversation
   ↓
6. Frontend affiche tous les messages de cette conversation
   ↓
7. User peut continuer à envoyer des messages
   (avec le conversationId existant)
```

### Scénario 3: Supprimer une Conversation

```
1. User fait un long-press sur une conversation
   ↓
2. Frontend affiche un menu contextuel
   ↓
3. User clique "Supprimer"
   ↓
4. Frontend appelle: DELETE /api/chatbot/conversation/{conversationId}
   ↓
5. Backend supprime la conversation et tous ses messages
   ↓
6. Frontend retire la conversation de la liste
```

---

## 🔌 API Endpoints Détaillés

### 1. Envoyer un Message

**Endpoint:** `POST /api/chatbot/message/{userId}`

**Headers:**
```
Authorization: Bearer {token}
Content-Type: application/json
```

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
  "timestamp": "2025-12-02T08:45:30"
}
```

**Response Error (400 Bad Request):**
```json
{
  "message": "Utilisateur non trouvé"
}
```

**Temps de réponse:** 2-5 secondes (appel OpenAI)

---

### 2. Liste des Conversations

**Endpoint:** `GET /api/chatbot/conversations/{userId}`

**Headers:**
```
Authorization: Bearer {token}
```

**Response Success (200 OK):**
```json
[
  {
    "id": 1,
    "titre": "Conseils nutritionnels",
    "dateCreation": "2025-12-02T08:45:30",
    "derniereActivite": "2025-12-02T09:15:20",
    "messages": [
      {
        "id": 1,
        "role": "user",
        "contenu": "Bonjour, j'ai besoin de conseils nutritionnels",
        "timestamp": "2025-12-02T08:45:30"
      },
      {
        "id": 2,
        "role": "assistant",
        "contenu": "Bonjour! Je serais ravi de vous aider...",
        "timestamp": "2025-12-02T08:45:35"
      }
    ]
  },
  {
    "id": 2,
    "titre": "Programme d'exercices",
    "dateCreation": "2025-12-01T14:20:00",
    "derniereActivite": "2025-12-01T14:35:10",
    "messages": [...]
  }
]
```

**Ordre:** Les conversations sont triées par `derniereActivite` (plus récente en premier)

---

### 3. Détails d'une Conversation

**Endpoint:** `GET /api/chatbot/conversation/{conversationId}`

**Headers:**
```
Authorization: Bearer {token}
```

**Response Success (200 OK):**
```json
{
  "id": 1,
  "titre": "Conseils nutritionnels",
  "dateCreation": "2025-12-02T08:45:30",
  "derniereActivite": "2025-12-02T09:15:20",
  "messages": [
    {
      "id": 1,
      "role": "user",
      "contenu": "Bonjour, j'ai besoin de conseils nutritionnels",
      "timestamp": "2025-12-02T08:45:30"
    },
    {
      "id": 2,
      "role": "assistant",
      "contenu": "Bonjour! Je serais ravi de vous aider...",
      "timestamp": "2025-12-02T08:45:35"
    }
  ]
}
```

---

### 4. Supprimer une Conversation

**Endpoint:** `DELETE /api/chatbot/conversation/{conversationId}`

**Headers:**
```
Authorization: Bearer {token}
```

**Response Success (200 OK):**
```json
{
  "message": "Conversation supprimée avec succès"
}
```

---

## 📱 Interfaces à Créer

### Interface 1: Liste des Conversations

**Nom suggéré:** `ConversationsListActivity` ou `ConversationsFragment`

**Éléments UI:**
- RecyclerView avec liste des conversations
- FloatingActionButton "Nouvelle conversation"
- SwipeRefreshLayout pour rafraîchir
- Menu contextuel (long-press) pour supprimer

**Layout suggéré:**
```
┌─────────────────────────────┐
│  Mes Conversations     [+]  │
├─────────────────────────────┤
│ 📝 Conseils nutritionnels   │
│    Il y a 2 heures          │
├─────────────────────────────┤
│ 💪 Programme d'exercices    │
│    Hier à 14:35             │
├─────────────────────────────┤
│ 🥗 Recettes saines          │
│    Il y a 3 jours           │
└─────────────────────────────┘
```

**Actions:**
- Tap → Ouvrir la conversation
- Long-press → Menu (Supprimer, Renommer)
- FAB → Nouvelle conversation

---

### Interface 2: Chat (Conversation)

**Nom suggéré:** `ChatActivity` ou `ChatFragment`

**Éléments UI:**
- RecyclerView avec messages
- EditText pour saisir le message
- Button/ImageButton pour envoyer
- ProgressBar pendant l'attente de la réponse
- Indicateur "L'assistant écrit..."

**Layout suggéré:**
```
┌─────────────────────────────┐
│ ← Conseils nutritionnels    │
├─────────────────────────────┤
│                             │
│  ┌─────────────────────┐   │
│  │ Bonjour, j'ai       │   │
│  │ besoin de conseils  │   │
│  └─────────────────────┘   │
│                      08:45  │
│                             │
│ ┌─────────────────────┐     │
│ │ Bonjour! Je serais  │     │
│ │ ravi de vous aider  │     │
│ │ avec vos questions  │     │
│ │ nutritionnelles...  │     │
│ └─────────────────────┘     │
│ 08:45                       │
│                             │
├─────────────────────────────┤
│ [Tapez votre message...] 📤│
└─────────────────────────────┘
```

**États:**
- Normal: Afficher les messages
- Envoi: Désactiver le bouton, afficher ProgressBar
- Réception: Afficher "L'assistant écrit..."
- Erreur: Afficher message d'erreur, permettre de réessayer

---

### Interface 3: Nouvelle Conversation (Optionnel)

**Nom suggéré:** `NewChatActivity` ou Dialog

**Éléments UI:**
- Suggestions de questions
- EditText pour message initial
- Button "Démarrer"

**Layout suggéré:**
```
┌─────────────────────────────┐
│  Nouvelle Conversation      │
├─────────────────────────────┤
│                             │
│  Suggestions:               │
│  • Conseils nutritionnels   │
│  • Programme d'exercices    │
│  • Recettes saines          │
│  • Motivation quotidienne   │
│                             │
│  Ou posez votre question:   │
│  ┌─────────────────────┐   │
│  │                     │   │
│  └─────────────────────┘   │
│                             │
│         [Démarrer]          │
└─────────────────────────────┘
```

---

## 📦 Models Android/Kotlin

### Message.kt
```kotlin
data class Message(
    val id: Long,
    val role: String,  // "user" ou "assistant"
    val contenu: String,
    val timestamp: String
) {
    fun isFromUser(): Boolean = role == "user"
    fun isFromAssistant(): Boolean = role == "assistant"
}
```

### Conversation.kt
```kotlin
data class Conversation(
    val id: Long,
    val titre: String,
    val dateCreation: String,
    val derniereActivite: String,
    val messages: List<Message>
) {
    fun getLastMessage(): Message? = messages.lastOrNull()
    
    fun getFormattedDate(): String {
        // Formater la date (ex: "Il y a 2 heures")
        return formatRelativeTime(derniereActivite)
    }
}
```

### ChatRequest.kt
```kotlin
data class ChatRequest(
    val conversationId: Long?,
    val message: String
)
```

### ChatResponse.kt
```kotlin
data class ChatResponse(
    val conversationId: Long,
    val userMessage: String,
    val assistantMessage: String,
    val timestamp: String
)
```

---

## 🔧 Service API Kotlin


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

---

## 🏗️ Architecture Recommandée

### Repository Pattern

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

### ViewModel

```kotlin
class ChatViewModel(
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
            _isLoading.value = true
            _error.value = null
            
            // Ajouter le message user immédiatement
            val userMsg = Message(0, "user", message, LocalDateTime.now().toString())
            _messages.value = _messages.value.orEmpty() + userMsg
            
            // Envoyer au backend
            repository.sendMessage(userId, currentConversationId, message)
                .onSuccess { response ->
                    currentConversationId = response.conversationId
                    
                    // Ajouter la réponse assistant
                    val assistantMsg = Message(
                        0,
                        "assistant",
                        response.assistantMessage,
                        response.timestamp
                    )
                    _messages.value = _messages.value.orEmpty() + assistantMsg
                }
                .onFailure { e ->
                    _error.value = "Erreur: ${e.message}"
                }
            
            _isLoading.value = false
        }
    }
    
    fun loadConversation(conversationId: Long) {
        viewModelScope.launch {
            _isLoading.value = true
            
            repository.getConversation(conversationId)
                .onSuccess { conversation ->
                    currentConversationId = conversationId
                    _messages.value = conversation.messages
                }
                .onFailure { e ->
                    _error.value = "Erreur: ${e.message}"
                }
            
            _isLoading.value = false
        }
    }
    
    fun newConversation() {
        currentConversationId = null
        _messages.value = emptyList()
    }
}
```

---

## 🎨 UI Components

### MessagesAdapter

```kotlin
class MessagesAdapter : ListAdapter<Message, MessagesAdapter.MessageViewHolder>(MessageDiffCallback()) {
    
    override fun getItemViewType(position: Int): Int {
        return if (getItem(position).isFromUser()) VIEW_TYPE_USER else VIEW_TYPE_ASSISTANT
    }
    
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
```

### ConversationsAdapter

```kotlin
class ConversationsAdapter(
    private val onConversationClick: (Conversation) -> Unit,
    private val onConversationLongClick: (Conversation) -> Unit
) : ListAdapter<Conversation, ConversationsAdapter.ConversationViewHolder>(ConversationDiffCallback()) {
    
    override fun onCreateViewHolder(parent: ViewGroup, viewType: Int): ConversationViewHolder {
        val binding = ItemConversationBinding.inflate(
            LayoutInflater.from(parent.context),
            parent,
            false
        )
        return ConversationViewHolder(binding, onConversationClick, onConversationLongClick)
    }
    
    override fun onBindViewHolder(holder: Conversation**
nt! 🎉veloppeme

**Bon déurs jomé:** 2-3 estientationémps d'impl*Temée
5. *ecommand** re MVVMurhitect. **Arcsponse)
4Request/Renversation, Message, Coimples** (ls s **Modersation)
3.velle conveionnel NouChat, optéer (Liste, ** à cr2-3 écrans
2. **grerAPI** à intés *4 endpointnd:

1. *teron Pour le fté backend. prêt côtbot est
Le chaumé

## 🚀 Rés
---
* 16dp
ran:*adding éc
- **Pdpges:** 8tre messa**Margin en
- dp** 12ng message:
- **PaddiEspacementsar

### sp, Regul:** 14onversationDate c**um
- p, Medi* 16sversation:*Titre con- **Light
:** 12sp, mestampTi
- **egulare:** 16sp, R
- **Messagraphie## Typogs clair

#gris trèlanc ou ** Bckground:oir
- **Ba** N Assistant:**Texte* Blanc
- ser:*Texte U**
- F5F5F5)air (#** Gris cl Assistant:*Message196F3)
- *** Bleu (#2age User: **Messes
-s Suggéréleurou## Cs

#deline Design Gui-

## 🎨ations

--timists
- [ ] Op
- [ ] Testions Animay
- [ ]ndlrieeur user-f d'err ] Messagesrs
- [ erreuon des Gestish
- [ ]: Poli
### Phase 6ersation
er une convrtag Pa ]on
- [tiune conversarimer 
- [ ] Suppr un message[ ] Copieons
- ns de questiuggestioppe
- [ ] Sr de fraeu] Indicatés
- [ onctionnalitPhase 5: F

### ongatinavier la ément
- [ ] Impl, success)orading, erres états (loGérer l- [ ] rsation()
Convementer load
- [ ] Impléessage()er sendMment] Implé
- [ wModelChatVie[ ] Créer ue
- se 4: Logiq

### Phar/Loading ProgressBa Implémenter
- [ ] d'envoiuttonxt + BitTe] Ajouter Ediew
- [ ecyclerVenter le R ] Implém [r
-ptesagesAda Créer Mes
- [ ]/Fragmentivityr ChatAct
- [ ] Crée3: UI ChatPhase out

### eRefreshLay Swipmenter ] Implé- [ton
ButingActionter Float] Ajou[ 
- ew RecyclerVier le] Implémenter
- [ onsAdaptersatinv ] Créer Co- [ment
agActivity/FrsationsListéer Conver ] Cr
- [: UI Liste## Phase 2é

#ropriappmeout c tietrofit aveer R Configurtory
- [ ]er le ReposiCré
- [ ] (ChatBotApi)PI ace Ainterféer l'Cr [ ] , etc.)
-ersationessage, Conv(Mes models  Créer l ] [ 1: Setup
-# Phaseon

##tiImplémentacklist d'
## ✅ Che`

---
unt
))
``geCosa mesnt" toe_cou"messagId,
    ersationnv co" toon_idconversati
    "ndleOf(eleted", bution_dersaonvent("cEvtics.log

analy
))d" to userIr_idusef(
    "ndleOed", bun_creatersatio"convs.logEvent(analytic))

h
ssage.lengtmegth" to sage_lenes,
    "mrsationIdved" to consation_ier
    "convdleOf(ent", bunt_message_sgEvent("chaics.lo
analyts événementscker le Tra`kotlin
//``el)

tionnOptics (naly
## 📊 A-
`

--``Entity)
}
ge: Message(messassageMertnsen i  suspend fu  )
tegy.REPLACElictStra OnConflict =rt(onConf
    @Inse  )
  Entityrsationtion: Conveonversarsation(cveinsertConpend fun  susLACE)
   Strategy.REPnflict= OnCoConflict ert(on    @Insy>>
    
geEntit<Messalow<Listong): F LersationId:ges(convsaMes   fun getC")
  ASstamp timeBY ORDER rsationId= :convenId iorsatRE conveages WHEFROM messECT * uery("SEL 
    @Q  nEntity>>
 <ConversatiostLilow<ons(): FsatiConverAll   fun get
 ite DESC")erniereActivBY ds ORDER ationFROM conversT * "SELECuery(ao {
    @QtDhae Co
interfacng
)

@DaStritamp: times    val ,
ringontenu: St val cg,
   rinval role: Stng,
    : LoionIdrsat conveg,
    valval id: Loney ryKPrima   @y(
 its MessageEntata clas")
dessagesleName = "mntity(tab@E
)

Stringctivite: iereA   val dern,
 n: Stringtio dateCrea
    valtring, Sre:l titg,
    va LonyKey val id:    @PrimarionEntity(
Conversatclass ")
data ersationsame = "convntity(tableN``kotlin
@Ebase

`## Room Datannel)

#Optioache Local (-

## 💾 C
```

--
}Last attemptk() // return bloc}
          }
   ay)
   tMost(maxDelg().coerceAonr).toLlay * factorentDe = (curentDelay    curr        
urrentDelay)   delay(c      on) {
   pti: IOExce  } catch (e     block()
  return        y {
      tr) {
       - 1timesepeat(elay
    rnitialDlay = iar currentDe    v: T {
 -> T
)d ()k: suspenbloc 2.0,
    Double =r: ,
    factong = 10000axDelay: Lo0,
    mg = 100ay: Lon  initialDelInt = 3,
  mes:  ti
   T> retryIO(n <
suspend fu```kotlinLogic

# Retry 

##d()
```uil .bDS)
   .SECON0, TimeUnitTimeout(3    .writeAI
nt pour Open/ ImportaCONDS)  /SEUnit. Timeut(30,.readTimeo)
    it.SECONDSeUnTimut(30, ectTimeo)
    .connlder(BuiHttpClient.Client = Ok
val okHttp
```kotlint
# Timeou##}
```


    }
")ge}r: ${e.messaor("Erreue -> showErr
        elsard")ez plus tr, réessayeu"Erreur servrror(owEsh0 ->  50     
  ent")z un momendes, att requête deopor("TrowErr sh    429 ->
    ")ccès refuséError("A3 -> show 40   ")
    -vous reconnectezrée,n expiSessioowError("401 -> sh      e()) {
  when (e.codn) {
    ptioe: HttpExce
} catch (rnet") intexionvotre conneez r("VérifihowErrot
    son internennexi// Pas de co    eption) {
IOExc (e: } catch, request)
Ide(userag.sendMessnse = apispo
    val rein
try {kotl

```éseaus R
### Erreureurs
s Errstion de-

## 🐛 Ge--}
```


    }
e = true) }, ignoreCastains(query.concontenuny { it.ssages.aon.meconversati
        ue) ||trgnoreCase = (query, icontainstre.tion.ti   conversaon ->
     tir { conversaltesations.fiverrn con  retu> {
  ationList<Conversy: String): (querersationssearchInConvin
fun `kotlique

``Historche dans l'## 5. Recher``

#))
}
`"sationa converager l, "Partintenter(Chooscreatetent.ity(Inctiv  startA
      }T, text)
.EXTRA_TEXIntentra(putExt"
        /plainxt type = "te       D).apply {
ACTION_SENtent.ntent(Innt = Itein  
    val 
    }
       }dLine()
   pen       ap     
nu}")onte.cgemessaprefix: ${pendLine("$         ap
   Assistant"lse ""Moi" e) sFromUser()sage.i if (mes prefix =  val         ->
 h { message sages.forEacion.mesversat       con()
 appendLine  ")
      n.titre}ersatioconversation: ${e("Conv  appendLing {
      trin = buildSval text
    n) {Conversation: versatioersation(connvareCon
fun sh```kotliation

e Convers unartager
### 4. P
}
```
 true
   how()TH_SHORT).sast.LENGcopié", To, "Message contextext(.makeT    Toast(clip)
Clip.setPrimarylipboardu)
    cenessage.contage", m"messt(wPlainTexipData.neCl = al clipager
    vlipboardManas CD_SERVICE) CLIPBOARContext.e(icemServext.getSystd = cont clipboar{
    valr negClickListesetOnLonewMessage.nding.textVitlin
bi

```kosagen Meser uCopi### 3. ``


`alntizoiew horun RecyclerVher dans 

// Afficiques?"
)lorns casoi beler mesalcunt c "Comme",
   et rapideses ecettes sain",
    "Rer motivér restls pou    "Conseicices?",
d'exerrogramme n pt créer u    "Commen poids?",
 perdre du pouralimentseilleurs es muels sont l    "Q = listOf(
 suggestions`kotlin
val
``stions
Queestions de Sugg
### 2. 
}
```
    } les dots
  // Animer  
    ) {n(imatioartAnstun private f  
    
    }
          }ping)
.dot_ty.drawablecontext, RetDrawable(at.gontextCompground = C   back        }
            
 nEnd = 8.dp      margi      {
    p).apply  16.d6.dp,arams(1utPyoLa= ms   layoutPara         
 ).apply {text View(con  return{
      ): View ot( fun createDivate 
    pr}
       tion()
startAnima        }
       ))
 t((createDoView     add     (3) {
        repeats animés
  er 3 dotut // Ajo  AL
     NTORIZOon = H  orientati       {
  init{
    
  ) attrsntext, out(corLayneanull
) : LieSet? = s: Attribut
    attrext,: Contcontextor(
    ctds constru @JvmOverloadicatorViewgInlass Typinlin
cot
```krappe
icateur de F
### 1. Indancées
tés Avonctionnali

## 🎯 F

---` }
}
``   }
   
           }rue
             t   
      )versationngClick(cononLonConversati o               r {
stenengClickLi.setOnLoing.root  bind            
            }
   n)
       versatiock(conersationCli   onConv    
         kListener {tOnClic.seinding.root        b   
            e()
 rmattedDattFoersation.genvte.text = co.textViewDa    binding       
 tenu ?: ""()?.contMessagetLason.geversati= cont e.texastMessagViewLextnding.t   bi  tre
       tion.tinversa.text = coViewTitleing.text      bind  n) {
    tion: Conversarsatioconvebind(        fun      
{
   ) ng.rootdiiner(bldiewHoyclerView.V  ) : Rec> Unit
  ) -versation(ConongClick: rsationLConveone val privat,
        ition) -> Un (Conversatck:tionClinversate val onCo  priva     ding,
 nBinsatiover: ItemConnge val bindi privatr(
       ViewHoldesationlass Conver   c}
    
   n))
  tioetItem(posind(gr.biolde       ht) {
 sition: Inolder, poViewH