# 📦 Code Complet ChatBot Backend

Ce document contient **TOUT le code** nécessaire pour implémenter le chatbot côté backend.

---

## 📁 Structure des Fichiers

```
src/main/java/com/project/api/
├── entity/
│   ├── Conversation.java
│   └── Message.java
├── dto/
│   ├── ChatRequest.java
│   ├── ChatResponse.java
│   ├── MessageDTO.java
│   └── ConversationResponse.java
├── repository/
│   ├── ConversationRepository.java
│   └── MessageRepository.java
├── service/
│   └── ChatBotService.java
└── controller/
    └── ChatBotController.java

src/main/resources/
└── application.properties (ajout configuration OpenAI)
```

---

## 1️⃣ ENTITÉS (entity/)

### Conversation.java

```java
package com.project.api.entity;

import jakarta.persistence.*;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "conversations")
public class Conversation {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @ManyToOne
    @JoinColumn(name = "user_id", nullable = false)
    private User user;
    
    @Column(nullable = false)
    private String titre;
    
    @Column(name = "date_creation", nullable = false)
    private LocalDateTime dateCreation;
    
    @Column(name = "derniere_activite")
    private LocalDateTime derniereActivite;
    
    @OneToMany(mappedBy = "conversation", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<Message> messages = new ArrayList<>();
    
    // Constructeurs
    public Conversation() {
        this.dateCreation = LocalDateTime.now();
        this.derniereActivite = LocalDateTime.now();
    }
    
    public Conversation(User user, String titre) {
        this();
        this.user = user;
        this.titre = titre;
    }
    
    // Getters et Setters
    public Long getId() {
        return id;
    }
    
    public void setId(Long id) {
        this.id = id;
    }
    
    public User getUser() {
        return user;
    }
    
    public void setUser(User user) {
        this.user = user;
    }
    
    public String getTitre() {
        return titre;
    }
    
    public void setTitre(String titre) {
        this.titre = titre;
    }
    
    public LocalDateTime getDateCreation() {
        return dateCreation;
    }
    
    public void setDateCreation(LocalDateTime dateCreation) {
        this.dateCreation = dateCreation;
    }
    
    public LocalDateTime getDerniereActivite() {
        return derniereActivite;
    }
    
    public void setDerniereActivite(LocalDateTime derniereActivite) {
        this.derniereActivite = derniereActivite;
    }
    
    public List<Message> getMessages() {
        return messages;
    }
    
    public void setMessages(List<Message> messages) {
        this.messages = messages;
    }
}
```

### Message.java

```java
package com.project.api.entity;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "messages")
public class Message {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @ManyToOne
    @JoinColumn(name = "conversation_id", nullable = false)
    private Conversation conversation;
    
    @Column(nullable = false)
    private String role; // "user" ou "assistant"
    
    @Column(columnDefinition = "TEXT", nullable = false)
    private String contenu;
    
    @Column(nullable = false)
    private LocalDateTime timestamp;
    
    // Constructeurs
    public Message() {
        this.timestamp = LocalDateTime.now();
    }
    
    public Message(Conversation conversation, String role, String contenu) {
        this();
        this.conversation = conversation;
        this.role = role;
        this.contenu = contenu;
    }
    
    // Getters et Setters
    public Long getId() {
        return id;
    }
    
    public void setId(Long id) {
        this.id = id;
    }
    
    public Conversation getConversation() {
        return conversation;
    }
    
    public void setConversation(Conversation conversation) {
        this.conversation = conversation;
    }
    
    public String getRole() {
        return role;
    }
    
    public void setRole(String role) {
        this.role = role;
    }
    
    public String getContenu() {
        return contenu;
    }
    
    public void setContenu(String contenu) {
        this.contenu = contenu;
    }
    
    public LocalDateTime getTimestamp() {
        return timestamp;
    }
    
    public void setTimestamp(LocalDateTime timestamp) {
        this.timestamp = timestamp;
    }
}
```

---

## 2️⃣ DTOs (dto/)

### ChatRequest.java

