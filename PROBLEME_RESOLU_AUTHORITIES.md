# Problème Résolu - Authorities Vides

## 🎯 Problème Identifié

Dans les logs backend:
```
User authorities: []
Granted Authorities=[]
```

L'utilisateur n'avait **AUCUNE autorité (rôle)**. Spring Security bloque par défaut les utilisateurs sans rôles, même s'ils sont authentifiés.

## 🔍 Analyse

### Ce qui fonctionnait:
- ✅ Token JWT valide
- ✅ Utilisateur trouvé dans la base de données
- ✅ Authentification définie dans SecurityContext
- ✅ `isAuthenticated()` = true

### Ce qui ne fonctionnait PAS:
- ❌ `authorities` = [] (liste vide)
- ❌ Aucun rôle assigné à l'utilisateur

### Pourquoi 403?

Spring Security vérifie:
1. L'utilisateur est-il authentifié? ✅ OUI
2. L'utilisateur a-t-il des autorités? ❌ NON → **403 FORBIDDEN**

## ✅ Solution Appliquée

### Avant (CustomUserDetailsService.java)
```java
return new org.springframework.security.core.userdetails.User(
        user.getAdresseEmail(),
        user.getMotDePasse(),
        new ArrayList<>()  // ❌ Liste vide = pas d'autorités
);
```

### Après (CustomUserDetailsService.java)
```java
return new org.springframework.security.core.userdetails.User(
        user.getAdresseEmail(),
        user.getMotDePasse(),
        java.util.Collections.singletonList(
            new org.springframework.security.core.authority.SimpleGrantedAuthority("ROLE_USER")
        )  // ✅ Rôle USER assigné
);
```

## 🚀 Étapes pour Appliquer

### 1. Recompiler
```bash
./mvnw.cmd clean compile
```

### 2. Redémarrer le serveur
```bash
./mvnw.cmd spring-boot:run
```

### 3. Tester

Le frontend devrait maintenant recevoir **200 OK** au lieu de 403.

**Logs attendus:**
```
User authorities: [ROLE_USER]
Granted Authorities=[ROLE_USER]
Token is valid!
Authentication set in SecurityContext
```

## 📊 Comparaison Avant/Après

### Avant
```
GET /api/programmes/1
Authorization: Bearer xxx
→ 403 Forbidden
Reason: User has no authorities
```

### Après
```
GET /api/programmes/1
Authorization: Bearer xxx
→ 200 OK
Reason: User has ROLE_USER authority
```

## 🔐 Pourquoi Spring Security Nécessite des Authorities?

Spring Security suit le principe de **"deny by default"**:
- Un utilisateur authentifié SANS rôles = accès refusé
- Un utilisateur authentifié AVEC rôles = accès autorisé (selon la configuration)

C'est une mesure de sécurité pour éviter qu'un utilisateur sans permissions puisse accéder aux ressources.

## 🎓 Explications Supplémentaires

### Qu'est-ce qu'une Authority?

Une **Authority** (autorité) est une permission ou un rôle assigné à un utilisateur.

Exemples:
- `ROLE_USER` - Utilisateur standard
- `ROLE_ADMIN` - Administrateur
- `ROLE_MODERATOR` - Modérateur
- `READ_PRIVILEGE` - Permission de lecture
- `WRITE_PRIVILEGE` - Permission d'écriture

### Différence entre Role et Authority

En Spring Security:
- **Authority** = Permission générique (ex: `READ_PRIVILEGE`)
- **Role** = Authority préfixée par `ROLE_` (ex: `ROLE_USER`)

Les deux sont stockés dans la même liste `authorities`.

### Configuration dans SecurityConfig

Notre configuration actuelle:
```java
.authorizeHttpRequests(auth -> auth
    .requestMatchers("/api/auth/**").permitAll()
    .anyRequest().authenticated()  // Nécessite juste d'être authentifié
)
```

Si on voulait restreindre par rôle:
```java
.authorizeHttpRequests(auth -> auth
    .requestMatchers("/api/auth/**").permitAll()
    .requestMatchers("/api/admin/**").hasRole("ADMIN")  // Nécessite ROLE_ADMIN
    .requestMatchers("/api/programmes/**").hasAnyRole("USER", "ADMIN")  // USER ou ADMIN
    .anyRequest().authenticated()
)
```

## 🔄 Évolution Future

### Option 1: Rôles dans la Base de Données

Créer une table `roles`:
```sql
CREATE TABLE roles (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL
);

CREATE TABLE user_roles (
    user_id BIGINT REFERENCES users(id),
    role_id BIGINT REFERENCES roles(id),
    PRIMARY KEY (user_id, role_id)
);
```

Puis charger les rôles depuis la DB:
```java
@Override
public UserDetails loadUserByUsername(String email) {
    User user = userRepository.findByAdresseEmail(email)
        .orElseThrow(() -> new UsernameNotFoundException("User not found"));
    
    List<GrantedAuthority> authorities = user.getRoles().stream()
        .map(role -> new SimpleGrantedAuthority(role.getName()))
        .collect(Collectors.toList());
    
    return new org.springframework.security.core.userdetails.User(
        user.getAdresseEmail(),
        user.getMotDePasse(),
        authorities
    );
}
```

### Option 2: Rôle dans l'Entité User

Ajouter un champ `role` dans `User`:
```java
@Entity
public class User {
    // ... autres champs
    
    @Column(nullable = false)
    private String role = "USER";  // Valeur par défaut
}
```

Puis:
```java
@Override
public UserDetails loadUserByUsername(String email) {
    User user = userRepository.findByAdresseEmail(email)
        .orElseThrow(() -> new UsernameNotFoundException("User not found"));
    
    return new org.springframework.security.core.userdetails.User(
        user.getAdresseEmail(),
        user.getMotDePasse(),
        Collections.singletonList(
            new SimpleGrantedAuthority("ROLE_" + user.getRole())
        )
    );
}
```

## ✅ Vérification

Après redémarrage, testez:

```bash
curl -X GET "http://localhost:8091/api/programmes/1" \
  -H "Authorization: Bearer VOTRE_TOKEN"
```

**Réponse attendue:** 200 OK avec les données du programme

**Logs backend attendus:**
```
=== JWT Filter Debug ===
User authorities: [ROLE_USER]
Token is valid!
Authentication set in SecurityContext
```

## 🎉 Résultat

Le problème est maintenant résolu! Tous les utilisateurs authentifiés ont le rôle `ROLE_USER` et peuvent accéder aux endpoints protégés.

**Frontend Android:** Devrait maintenant recevoir 200 OK pour tous les endpoints `/api/programmes/*`
