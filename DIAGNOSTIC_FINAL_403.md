# Diagnostic Final - Erreur 403

## Situation actuelle

### ✅ Ce qui fonctionne
- `GET /api/plats` → 200 OK
- `GET /api/programmes/mes-programmes?userId=1` → 200 OK
- Token JWT validé avec succès par le backend

### ❌ Ce qui ne fonctionne pas
- `GET /api/programmes` → 403 Forbidden

## Analyse

### Logs Backend
```
Token is valid!
========================
```

**MAIS** les logs suivants ne s'affichent PAS:
- `Authentication set in SecurityContext`
- `Authentication object: ...`
- `=== ProgrammeController.getAllProgrammes ===`

### Conclusion
Le serveur qui tourne actuellement sur le port **8089** est une **ANCIENNE VERSION** du code qui:
1. N'a PAS l'endpoint `@GetMapping` pour `/api/programmes`
2. N'a PAS les logs de debug que nous avons ajoutés

## Solution

### Étape 1: Arrêter l'ancien serveur

Le serveur tourne sur le port 8089. Il faut l'arrêter:

**Option A: Depuis Spring Tool Suite**
- Allez dans l'onglet "Console"
- Cliquez sur le bouton rouge "Terminate" (carré rouge)

**Option B: Depuis le terminal**
```powershell
# Trouver le processus
Get-NetTCPConnection -LocalPort 8089 | Select-Object -ExpandProperty OwningProcess

# Arrêter le processus (remplacez XXXX par le PID)
Stop-Process -Id XXXX -Force
```

**Option C: Depuis le gestionnaire des tâches**
- Ouvrez le Gestionnaire des tâches (Ctrl+Shift+Esc)
- Cherchez "java.exe" ou "javaw.exe"
- Clic droit → Arrêter le processus

### Étape 2: Vérifier application.properties

Assurez-vous que le port est correct:

```properties
server.port=8089
```

Ou changez pour un autre port si nécessaire:

```properties
server.port=8086
```

### Étape 3: Recompiler le projet

```bash
./mvnw.cmd clean compile
```

### Étape 4: Redémarrer le serveur

```bash
./mvnw.cmd spring-boot:run
```

### Étape 5: Vérifier les logs au démarrage

Vous devriez voir:
```
Tomcat initialized with port 8089 (http)
...
Started SecurityApplication in X.XXX seconds
```

### Étape 6: Tester avec le frontend

Le frontend devrait maintenant recevoir 200 OK pour `/api/programmes`.

## Pourquoi /mes-programmes fonctionne mais pas /programmes?

### Théorie 1: L'endpoint /programmes n'existe pas dans l'ancienne version

L'ancien code n'avait probablement PAS l'endpoint:
```java
@GetMapping  // ← Cet endpoint n'existait pas
public ResponseEntity<?> getAllProgrammes() { ... }
```

Donc Spring Security retourne 403 car:
1. L'endpoint n'existe pas
2. Spring Security bloque toutes les requêtes non autorisées vers des endpoints inexistants

### Théorie 2: Problème de configuration Spring Security

Dans l'ancienne version, il y avait peut-être une configuration comme:
```java
.requestMatchers("/api/programmes").hasRole("ADMIN")  // ← Nécessite rôle ADMIN
.requestMatchers("/api/programmes/**").authenticated() // ← Nécessite juste authentification
```

Cela expliquerait pourquoi:
- `/api/programmes` → 403 (nécessite rôle ADMIN)
- `/api/programmes/mes-programmes` → 200 (nécessite juste authentification)

## Vérification rapide

### Test 1: Vérifier quel serveur tourne

```bash
curl http://localhost:8089/actuator/info
```

Ou ouvrez dans le navigateur:
```
http://localhost:8089/api/plats
```

### Test 2: Vérifier les endpoints disponibles

Ajoutez temporairement dans application.properties:
```properties
management.endpoints.web.exposure.include=mappings
```

Puis visitez:
```
http://localhost:8089/actuator/mappings
```

Cela listera tous les endpoints disponibles.

### Test 3: Tester directement avec curl

```bash
# Avec le token
curl -X GET "http://localhost:8089/api/programmes" \
  -H "Authorization: Bearer eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJhYmlyQGdtYWlsLmNvbSIsImlhdCI6MTc2NDQwOTg0OSwiZXhwIjoxNzY0NDk2MjQ5fQ.LgsbxhmNEehiPgUOiKa9qLc6AnF6e3vT_ItTKf4u-pg"
```

## Solution temporaire pour le frontend

Si vous ne pouvez pas redémarrer le backend maintenant, modifiez le frontend pour utiliser l'endpoint qui fonctionne:

**Au lieu de:**
```kotlin
GET /api/programmes
```

**Utilisez:**
```kotlin
GET /api/programmes/mes-programmes?userId=${userId}
```

Mais cette solution n'est pas idéale car `/mes-programmes` retourne les programmes de l'utilisateur, pas tous les programmes disponibles.

## Solution définitive

### 1. Arrêter TOUS les serveurs Java

```powershell
Get-Process java,javaw -ErrorAction SilentlyContinue | Stop-Process -Force
```

### 2. Nettoyer le projet

```bash
./mvnw.cmd clean
```

### 3. Recompiler

```bash
./mvnw.cmd compile
```

### 4. Vérifier que le code est à jour

Ouvrez `ProgrammeController.java` et vérifiez que vous avez:

```java
@GetMapping
public ResponseEntity<?> getAllProgrammes(
        @RequestHeader(value = "Authorization", required = false) String authHeader,
        org.springframework.security.core.Authentication authentication) {
    System.out.println("=== ProgrammeController.getAllProgrammes ===");
    // ...
}
```

### 5. Redémarrer

```bash
./mvnw.cmd spring-boot:run
```

### 6. Vérifier les logs

Quand vous testez `/api/programmes`, vous devriez voir:
```
=== JWT Filter Debug ===
Request URI: /api/programmes
...
Token is valid!
Authentication set in SecurityContext
=== ProgrammeController.getAllProgrammes ===
```

Si vous ne voyez PAS ces logs, c'est que le mauvais code tourne encore.

## Checklist finale

- [ ] Arrêter tous les serveurs Java
- [ ] Vérifier que le port 8089 est libre
- [ ] Nettoyer le projet (`mvnw clean`)
- [ ] Recompiler (`mvnw compile`)
- [ ] Vérifier le code source de ProgrammeController
- [ ] Redémarrer le serveur
- [ ] Vérifier les logs au démarrage
- [ ] Tester avec le frontend
- [ ] Vérifier que les logs de debug s'affichent

## Si le problème persiste

Si après tout cela le problème persiste, il y a probablement un problème avec Spring Security qui bloque l'endpoint `/api/programmes` spécifiquement.

Dans ce cas, ajoutez temporairement dans `SecurityConfig.java`:

```java
.authorizeHttpRequests(auth -> auth
    .requestMatchers("/api/auth/**").permitAll()
    .requestMatchers("/api/programmes").permitAll()  // ← Ajouter cette ligne temporairement
    .anyRequest().authenticated()
)
```

Cela permettra de tester si le problème vient de Spring Security ou d'autre chose.
