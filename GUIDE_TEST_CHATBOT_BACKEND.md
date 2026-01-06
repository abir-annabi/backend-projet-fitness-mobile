# 🧪 Guide de Test - ChatBot Backend

## 📋 Vue d'Ensemble

Ce guide permet de tester et vérifier le bon fonctionnement du ChatBot backend avant l'implémentation frontend.

---

## 🔧 Prérequis

### 1. Configuration OpenAI

**⚠️ IMPORTANT:** Le chatbot nécessite une clé API OpenAI valide.

```bash
# Windows
set OPENAI_API_KEY=votre-cle-api-openai

# Linux/Mac
export OPENAI_API_KEY="votre-cle-api-openai"
```

**Comment obtenir une clé API:**
1. Allez sur https://platform.openai.com/api-keys
2. Créez un compte ou connectez-vous
3. Cliquez sur "Create new secret key"
4. Copiez la clé (elle commence par `sk-`)
5. Configurez-la comme variable d'environnement

### 2. Base de Données

Vérifiez que PostgreSQL est démarré et accessible:
```properties
# application.properties
spring.datasource.url=jdbc:postgresql://localhost:5432/BDMobile
spring.datasource.username=postgres
spring.datasource.password=abir
```

### 3. Serveur Backend

Le serveur doit être démarré sur le port 8100:
```bash
./mvnw.cmd spring-boot:run
```

---

## 🧪 Tests des Endpoints

### Étape 1: Créer un Utilisateur de Test

```bash
# PowerShell/CMD
curl -X POST "http://localhost:8100/api/auth/register" ^
  -H "Content-Type: application/json" ^
  -d "{\"nom\":\"Test\",\"prenom\":\"User\",\"email\":\"test@example.com\",\"motDePasse\":\"password123\",\"age\":25,\"sexe\":\"HOMME\",\"poids\":70.0,\"taille\":175.0,\"niveauActivite\":\"MODEREE\",\"objectif\":\"MAINTIEN\"}"
```

**Réponse attendue:**
```json
{
  "message": "Utilisateur créé avec succès",
  "userId": 1
}
```

### Étape 2: Se Connecter

```bash
curl -X POST "http://localhost:8100/api/auth/login" ^
  -H "Content-Type: application/json" ^
  -d "{\"email\":\"test@example.com\",\"motDePasse\":\"password123\"}"
```

**Réponse attendue:**
```json
{
  "token": "eyJhbGciOiJIUzI1NiJ9...",
  "user": {
    "id": 1,
    "nom": "Test",
    "prenom": "User",
    "email": "test@example.com"
  }
}
```

**⚠️ Important:** Copiez le token pour les tests suivants!

### Étape 3: Tester l'Envoi d'un Message (Nouvelle Conversation)

```bash
curl -X POST "http://localhost:8100/api/chatbot/message/1" ^
  -H "Authorization: Bearer VOTRE_TOKEN_ICI" ^
  -H "Content-Type: application/json" ^
  -d "{\"conversationId\":null,\"message\":\"Bonjour, j'ai besoin de conseils nutritionnels\"}"
```

**Réponse attendue:**
```json
{
  "conversationId": 1,
  "userMessage": "Bonjour, j'ai besoin de conseils nutritionnels",
  "assistantMessage": "Bonjour! Je serais ravi de vous aider avec vos questions nutritionnelles. Pour vous donner les meilleurs conseils, pourriez-vous me dire quel est votre objectif principal? (perte de poids, prise de masse, maintien, etc.)",
  "timestamp": "2025-12-29T20:30:15"
}
```

### Étape 4: Continuer la Conversation

```bash
curl -X POST "http://localhost:8100/api/chatbot/message/1" ^
  -H "Authorization: Bearer VOTRE_TOKEN_ICI" ^
  -H "Content-Type: application/json" ^
  -d "{\"conversationId\":1,\"message\":\"Je veux perdre du poids sainement\"}"
```

### Étape 5: Récupérer les Conversations

```bash
curl -X GET "http://localhost:8100/api/chatbot/conversations/1" ^
  -H "Authorization: Bearer VOTRE_TOKEN_ICI"
```

