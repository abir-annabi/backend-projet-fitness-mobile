# 📱 Implémentation ChatBot Android - Guide Pratique

## 🎯 Résumé Exécutif

**Ce qu'il faut implémenter:**
- 2 écrans principaux (Liste conversations + Chat)
- 4 appels API
- Architecture MVVM
- Temps estimé: 2-3 jours

---

## 📦 Dépendances Gradle

```gradle
dependencies {
    // Retrofit
    implementation 'com.squareup.retrofit2:retrofit:2.9.0'
    implementation 'com.squareup.retrofit2:converter-gson:2.9.0'
    
    // OkHttp (pour les logs et timeout)
    implementation 'com.squareup.okhttp3:okhttp:4.11.0'
    implementation 'com.squareup.okhttp3:logging-interceptor:4.11.0'
    
    // Coroutines
    implementation 'org.jetbrains.kotlinx:kotlinx-coroutines-android:1.7.3'
    
    // ViewModel & LiveData
    implementation 'androidx.lifecycle:lifecycle-viewmodel-ktx:2.6.2'
    implementation 'androidx.lifecycle:lifecycle-livedata-ktx:2.6.2'
    
    // RecyclerView
    implementation 'androidx.recyclerview:recyclerview:1.3.2'
    
    // Material Design
    implementation 'com.google.android.material:material:1.10.0'
}
```

---

## 🔌 Configuration Retrofit

```kotlin
object RetrofitClient {
    
    private const val BASE_URL = "http://10.0.2.2:8091/"  // Émulateur Android
    // Pour device réel: "http://VOTRE_IP:8091/"
    
    private val okHttpClient = OkHttpClient.Builder()
        .connectTimeout(30, TimeUnit.SECONDS)
        .readTimeout(30, TimeUnit.SECONDS)  // Important pour OpenAI
        .writeTimeout(30, TimeUnit.SECONDS)
        .addInterceptor(AuthInterceptor())
        .addInterceptor(HttpLoggingInterceptor().apply {
            level = HttpLoggingInterceptor.Level.BODY
        })
        .build()
    
    val api: ChatBotApi by lazy {
        Retrofit.Builder()
            .baseUrl(BASE_URL)
            .client(okHttpClient)
            .addConverterFactory(GsonConverterFactory.create())
            .build()
            .create(ChatBotApi::class.java)
    }
}

class AuthInterceptor : Interceptor {
    override fun intercept(chain: Interceptor.Chain): Response {
        val token = TokenManager.getToken()  // Récupérer depuis SharedPreferences
        val request = chain.request().newBuilder()
            .addHeader("Authorization", "Bearer $token")
            .build()
        return chain.proceed(request)
    }
}
```

---

## 📱 Écran 1: Liste des Conversations

### Layout XML (activity_conversations_list.xml)

```xml
<?xml version="1.0" encoding="utf-8"?>
<androidx.coordinatorlayout.widget.CoordinatorLayout
    xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:layout_width="match_parent"
    android:layout_height="match_parent">
    
    <androidx.swiperefreshlayout.widget.SwipeRefreshLayout
        android:id="@+id/swipeRefresh"
        android:layout_width="match_parent"
        android:layout_height="match_parent">
        
        <androidx.recyclerview.widget.RecyclerView
            android:id="@+id/recyclerViewConversations"
            android:layout_width="match_parent"
            android:layout_height="match_parent"
            android:padding="8dp"
            app:layoutManager="androidx.recyclerview.widget.LinearLayoutManager" />
    
    </androidx.swiperefreshlayout.widget.SwipeRefreshLayout>
    
    <com.google.android.material.floatingactionbutton.FloatingActionButton
        android:id="@+id/fabNewConversation"
        android:layout_width="wrap_content"
        android:layout_height="wrap_content"
        android:layout_gravity="bottom|end"
        android:layout_margin="16dp"
        android:src="@drawable/ic_add"
        app:tint="@android:color/white" />
    
    <ProgressBar
        android:id="@+id/progressBar"
        android:layout_width="wrap_content"
        android:layout_height="wrap_content"
        android:layout_gravity="center"
        android:visibility="gone" />

</androidx.coordinatorlayout.widget.CoordinatorLayout>
```

### Activity Kotlin

```kotlin
class ConversationsListActivity : AppCompatActivity() {
    
    private lateinit var binding: ActivityConversationsListBinding
    private lateinit var viewModel: ConversationsViewModel
    private lateinit var adapter: ConversationsAdapter
    
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityConversationsListBinding.inflate(layoutInflater)
        setContentView(binding.root)
        
        setupViewModel()
        setupRecyclerView()
        setupListeners()
        observeViewModel()
        
        viewModel.loadConversations()
    }
    
    private fun setupViewModel() {
        val userId = getUserId()  // Depuis SharedPreferences
        viewModel = ViewModelProvider(
            this,
            ConversationsViewModelFactory(ChatBotRepository(RetrofitClient.api), userId)
        )[ConversationsViewModel::class.java]
    }
    
    private fun setupRecyclerView() {
        adapter = ConversationsAdapter(
            onConversationClick = { conversation ->
                openChat(conversation.id)
            },
            onConversationLongClick = { conversation ->
                showDeleteDialog(conversation)
            }
        )
        binding.recyclerViewConversations.adapter = adapter
    }
    
    private fun setupListeners() {
        binding.fabNewConversation.setOnClickListener {
            openChat(null)  // null = nouvelle conversation
        }
        
        binding.swipeRefresh.setOnRefreshListener {
            viewModel.loadConversations()
        }
    }
    
    private fun observeViewModel() {
        viewModel.conversations.observe(this) { conversations ->
            adapter.submitList(conversations)
            binding.swipeRefresh.isRefreshing = false
        }
        
        viewModel.isLoading.observe(this) { isLoading ->
            binding.progressBar.visibility = if (isLoading) View.VISIBLE else View.GONE
        }
        
        viewModel.error.observe(this) { error ->
            error?.let {
                Toast.makeText(this, it, Toast.LENGTH_LONG).show()
            }
        }
    }
    
    private fun openChat(conversationId: Long?) {
        val intent = Intent(this, ChatActivity::class.java).apply {
            conversationId?.let { putExtra("CONVERSATION_ID", it) }
        }
        startActivity(intent)
    }
    
    private fun showDeleteDialog(conversation: Conversation) {
        AlertDialog.Builder(this)
            .setTitle("Supprimer la conversation")
            .setMessage("Êtes-vous sûr de vouloir supprimer cette conversation?")
            .setPositiveButton("Supprimer") { _, _ ->
                viewModel.deleteConversation(conversation.id)
            }
            .setNegativeButton("Annuler", null)
            .show()
    }
}
```