```java
package com.project.api.dto;

public class ChatRequest {
    private Long conversationId;
    private String message;
    
    public ChatRequest() {
    }
    
    public ChatRequest(Long conversationId, String message) {
        this.conversationId = conversationId;
        this.message = message;
    }
    
    public Long getConversationId() {
        return conversationId;
    }
    
    public void setConversationId(Long conversationId) {
        this.conversationId = conversationId;
    }
    
    public String getMessage() {
        return message;
    }
    
    public void setMessage(String message) {
        this.message = message;
    }
}
```

### ChatResponse.java

```java
package com.project.api.dto;

public class ChatResponse {
    private Long conversationId;
    private String userMessage;
    private String assistantMessage;
    private String timestamp;
    
    public ChatResponse() {
    }
    
    public ChatResponse(Long conversationId, String userMessage, String assistantMessage, String timestamp) {
        this.conversationId = conversationId;
        this.userMessage = userMessage;
        this.assistantMessage = assistantMessage;
        this.timestamp = timestamp;
    }
    
    public Long getConversationId() {
        return conversationId;
    }
    
    public void setConversationId(Long conversationId) {
        this.conversationId = conversationId;
    }
    
    public String getUserMessage() {
        return userMessage;
    }
    
    public void setUserMessage(String userMessage) {
        this.userMessage = userMessage;
    }
    
    public String getAssistantMessage() {
        return assistantMessage;
    }
    
    public void setAssistantMessage(String assistantMessage) {
        this.assistantMessage = assistantMessage;
    }
    
    public String getTimestamp() {
        return timestamp;
    }
    
    public void setTimestamp(String timestamp) {
        this.timestamp = timestamp;
    }
}
```

### MessageDTO.java

```java
package com.project.api.dto;

public class MessageDTO {
    private Long id;
    private String role;
    private String contenu;
    private String timestamp;
    
    public MessageDTO() {
    }
    
    public MessageDTO(Long id, String role, String contenu, String timestamp) {
        this.id = id;
        this.role = role;
        this.contenu = contenu;
        this.timestamp = timestamp;
    }
    
    public Long getId() {
        return id;
    }
    
    public void setId(Long id) {
        this.id = id;
    }
    
    public String getRole() {
        return role;
    }
    
    public void setRole(String role) {
        this.role = role;
    }
    
    public String getContenu() {
        return contenu;
    }
    
    public void setContenu(String contenu) {
        this.contenu = contenu;
    }
    
    public String getTimestamp() {
        return timestamp;
    }
    
    public void setTimestamp(String timestamp) {
        this.timestamp = timestamp;
    }
}
```

### ConversationResponse.java

```java
package com.project.api.dto;

import java.util.List;

public class ConversationResponse {
    private Long id;
    private String titre;
    private String dateCreation;
    private String derniereActivite;
    private List<MessageDTO> messages;
    
    public ConversationResponse() {
    }
    
    public Long getId() {
        return id;
    }
    
    public void setId(Long id) {
        this.id = id;
    }
    
    public String getTitre() {
        return titre;
    }
    
    public void setTitre(String titre) {
        this.titre = titre;
    }
    
    public String getDateCreation() {
        return dateCreation;
    }
    
    public void setDateCreation(String dateCreation) {
        this.dateCreation = dateCreation;
    }
    
    public String getDerniereActivite() {
        return derniereActivite;
    }
    
    public void setDerniereActivite(String derniereActivite) {
        this.derniereActivite = derniereActivite;
    }
    
    public List<MessageDTO> getMessages() {
        return messages;
    }
    
    public void setMessages(List<MessageDTO> messages) {
        this.messages = messages;
    }
}
```

---

## 3️⃣ REPOSITORIES (repository/)

### ConversationRepository.java

```java
package com.project.api.repository;

import com.project.api.entity.Conversation;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ConversationRepository extends JpaRepository<Conversation, Long> {
    List<Conversation> findByUserIdOrderByDerniereActiviteDesc(Long userId);
}
```

### MessageRepository.java

```java
package com.project.api.repository;

import com.project.api.entity.Message;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface MessageRepository extends JpaRepository<Message, Long> {
    List<Message> findByConversationIdOrderByTimestampAsc(Long conversationId);
}
```

---

## 4️⃣ SERVICE (service/)

### ChatBotService.java