**Réponse attendue:**
```json
[
  {
    "id": 1,
    "titre": "Bonjour, j'ai besoin de conseils...",
    "dateCreation": "2025-12-29T20:30:15",
    "derniereActivite": "2025-12-29T20:32:20",
    "messages": [
      {
        "id": 1,
        "role": "user",
        "contenu": "Bonjour, j'ai besoin de conseils nutritionnels",
        "timestamp": "2025-12-29T20:30:15"
      },
      {
        "id": 2,
        "role": "assistant",
        "contenu": "Bonjour! Je serais ravi de vous aider...",
        "timestamp": "2025-12-29T20:30:18"
      }
    ]
  }
]
```

### Étape 6: Récupérer une Conversation Spécifique

```bash
curl -X GET "http://localhost:8100/api/chatbot/conversation/1" ^
  -H "Authorization: Bearer VOTRE_TOKEN_ICI"
```

### Étape 7: Supprimer une Conversation

```bash
curl -X DELETE "http://localhost:8100/api/chatbot/conversation/1" ^
  -H "Authorization: Bearer VOTRE_TOKEN_ICI"
```

**Réponse attendue:**
```json
{
  "message": "Conversation supprimée avec succès"
}
```

---

## 🔍 Vérification de la Base de Données

### Connexion à PostgreSQL

```sql
-- Se connecter à la base de données
psql -h localhost -U postgres -d BDMobile

-- Vérifier les tables créées
\dt

-- Voir les conversations
SELECT * FROM conversations;

-- Voir les messages
SELECT * FROM messages;

-- Voir les messages d'une conversation avec détails
SELECT 
    c.titre,
    m.role,
    m.contenu,
    m.timestamp
FROM conversations c
JOIN messages m ON c.id = m.conversation_id
WHERE c.id = 1
ORDER BY m.timestamp;
```

---

## 🐛 Résolution des Problèmes Courants

### Problème 1: Erreur 500 "Utilisateur non trouvé"

**Cause:** L'utilisateur avec l'ID spécifié n'existe pas.

**Solution:**
1. Vérifiez que l'utilisateur a été créé avec succès
2. Utilisez le bon userId dans l'URL
3. Vérifiez en base de données: `SELECT * FROM users;`

### Problème 2: Erreur 401 "Unauthorized"

**Cause:** Token JWT invalide ou expiré.

**Solution:**
1. Reconnectez-vous pour obtenir un nouveau token
2. Vérifiez que le token est bien inclus dans le header Authorization
3. Format correct: `Authorization: Bearer votre_token`

### Problème 3: Erreur OpenAI "API Key not configured"

**Cause:** La clé API OpenAI n'est pas configurée.

**Solution:**
1. Configurez la variable d'environnement `OPENAI_API_KEY`
2. Redémarrez le serveur backend
3. Vérifiez les logs au démarrage

### Problème 4: Réponse "Mode simulation - Erreur OpenAI"

**Cause:** Problème avec l'appel à l'API OpenAI.

**Solutions possibles:**
1. Vérifiez votre clé API OpenAI
2. Vérifiez votre connexion internet
3. Vérifiez les quotas OpenAI sur votre compte
4. Regardez les logs détaillés du serveur

### Problème 5: Erreur de Base de Données

**Cause:** PostgreSQL non accessible.

**Solution:**
1. Vérifiez que PostgreSQL est démarré
2. Vérifiez les paramètres de connexion dans application.properties
3. Testez la connexion: `psql -h localhost -U postgres -d BDMobile`

---

## 📊 Tests de Performance

### Test de Charge Simple

```bash
# Envoyer plusieurs messages rapidement
for i in {1..5}; do
  curl -X POST "http://localhost:8100/api/chatbot/message/1" \
    -H "Authorization: Bearer VOTRE_TOKEN" \
    -H "Content-Type: application/json" \
    -d "{\"conversationId\":1,\"message\":\"Message test $i\"}" &
done
wait
```

### Mesure du Temps de Réponse

```bash
# Mesurer le temps de réponse
time curl -X POST "http://localhost:8100/api/chatbot/message/1" \
  -H "Authorization: Bearer VOTRE_TOKEN" \
  -H "Content-Type: application/json" \
  -d "{\"conversationId\":null,\"message\":\"Test de performance\"}"
```