---

## 💬 Écran 2: Chat

### Layout XML (activity_chat.xml)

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
        android:clipToPadding="false"
        app:layoutManager="androidx.recyclerview.widget.LinearLayoutManager"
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
            android:maxLines="4"
            android:inputType="textMultiLine|textCapSentences" />
        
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

### Activity Kotlin

```kotlin
class ChatActivity : AppCompatActivity() {
    
    private lateinit var binding: ActivityChatBinding
    private lateinit var viewModel: ChatViewModel
    private lateinit var adapter: MessagesAdapter
    
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityChatBinding.inflate(layoutInflater)
        setContentView(binding.root)
        
        val conversationId = intent.getLongExtra("CONVERSATION_ID", -1L)
            .takeIf { it != -1L }
        
        setupViewModel(conversationId)
        setupRecyclerView()
        setupListeners()
        observeViewModel()
    }
    
    private fun setupViewModel(conversationId: Long?) {
        val userId = getUserId()
        viewModel = ViewModelProvider(
            this,
            ChatViewModelFactory(ChatBotRepository(RetrofitClient.api), userId)
        )[ChatViewModel::class.java]
        
        conversationId?.let {
            viewModel.loadConversation(it)
        }
    }
    
    private fun setupRecyclerView() {
        adapter = MessagesAdapter()
        binding.recyclerViewMessages.adapter = adapter
        
        // Auto-scroll vers le bas
        adapter.registerAdapterDataObserver(object : RecyclerView.AdapterDataObserver() {
            override fun onItemRangeInserted(positionStart: Int, itemCount: Int) {
                binding.recyclerViewMessages.scrollToPosition(adapter.itemCount - 1)
            }
        })
    }
    
    private fun setupListeners() {
        binding.buttonSend.setOnClickListener {
            sendMessage()
        }
        
        binding.editTextMessage.setOnEditorActionListener { _, actionId, _ ->
            if (actionId == EditorInfo.IME_ACTION_SEND) {
                sendMessage()
                true
            } else {
                false
            }
        }
    }
    
    private fun sendMessage() {
        val message = binding.editTextMessage.text.toString().trim()
        if (message.isNotEmpty()) {
            viewModel.sendMessage(message)
            binding.editTextMessage.text.clear()
            hideKeyboard()
        }
    }
    
    private fun observeViewModel() {
        viewModel.messages.observe(this) { messages ->
            adapter.submitList(messages)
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
    
    private fun hideKeyboard() {
        val imm = getSystemService(Context.INPUT_METHOD_SERVICE) as InputMethodManager
        imm.hideSoftInputFromWindow(binding.editTextMessage.windowToken, 0)
    }
}
```

---

## 🎨 Layouts des Messages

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
        android:textColor="@android:color/white"
        android:textSize="16sp"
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
        android:textColor="@android:color/black"
        android:textSize="16sp"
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

## 🎨 Drawables

### bg_message_user.xml

```xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <solid android:color="#2196F3" />
    <corners
        android:topLeftRadius="16dp"
        android:topRightRadius="16dp"
        android:bottomLeftRadius="16dp"
        android:bottomRightRadius="4dp" />
</shape>
```

### bg_message_assistant.xml

```xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <solid android:color="#F5F5F5" />
    <corners
        android:topLeftRadius="16dp"
        android:topRightRadius="16dp"
        android:bottomLeftRadius="4dp"
        android:bottomRightRadius="16dp" />
</shape>
```

---

## ✅ Checklist Rapide

### Setup (30 min)
- [ ] Ajouter dépendances Gradle
- [ ] Configurer Retrofit
- [ ] Créer les models
- [ ] Créer l'interface API

### Liste Conversations (2-3h)
- [ ] Créer layout activity_conversations_list.xml
- [ ] Créer layout item_conversation.xml
- [ ] Créer ConversationsAdapter
- [ ] Créer ConversationsViewModel
- [ ] Créer ConversationsListActivity

### Chat (3-4h)
- [ ] Créer layout activity_chat.xml
- [ ] Créer layouts item_message_user/assistant.xml
- [ ] Créer drawables bg_message_user/assistant.xml
- [ ] Créer MessagesAdapter
- [ ] Créer ChatViewModel
- [ ] Créer ChatActivity

### Tests (1-2h)
- [ ] Tester nouvelle conversation
- [ ] Tester envoi de messages
- [ ] Tester chargement conversations
- [ ] Tester suppression
- [ ] Tester gestion erreurs

**Total estimé: 2-3 jours** ⏱️

---

**Bon développement! 🚀**