```java
package com.project.api.service;

import com.project.api.dto.*;
import com.project.api.entity.Conversation;
import com.project.api.entity.Message;
import com.project.api.entity.User;
import com.project.api.repository.ConversationRepository;
import com.project.api.repository.MessageRepository;
import com.project.api.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.client.RestTemplate;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.*;
import java.util.stream.Collectors;

@Service
public class ChatBotService {
    
    @Value("${openai.api.key}")
    private String apiKey;
    
    @Value("${openai.model}")
    private String model;
    
    @Value("${openai.max.tokens}")
    private Integer maxTokens;
    
    @Value("${openai.temperature}")
    private Double temperature;
    
    private final ConversationRepository conversationRepository;
    private final MessageRepository messageRepository;
    private final UserRepository userRepository;
    private final RestTemplate restTemplate;
    
    @Autowired
    public ChatBotService(ConversationRepository conversationRepository,
                         MessageRepository messageRepository,
                         UserRepository userRepository) {
        this.conversationRepository = conversationRepository;
        this.messageRepository = messageRepository;
        this.userRepository = userRepository;
        this.restTemplate = new RestTemplate();
    }
    
    @Transactional
    public ChatResponse sendMessage(Long userId, ChatRequest request) {
        User user = userRepository.findById(userId)
            .orElseThrow(() -> new RuntimeException("Utilisateur non trouvé"));
        
        Conversation conversation;
        
        if (request.getConversationId() == null) {
            // Nouvelle conversation
            String titre = genererTitre(request.getMessage());
            conversation = new Conversation(user, titre);
            conversation = conversationRepository.save(conversation);
        } else {
            // Conversation existante
            conversation = conversationRepository.findById(request.getConversationId())
                .orElseThrow(() -> new RuntimeException("Conversation non trouvée"));
        }
        
        // Sauvegarder le message de l'utilisateur
        Message userMessage = new Message(conversation, "user", request.getMessage());
        messageRepository.save(userMessage);
        
        // Récupérer l'historique de la conversation
        List<Message> historique = messageRepository.findByConversationIdOrderByTimestampAsc(conversation.getId());
        
        // Appeler OpenAI
        String reponseIA = appellerOpenAI(historique);
        
        // Sauvegarder la réponse de l'assistant
        Message assistantMessage = new Message(conversation, "assistant", reponseIA);
        messageRepository.save(assistantMessage);
        
        // Mettre à jour la dernière activité
        conversation.setDerniereActivite(LocalDateTime.now());
        conversationRepository.save(conversation);
        
        return new ChatResponse(
            conversation.getId(),
            request.getMessage(),
            reponseIA,
            LocalDateTime.now().format(DateTimeFormatter.ISO_LOCAL_DATE_TIME)
        );
    }
    
    @SuppressWarnings("unchecked")
    private String appellerOpenAI(List<Message> historique) {
        try {
            String url = "https://api.openai.com/v1/chat/completions";
            
            // Construire les headers
            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_JSON);
            headers.setBearerAuth(apiKey);
            
            // Construire la liste des messages
            List<Map<String, String>> messages = new ArrayList<>();
            
            // Message système
            Map<String, String> systemMessage = new HashMap<>();
            systemMessage.put("role", "system");
            systemMessage.put("content", 
                "Tu es un assistant virtuel spécialisé en santé, nutrition et fitness. " +
                "Tu aides les utilisateurs avec leurs programmes de santé, leurs questions sur la nutrition, " +
                "les exercices physiques et le bien-être général. Réponds de manière claire, encourageante et professionnelle.");
            messages.add(systemMessage);
            
            // Ajouter l'historique
            for (Message msg : historique) {
                Map<String, String> message = new HashMap<>();
                message.put("role", msg.getRole());
                message.put("content", msg.getContenu());
                messages.add(message);
            }
            
            // Construire le body
            Map<String, Object> requestBody = new HashMap<>();
            requestBody.put("model", model);
            requestBody.put("messages", messages);
            requestBody.put("max_tokens", maxTokens);
            requestBody.put("temperature", temperature);
            
            HttpEntity<Map<String, Object>> entity = new HttpEntity<>(requestBody, headers);
            
            // Appeler l'API
            ResponseEntity<Map> response = restTemplate.exchange(
                url,
                HttpMethod.POST,
                entity,
                Map.class
            );
            
            // Extraire la réponse
            if (response.getBody() != null && response.getBody().containsKey("choices")) {
                List<Map<String, Object>> choices = (List<Map<String, Object>>) response.getBody().get("choices");
                if (!choices.isEmpty()) {
                    Map<String, Object> firstChoice = choices.get(0);
                    Map<String, String> message = (Map<String, String>) firstChoice.get("message");
                    return message.get("content");
                }
            }
            
            return "Désolé, je n'ai pas pu générer une réponse.";
            
        } catch (Exception e) {
            System.err.println("Erreur lors de l'appel à OpenAI: " + e.getMessage());
            e.printStackTrace();
            return "Désolé, je rencontre un problème technique. Veuillez réessayer plus tard.";
        }
    }
    
    private String genererTitre(String premierMessage) {
        if (premierMessage.length() > 50) {
            return premierMessage.substring(0, 47) + "...";
        }
        return premierMessage;
    }
    
    public List<ConversationResponse> getConversations(Long userId) {
        List<Conversation> conversations = conversationRepository.findByUserIdOrderByDerniereActiviteDesc(userId);
        
        return conversations.stream().map(conv -> {
            ConversationResponse response = new ConversationResponse();
            response.setId(conv.getId());
            response.setTitre(conv.getTitre());
            response.setDateCreation(conv.getDateCreation().format(DateTimeFormatter.ISO_LOCAL_DATE_TIME));
            response.setDerniereActivite(conv.getDerniereActivite().format(DateTimeFormatter.ISO_LOCAL_DATE_TIME));
            
            List<MessageDTO> messagesDTO = conv.getMessages().stream().map(msg -> 
                new MessageDTO(
                    msg.getId(),
                    msg.getRole(),
                    msg.getContenu(),
                    msg.getTimestamp().format(DateTimeFormatter.ISO_LOCAL_DATE_TIME)
                )
            ).collect(Collectors.toList());
            
            response.setMessages(messagesDTO);
            return response;
        }).collect(Collectors.toList());
    }
    
    public ConversationResponse getConversation(Long conversationId) {
        Conversation conv = conversationRepository.findById(conversationId)
            .orElseThrow(() -> new RuntimeException("Conversation non trouvée"));
        
        ConversationResponse response = new ConversationResponse();
        response.setId(conv.getId());
        response.setTitre(conv.getTitre());
        response.setDateCreation(conv.getDateCreation().format(DateTimeFormatter.ISO_LOCAL_DATE_TIME));
        response.setDerniereActivite(conv.getDerniereActivite().format(DateTimeFormatter.ISO_LOCAL_DATE_TIME));
        
        List<MessageDTO> messagesDTO = conv.getMessages().stream().map(msg -> 
            new MessageDTO(
                msg.getId(),
                msg.getRole(),
                msg.getContenu(),
                msg.getTimestamp().format(DateTimeFormatter.ISO_LOCAL_DATE_TIME)
            )
        ).collect(Collectors.toList());
        
        response.setMessages(messagesDTO);
        return response;
    }
    
    @Transactional
    public void deleteConversation(Long conversationId) {
        conversationRepository.deleteById(conversationId);
    }
}
```