**Temps attendu:** 2-5 secondes (dépend de l'API OpenAI)

---

## 🧪 Script de Test Automatisé

Créez un fichier `test-chatbot.sh` (Linux/Mac) ou `test-chatbot.bat` (Windows):

```bash
#!/bin/bash

echo "=== Test ChatBot Backend ==="

# Variables
BASE_URL="http://localhost:8100"
EMAIL="test@example.com"
PASSWORD="password123"

echo "1. Création utilisateur..."
REGISTER_RESPONSE=$(curl -s -X POST "$BASE_URL/api/auth/register" \
  -H "Content-Type: application/json" \
  -d "{\"nom\":\"Test\",\"prenom\":\"User\",\"email\":\"$EMAIL\",\"motDePasse\":\"$PASSWORD\",\"age\":25,\"sexe\":\"HOMME\",\"poids\":70.0,\"taille\":175.0,\"niveauActivite\":\"MODEREE\",\"objectif\":\"MAINTIEN\"}")

echo "Réponse: $REGISTER_RESPONSE"

echo "2. Connexion..."
LOGIN_RESPONSE=$(curl -s -X POST "$BASE_URL/api/auth/login" \
  -H "Content-Type: application/json" \
  -d "{\"email\":\"$EMAIL\",\"motDePasse\":\"$PASSWORD\"}")

echo "Réponse: $LOGIN_RESPONSE"

# Extraire le token (nécessite jq)
TOKEN=$(echo $LOGIN_RESPONSE | jq -r '.token')
USER_ID=$(echo $LOGIN_RESPONSE | jq -r '.user.id')

echo "Token: $TOKEN"
echo "User ID: $USER_ID"

echo "3. Envoi message..."
CHAT_RESPONSE=$(curl -s -X POST "$BASE_URL/api/chatbot/message/$USER_ID" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d "{\"conversationId\":null,\"message\":\"Bonjour, test automatique\"}")

echo "Réponse: $CHAT_RESPONSE"

echo "4. Liste conversations..."
CONVERSATIONS_RESPONSE=$(curl -s -X GET "$BASE_URL/api/chatbot/conversations/$USER_ID" \
  -H "Authorization: Bearer $TOKEN")

echo "Réponse: $CONVERSATIONS_RESPONSE"

echo "=== Test terminé ==="
```

---

## ✅ Checklist de Validation

### Backend Fonctionnel
- [ ] Serveur démarre sans erreur sur port 8100
- [ ] Base de données PostgreSQL accessible
- [ ] Tables `conversations` et `messages` créées automatiquement
- [ ] Variable d'environnement `OPENAI_API_KEY` configurée

### Endpoints API
- [ ] POST `/api/auth/register` - Création utilisateur
- [ ] POST `/api/auth/login` - Connexion utilisateur
- [ ] POST `/api/chatbot/message/{userId}` - Envoi message
- [ ] GET `/api/chatbot/conversations/{userId}` - Liste conversations
- [ ] GET `/api/chatbot/conversation/{conversationId}` - Détails conversation
- [ ] DELETE `/api/chatbot/conversation/{conversationId}` - Suppression

### Fonctionnalités ChatBot
- [ ] Création nouvelle conversation automatique
- [ ] Génération titre conversation automatique
- [ ] Sauvegarde messages utilisateur et assistant
- [ ] Appel API OpenAI fonctionnel
- [ ] Réponses contextuelles (historique conversation)
- [ ] Suppression conversation et messages en cascade

### Sécurité
- [ ] Authentification JWT requise
- [ ] Validation utilisateur propriétaire des conversations
- [ ] Clé API OpenAI sécurisée côté backend
- [ ] Gestion des erreurs appropriée

---

## 📝 Rapport de Test

Après avoir effectué tous les tests, documentez les résultats:

```
=== RAPPORT DE TEST CHATBOT ===
Date: [DATE]
Testeur: [NOM]

✅ SUCCÈS:
- Création utilisateur: OK
- Connexion: OK
- Envoi message nouvelle conversation: OK
- Envoi message conversation existante: OK
- Liste conversations: OK
- Détails conversation: OK
- Suppression conversation: OK
- Intégration OpenAI: OK

❌ ÉCHECS:
- [Lister les problèmes rencontrés]

📊 PERFORMANCE:
- Temps réponse moyen OpenAI: [X] secondes
- Temps réponse endpoints: [X] ms

💡 RECOMMANDATIONS:
- [Suggestions d'amélioration]

=== FIN RAPPORT ===
```

---

## 🚀 Prêt pour le Frontend

Une fois tous les tests validés, le backend ChatBot est **prêt pour l'intégration frontend**!

L'équipe frontend peut maintenant:
1. Utiliser la documentation complète fournie
2. Implémenter les interfaces utilisateur
3. Intégrer les 4 endpoints API
4. Tester avec des utilisateurs réels

**Bon développement! 🎉**