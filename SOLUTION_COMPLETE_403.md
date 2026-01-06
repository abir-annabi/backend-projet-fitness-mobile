# Solution Complète - Erreur 403 Backend

## ✅ Vérifications Effectuées

### 1. SecurityConfig.java
```java
.authorizeHttpRequests(auth -> auth
    .requestMatchers("/api/auth/**").permitAll()
    .anyRequest().authenticated()  // ✅ Correct - Pas de restriction de rôle
)
```
**Statut:** ✅ CORRECT - Tous les endpoints authentifiés sont autorisés

### 2. ProgrammeController.java
```java
@GetMapping
public ResponseEntity<?> getAllProgrammes(...) {
    // ✅ Pas de @PreAuthorize restrictif
}
```
**Statut:** ✅ CORRECT - Pas d'annotation restrictive

### 3. Le Vrai Problème

Le serveur qui tourne actuellement est une **ANCIENNE VERSION** qui:
- N'a PAS l'endpoint `@GetMapping` pour `/api/programmes`
- N'a PAS les logs de debug ajoutés
- Utilise peut-être une configuration différente

## 🔧 Solution Étape par Étape

### Étape 1: Arrêter TOUS les serveurs Java

**Option A: PowerShell**
```powershell
Get-Process java,javaw -ErrorAction SilentlyContinue | Stop-Process -Force
```

**Option B: CMD**
```cmd
taskkill /F /IM java.exe
taskkill /F /IM javaw.exe
```

**Option C: Gestionnaire des tâches**
- Ctrl+Shift+Esc
- Chercher "java.exe" ou "javaw.exe"
- Terminer tous les processus

### Étape 2: Vérifier que les ports sont libres

```powershell
# Vérifier le port 8089
Get-NetTCPConnection -LocalPort 8089 -ErrorAction SilentlyContinue

# Si un processus utilise encore le port
Get-NetTCPConnection -LocalPort 8089 | Select-Object -ExpandProperty OwningProcess | ForEach-Object { Stop-Process -Id $_ -Force }
```

### Étape 3: Nettoyer le projet

```bash
./mvnw.cmd clean
```

### Étape 4: Recompiler

```bash
./mvnw.cmd compile
```

### Étape 5: Vérifier le port dans application.properties

```properties
server.port=8089
```

### Étape 6: Redémarrer le serveur

```bash
./mvnw.cmd spring-boot:run
```

### Étape 7: Vérifier les logs au démarrage

Vous devriez voir:
```
Tomcat initialized with port 8089 (http)
...
Started SecurityApplication in X.XXX seconds
```

### Étape 8: Tester l'endpoint

```bash
curl -X GET "http://localhost:8089/api/programmes" \
  -H "Authorization: Bearer eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJhYmlyQGdtYWlsLmNvbSIsImlhdCI6MTc2NDQwOTg0OSwiZXhwIjoxNzY0NDk2MjQ5fQ.LgsbxhmNEehiPgUOiKa9qLc6AnF6e3vT_ItTKf4u-pg"
```

**Logs attendus:**
```
=== JWT Filter Debug ===
Request URI: /api/programmes
Authorization Header: Bearer eyJ...
Token is valid!
Authentication set in SecurityContext
=== ProgrammeController.getAllProgrammes ===
User: abir@gmail.com
Is authenticated: true
```

## 🐛 Si le problème persiste

### Solution Temporaire: Désactiver la sécurité pour /api/programmes

Dans `SecurityConfig.java`:

```java
@Bean
public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
    http
        .csrf(csrf -> csrf.disable())
        .authorizeHttpRequests(auth -> auth
            .requestMatchers("/api/auth/**").permitAll()
            .requestMatchers("/api/programmes/**").permitAll()  // ← TEMPORAIRE
            .anyRequest().authenticated()
        )
        .sessionManagement(session -> session
            .sessionCreationPolicy(SessionCreationPolicy.STATELESS)
        )
        .authenticationProvider(authenticationProvider())
        .addFilterBefore(jwtAuthFilter, UsernamePasswordAuthenticationFilter.class);
    
    return http.build();
}
```

⚠️ **ATTENTION:** Cette solution désactive la sécurité pour tous les endpoints `/api/programmes/**`. À utiliser UNIQUEMENT pour tester!

## 📋 Checklist Complète