---

## 5️⃣ CONTROLLER (controller/)

### ChatBotController.java

```java
package com.project.api.controller;

import com.project.api.dto.ChatRequest;
import com.project.api.dto.ChatResponse;
import com.project.api.dto.ConversationResponse;
import com.project.api.dto.MessageResponse;
import com.project.api.service.ChatBotService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/chatbot")
@CrossOrigin(origins = "*")
public class ChatBotController {
    
    private final ChatBotService chatBotService;
    
    @Autowired
    public ChatBotController(ChatBotService chatBotService) {
        this.chatBotService = chatBotService;
    }
    
    @PostMapping("/message/{userId}")
    public ResponseEntity<?> sendMessage(@PathVariable Long userId, @RequestBody ChatRequest request) {
        try {
            ChatResponse response = chatBotService.sendMessage(userId, request);
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(new MessageResponse(e.getMessage()));
        }
    }
    
    @GetMapping("/conversations/{userId}")
    public ResponseEntity<?> getConversations(@PathVariable Long userId) {
        try {
            List<ConversationResponse> conversations = chatBotService.getConversations(userId);
            return ResponseEntity.ok(conversations);
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(new MessageResponse(e.getMessage()));
        }
    }
    
    @GetMapping("/conversation/{conversationId}")
    public ResponseEntity<?> getConversation(@PathVariable Long conversationId) {
        try {
            ConversationResponse conversation = chatBotService.getConversation(conversationId);
            return ResponseEntity.ok(conversation);
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(new MessageResponse(e.getMessage()));
        }
    }
    
    @DeleteMapping("/conversation/{conversationId}")
    public ResponseEntity<?> deleteConversation(@PathVariable Long conversationId) {
        try {
            chatBotService.deleteConversation(conversationId);
            return ResponseEntity.ok(new MessageResponse("Conversation supprimée avec succès"));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(new MessageResponse(e.getMessage()));
        }
    }
}
```

