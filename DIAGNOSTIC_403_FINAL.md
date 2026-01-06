# Diagnostic Erreur 403 - Analyse Finale

## Situation actuelle

### ✅ Ce qui fonctionne:
1. **Token JWT valide** - Les logs confirment:
   - Email extrait: `abir@gmail.com`
   - Token non expiré
   - Validation réussie: `Token is valid!`

2. **Endpoint `/api/programmes/mes-programmes?userId=1`** - Retourne 200 OK

3. **Endpoint `/api/plats`** - Retourne 200 OK

### ❌ Ce qui ne fonctionne PAS:
- **Endpoint `/api/programmes`** (GET sans paramètres) - Retourne 403 Forbidden

## Analyse des logs

### Logs Backend pour `/api/programmes`:
```
=== JWT Filter Debug ===
Request URI: /api/programmes
Authorization Header: Bearer eyJhbGciOiJIUzI1NiJ9...
JWT Token: eyJhbGciOiJIUzI1NiJ9...
Extracted Email: abir@gmail.com
User found: abir@gmail.com
Token is valid!
```

### ⚠️ Problème identifié:
**Les logs du controller ne s'affichent PAS!**

Nous avons ajouté ces logs dans `ProgrammeController.getAllProgrammes()`:
```java
System.out.println("=== ProgrammeController.getAllProgrammes ===");
```

**Ces logs n'apparaissent jamais** → La requête est bloquée par Spring Security AVANT d'atteindre le controller.

## Hypothèses

### Hypothèse 1: L'authentification n'est pas persistée
Le token est validé, mais l'authentification n'est pas correctement stockée dans le SecurityContext.

**Test:** Vérifier les logs ajoutés:
- `BEFORE filterChain.doFilter - Auth in context: true/false`
- `AFTER filterChain.doFilter - Auth in context: true/false`

### Hypothèse 2: Problème de rôles/authorities
L'utilisateur n'a pas les authorities nécessaires.

**Test:** Vérifier dans les logs:
```
User authorities: []  ← Si vide, c'est le problème!
```

### Hypothèse 3: Configuration SecurityConfig
Le SecurityConfig bloque l'endpoint malgré l'authentification.

**Configuration actuelle:**
```java
.authorizeHttpRequests(auth -> auth
    .requestMatchers("/api/auth/**").permitAll()
    .anyRequest().authenticated()  // ← Devrait autoriser si authentifié
)
```

## Solutions à tester

### Solution 1: Vérifier les authorities de l'utilisateur

Dans `CustomUserDetailsService.java`, vérifier ce qui est retourné:

```java
@Override
public UserDetails loadUserByUsername(String adresseEmail) {
    User user = userRepository.findByAdresseEmail(adresseEmail)
            .orElseThrow(() -> new UsernameNotFoundException("Utilisateur non trouvé"));
    
    // ⚠️ PROBLÈME POTENTIEL: new ArrayList<>() = AUCUN RÔLE!
    return new org.springframework.security.core.userdetails.User(
            user.getAdresseEmail(),
            user.getMotDePasse(),
            new ArrayList<>()  // ← Authorities vides!
    );
}
```

**FIX:** Ajouter au moins un rôle par défaut:

```java
@Override
public UserDetails loadUserByUsername(String adresseEmail) {
    User user = userRepository.findByAdresseEmail(adresseEmail)
            .orElseThrow(() -> new UsernameNotFoundException("Utilisateur non trouvé"));
    
    // Ajouter un rôle par défaut
    List<SimpleGrantedAuthority> authorities = new ArrayList<>();
    authorities.add(new SimpleGrantedAuthority("ROLE_USER"));
    
    return new org.springframework.security.core.userdetails.User(
            user.getAdresseEmail(),
            user.getMotDePasse(),
            authorities
    );
}
```

### Solution 2: Désactiver temporairement la sécurité pour ce endpoint

Dans `SecurityConfig.java`:

```java
.authorizeHttpRequests(auth -> auth
    .requestMatchers("/api/auth/**").permitAll()
    .requestMatchers("/api/programmes/**").permitAll()  // ← Temporaire pour test
    .anyRequest().authenticated()
)
```

### Solution 3: Vérifier l'ordre des filtres

Ajouter un log dans `SecurityConfig`:

```java
@Bean
public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
    System.out.println("=== Configuring SecurityFilterChain ===");
    
    http
        .csrf(csrf -> csrf.disable())
        .authorizeHttpRequests(auth -> {
            System.out.println("Configuring authorization rules");
            auth
                .requestMatchers("/api/auth/**").permitAll()
                .anyRequest().authenticated();
        })
        // ... reste de la config
    
    return http.build();
}
```

## Actions immédiates

### 1. Recompiler avec les nouveaux logs
```bash
./mvnw.cmd clean compile
```

### 2. Redémarrer le backend
Arrêter l'instance actuelle sur le port 8089 et redémarrer.

### 3. Tester à nouveau depuis le frontend
Observer les nouveaux logs:
- `User authorities: [...]`
- `BEFORE filterChain.doFilter - Auth in context: ...`
- `=== ProgrammeController.getAllProgrammes ===`

### 4. Si les authorities sont vides
Appliquer la **Solution 1** ci-dessus.

### 5. Si le controller n'est toujours pas atteint
Appliquer la **Solution 2** temporairement pour confirmer que c'est bien un problème de sécurité.

## Commandes de test

### Test avec curl (depuis Windows)
```bash
# Obtenir un token
curl -X POST http://localhost:8089/api/auth/authentification ^
  -H "Content-Type: application/json" ^
  -d "{\"adresseEmail\":\"abir@gmail.com\",\"motDePasse\":\"votre_mdp\"}"

# Tester l'endpoint problématique
curl -X GET http://localhost:8089/api/programmes ^
  -H "Authorization: Bearer VOTRE_TOKEN"
```

### Test avec Postman
1. POST `http://localhost:8089/api/auth/authentification`
2. Copier le token
3. GET `http://localhost:8089/api/programmes` avec header `Authorization: Bearer {token}`
4. Observer les logs backend

## Prochaines étapes

1. ✅ Logs ajoutés dans JwtAuthenticationFilter
2. ✅ Logs ajoutés dans ProgrammeController
3. ⏳ Recompiler et redémarrer
4. ⏳ Observer les nouveaux logs
5. ⏳ Appliquer la solution appropriée selon les logs

## Conclusion attendue

Le problème est très probablement que **l'utilisateur n'a aucun rôle/authority** (liste vide), ce qui fait que Spring Security le considère comme "non authentifié" même si le token est valide.

La solution sera d'ajouter au moins `ROLE_USER` dans `CustomUserDetailsService`.