- [ ] Arrêter tous les serveurs Java
- [ ] Vérifier que le port 8089 est libre
- [ ] Nettoyer le projet (`mvnw clean`)
- [ ] Recompiler (`mvnw compile`)
- [ ] Vérifier application.properties (port 8089)
- [ ] Redémarrer le serveur
- [ ] Vérifier les logs au démarrage
- [ ] Tester avec curl ou Postman
- [ ] Vérifier que les logs de debug s'affichent
- [ ] Tester avec le frontend Android

## 🔍 Diagnostic Avancé

### Vérifier les endpoints disponibles

Ajoutez dans `application.properties`:
```properties
management.endpoints.web.exposure.include=mappings
spring.boot.admin.client.enabled=false
```

Puis visitez:
```
http://localhost:8089/actuator/mappings
```

Cherchez dans la réponse:
```json
{
  "handler": "com.project.api.controller.ProgrammeController#getAllProgrammes(...)",
  "predicate": "{GET [/api/programmes]}"
}
```

Si cet endpoint n'apparaît PAS, c'est que le code n'est pas à jour.

### Vérifier la version du code qui tourne

Ajoutez un endpoint de test dans `ProgrammeController.java`:

```java
@GetMapping("/version")
public ResponseEntity<String> getVersion() {
    return ResponseEntity.ok("Version: 2.0 - " + LocalDateTime.now());
}
```

Recompilez et testez:
```bash
curl http://localhost:8089/api/programmes/version
```

Si vous obtenez 404, c'est que l'ancien code tourne encore.

## 💡 Pourquoi /mes-programmes fonctionne mais pas /programmes?

### Explication

1. **`/api/programmes/mes-programmes`** existe dans l'ancienne ET la nouvelle version
2. **`/api/programmes`** (sans rien après) n'existe QUE dans la nouvelle version

Quand Spring Security reçoit une requête vers un endpoint qui n'existe pas:
- Il retourne 403 Forbidden (pas 404 Not Found)
- C'est un comportement de sécurité pour ne pas révéler quels endpoints existent

### Preuve

Les logs backend montrent:
```
Token is valid!
========================
```

Mais NE montrent PAS:
```
=== ProgrammeController.getAllProgrammes ===
```

Cela prouve que le controller n'est JAMAIS appelé, donc l'endpoint n'existe pas dans le code qui tourne.

## 🎯 Solution Définitive

### Script de Redémarrage Complet

Créez un fichier `restart-backend.bat`:

```batch
@echo off
echo ========================================
echo Redemarrage complet du backend
echo ========================================
echo.

echo 1. Arret de tous les serveurs Java...
taskkill /F /IM java.exe 2>nul
taskkill /F /IM javaw.exe 2>nul
timeout /t 2 /nobreak >nul

echo 2. Nettoyage du projet...
call mvnw.cmd clean

echo 3. Compilation...
call mvnw.cmd compile

echo 4. Demarrage du serveur...
start "Backend Server" cmd /k "mvnw.cmd spring-boot:run"

echo.
echo ========================================
echo Serveur en cours de demarrage...
echo Attendez 30 secondes puis testez
echo ========================================
pause
```

Exécutez ce script, attendez 30 secondes, puis testez.

## 📱 Test avec le Frontend Android

Une fois le backend redémarré:

1. Ouvrez l'app Android
2. Naviguez vers l'écran des programmes
3. Vérifiez les logs Logcat:
```
--> GET http://10.0.2.2:8089/api/programmes
<-- 200 http://10.0.2.2:8089/api/programmes
```

4. Vérifiez les logs backend:
```
=== JWT Filter Debug ===
Token is valid!
=== ProgrammeController.getAllProgrammes ===
User: abir@gmail.com
```

Si vous voyez ces logs, le problème est résolu! ✅

## 🚨 Si Rien ne Fonctionne

En dernier recours, créez un nouveau endpoint de test qui ne nécessite PAS d'authentification:

```java
@GetMapping("/test-public")
public ResponseEntity<String> testPublic() {
    return ResponseEntity.ok("Backend fonctionne! " + LocalDateTime.now());
}
```

Et dans `SecurityConfig.java`:
```java
.requestMatchers("/api/programmes/test-public").permitAll()
```

Testez:
```bash
curl http://localhost:8089/api/programmes/test-public
```

Si ça fonctionne, le problème est bien dans l'authentification JWT.
Si ça ne fonctionne pas, le problème est plus profond (serveur pas démarré, mauvais port, etc.)