---

## 6️⃣ CONFIGURATION

### application.properties (AJOUTER à la fin)

```properties
# OpenAI Configuration
openai.api.key=${OPENAI_API_KEY:VOTRE_NOUVELLE_CLE_ICI}
openai.model=gpt-3.5-turbo
openai.max.tokens=500
openai.temperature=0.7
```

⚠️ **IMPORTANT:** Remplacez `VOTRE_NOUVELLE_CLE_ICI` par votre vraie clé API OpenAI!

---

## 7️⃣ TABLES SQL (Créées automatiquement)

Les tables seront créées automatiquement par Hibernate, mais voici le schéma:

```sql
-- Table conversations
CREATE TABLE conversations (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id),
    titre VARCHAR(255) NOT NULL,
    date_creation TIMESTAMP NOT NULL,
    derniere_activite TIMESTAMP
);

-- Table messages
CREATE TABLE messages (
    id BIGSERIAL PRIMARY KEY,
    conversation_id BIGINT NOT NULL REFERENCES conversations(id) ON DELETE CASCADE,
    role VARCHAR(50) NOT NULL,
    contenu TEXT NOT NULL,
    timestamp TIMESTAMP NOT NULL
);

-- Index pour performance
CREATE INDEX idx_conversations_user_id ON conversations(user_id);
CREATE INDEX idx_conversations_derniere_activite ON conversations(derniere_activite DESC);
CREATE INDEX idx_messages_conversation_id ON messages(conversation_id);
CREATE INDEX idx_messages_timestamp ON messages(timestamp);
```

---

## 8️⃣ COMPILATION ET DÉMARRAGE

### Étape 1: Compiler
```bash
./mvnw.cmd clean compile
```

### Étape 2: Démarrer
```bash
./mvnw.cmd spring-boot:run
```

### Étape 3: Tester
```bash
curl -X POST "http://localhost:8091/api/chatbot/message/1" \
  -H "Authorization: Bearer VOTRE_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"conversationId": null, "message": "Bonjour"}'
```

---

## 9️⃣ ENDPOINTS DISPONIBLES

| Méthode | Endpoint | Description |
|---------|----------|-------------|
| POST | `/api/chatbot/message/{userId}` | Envoyer un message |
| GET | `/api/chatbot/conversations/{userId}` | Liste des conversations |
| GET | `/api/chatbot/conversation/{conversationId}` | Détails d'une conversation |
| DELETE | `/api/chatbot/conversation/{conversationId}` | Supprimer une conversation |

---

## 🔟 CHECKLIST D'IMPLÉMENTATION

- [ ] Copier tous les fichiers Java dans les bons packages
- [ ] Ajouter la configuration OpenAI dans application.properties
- [ ] Créer une nouvelle clé API OpenAI
- [ ] Configurer la clé API
- [ ] Compiler le projet
- [ ] Démarrer le serveur
- [ ] Vérifier que les tables sont créées
- [ ] Tester avec Postman
- [ ] Implémenter le frontend

---

## ✅ RÉSUMÉ

**Fichiers créés:** 11 fichiers Java + 1 configuration

**Lignes de code:** ~800 lignes

**Temps d'implémentation:** 15-30 minutes

**Prêt à utiliser:** OUI ✅

---

**Bon développement! 🚀**
