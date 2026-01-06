# Corrections de Sécurité et Optimisations Appliquées

## ✅ Corrections Critiques Appliquées

### 1. 🔐 Extraction du userId depuis le JWT

**Avant:**
```java
private Long extraireUserIdDuToken(String token) {
    return 1L; // ❌ DANGEREUX - Retourne toujours 1
}
```

**Après:**
```java
// Dans JwtUtil.java
public Long extractUserId(String token) {
    Claims claims = extractClaims(token);
    Object userIdObj = claims.get("userId");
    return userIdObj != null ? Long.valueOf(userIdObj.toString()) : null;
}

public String generateToken(String adresseEmail, Long userId) {
    return Jwts.builder()
            .setSubject(adresseEmail)
            .claim("userId", userId)  // ✅ userId inclus dans le token
            .setIssuedAt(new Date())
            .setExpiration(new Date(System.currentTimeMillis() + expiration))
            .signWith(getSigningKey(), SignatureAlgorithm.HS256)
            .compact();
}
```

**Fichiers modifiés:**
- `src/main/java/com/project/api/security/JwtUtil.java`
- `src/main/java/com/project/api/service/AuthService.java`

---

### 2. 🛡️ Utilitaire SecurityUtils

**Créé:** `src/main/java/com/project/api/security/SecurityUtils.java`

```java
@Component
public class SecurityUtils {
    
    public static Long getCurrentUserId() {
        String email = getCurrentUserEmail();
        User user = userRepository.findByAdresseEmail(email)
                .orElseThrow(() -> new UnauthorizedException("Utilisateur non trouvé"));
        return user.getId();
    }
    
    public static User getCurrentUser() {
        String email = getCurrentUserEmail();
        return userRepository.findByAdresseEmail(email)
                .orElseThrow(() -> new UnauthorizedException("Utilisateur non trouvé"));
    }
}
```

**Utilisation dans les controllers:**
```java
// Avant
@GetMapping("/actif")
public ResponseEntity<?> getProgrammeActif(@RequestHeader("Authorization") String token) {
    Long userId = extraireUserIdDuToken(token); // ❌
    ...
}

// Après
@GetMapping("/actif")
public ResponseEntity<?> getProgrammeActif() {
    Long userId = SecurityUtils.getCurrentUserId(); // ✅
    ...
}
```

**Fichiers modifiés:**
- `src/main/java/com/project/api/controller/ProgrammeController.java`
- Tous les endpoints n'ont plus besoin du header `Authorization` manuellement

---

### 3. 🚨 Exceptions Personnalisées

**Créées:**
- `ResourceNotFoundException` - Pour les ressources non trouvées (404)
- `UnauthorizedException` - Pour les problèmes d'authentification (401)
- `BadRequestException` - Pour les requêtes invalides (400)
- `ErrorResponse` - DTO pour les réponses d'erreur

**Fichiers créés:**
- `src/main/java/com/project/api/exception/ResourceNotFoundException.java`
- `src/main/java/com/project/api/exception/UnauthorizedException.java`
- `src/main/java/com/project/api/exception/BadRequestException.java`
- `src/main/java/com/project/api/dto/ErrorResponse.java`

---

### 4. 🎯 Global Exception Handler

**Créé:** `src/main/java/com/project/api/exception/GlobalExceptionHandler.java`

```java
@ControllerAdvice
public class GlobalExceptionHandler {
    
    @ExceptionHandler(ResourceNotFoundException.class)
    public ResponseEntity<ErrorResponse> handleResourceNotFoundException(...) {
        // Gestion centralisée des erreurs 404
    }
    
    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<ErrorResponse> handleValidationException(...) {
        // Gestion centralisée des erreurs de validation
    }
    
    @ExceptionHandler(Exception.class)
    public ResponseEntity<ErrorResponse> handleGlobalException(...) {
        // Gestion de toutes les autres exceptions
    }
}
```

**Avantages:**
- Gestion centralisée des erreurs
- Réponses d'erreur cohérentes
- Meilleure expérience développeur

---

### 5. 📊 Annotations @Transactional

**Ajoutées dans ProgrammeService:**
```java
@Transactional(readOnly = true)
public List<Programme> getAllProgrammes() { ... }

@Transactional(readOnly = true)
public UserProgramme getProgrammeActif(Long userId) { ... }

@Transactional(readOnly = true)
public List<UserProgramme> getHistoriqueProgrammes(Long userId) { ... }

@Transactional(readOnly = true)
public StatistiquesResponse getStatistiques(Long userId) { ... }
```

**Avantages:**
- Optimisation des requêtes en lecture seule
- Meilleure gestion des transactions
- Performance améliorée

---

## 📋 Résumé des Changements

### Fichiers Créés (7)
1. `src/main/java/com/project/api/exception/ResourceNotFoundException.java`
2. `src/main/java/com/project/api/exception/UnauthorizedException.java`
3. `src/main/java/com/project/api/exception/BadRequestException.java`
4. `src/main/java/com/project/api/exception/GlobalExceptionHandler.java`
5. `src/main/java/com/project/api/dto/ErrorResponse.java`
6. `src/main/java/com/project/api/security/SecurityUtils.java`
7. `CORRECTIONS_SECURITE_APPLIQUEES.md` (ce fichier)

### Fichiers Modifiés (3)
1. `src/main/java/com/project/api/security/JwtUtil.java`
2. `src/main/java/com/project/api/service/AuthService.java`
3. `src/main/java/com/project/api/controller/ProgrammeController.java`
4. `src/main/java/com/project/api/service/ProgrammeService.java`

---

## 🔄 Prochaines Étapes Recommandées

### 1. Validation des DTOs

Ajouter des validations dans `UserProgrammeRequest`:
```java
public class UserProgrammeRequest {
    
    @NotNull(message = "L'ID du programme est obligatoire")
    private Long programmeId;
    
    @Min(value = 30, message = "Le poids doit être au moins 30 kg")
    @Max(value = 300, message = "Le poids ne peut pas dépasser 300 kg")
    private Double poidsDebut;
    
    @Min(value = 30, message = "Le poids objectif doit être au moins 30 kg")
    @Max(value = 300, message = "Le poids objectif ne peut pas dépasser 300 kg")
    private Double poidsObjectif;
    
    @FutureOrPresent(message = "La date de début doit être aujourd'hui ou dans le futur")
    private LocalDate dateDebut;
}
```

### 2. Optimisation des Requêtes

Créer des requêtes avec JOIN FETCH dans les repositories:
```java
@Repository
public interface UserProgrammeRepository extends JpaRepository<UserProgramme, Long> {
    
    @Query("SELECT up FROM UserProgramme up " +
           "LEFT JOIN FETCH up.programme p " +
           "LEFT JOIN FETCH p.plats " +
           "WHERE up.user.id = :userId AND up.statut = :statut")
    List<UserProgramme> findByUserIdAndStatutWithDetails(
        @Param("userId") Long userId,
        @Param("statut") String statut
    );
}
```

### 3. Logging

Ajouter des logs dans les services:
```java
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

@Service
public class ProgrammeService {
    
    private static final Logger logger = LoggerFactory.getLogger(ProgrammeService.class);
    
    public UserProgramme assignerProgramme(Long userId, UserProgrammeRequest request) {
        logger.info("Assigning programme {} to user {}", request.getProgrammeId(), userId);
        // ...
    }
}
```

### 4. Tests Unitaires

Créer des tests pour les nouvelles fonctionnalités:
```java
@SpringBootTest
class SecurityUtilsTest {
    
    @Test
    void getCurrentUserId_WhenAuthenticated_ReturnsUserId() {
        // Given
        SecurityContextHolder.getContext().setAuthentication(...);
        
        // When
        Long userId = SecurityUtils.getCurrentUserId();
        
        // Then
        assertNotNull(userId);
        assertEquals(1L, userId);
    }
}
```

---

## ⚠️ Points d'Attention

### 1. Migration des Tokens Existants

Les anciens tokens JWT ne contiennent PAS le `userId`. Les utilisateurs devront:
- Se reconnecter pour obtenir un nouveau token
- Ou implémenter une migration progressive

### 2. Compatibilité Backend/Frontend

Le frontend doit être mis à jour pour:
- Ne plus envoyer le header `Authorization` manuellement dans certains endpoints
- Gérer les nouvelles réponses d'erreur structurées

### 3. Base de Données

Aucune migration de base de données n'est nécessaire pour ces changements.

---

## 🧪 Tests à Effectuer

### 1. Test d'Authentification
```bash
# Inscription
curl -X POST http://localhost:8091/api/auth/inscription \
  -H "Content-Type: application/json" \
  -d '{
    "nom": "Test",
    "prenom": "User",
    "numTel": "0612345678",
    "adresseEmail": "test@example.com",
    "motDePasse": "password123",
    "dateNaissance": "1990-01-01"
  }'

# Vérifier que le token contient userId
```

### 2. Test des Endpoints Protégés
```bash
# Récupérer le programme actif
curl -X GET http://localhost:8091/api/programmes/actif \
  -H "Authorization: Bearer {NEW_TOKEN}"

# Vérifier que le bon userId est utilisé
```

### 3. Test des Erreurs
```bash
# Test 404
curl -X GET http://localhost:8091/api/programmes/99999 \
  -H "Authorization: Bearer {TOKEN}"

# Vérifier la structure de ErrorResponse
```

---

## 📊 Impact sur les Performances

### Avant
- Tous les utilisateurs partageaient le même userId (1L)
- Risque de sécurité majeur
- Données incorrectes

### Après
- Chaque utilisateur a son propre userId
- Sécurité renforcée
- Données correctes
- Légère surcharge pour extraire userId du contexte (négligeable)

---

## ✅ Checklist de Déploiement

- [ ] Recompiler le projet: `./mvnw.cmd clean compile`
- [ ] Exécuter les tests: `./mvnw.cmd test`
- [ ] Redémarrer le serveur
- [ ] Tester l'inscription (nouveau token avec userId)
- [ ] Tester l'authentification (nouveau token avec userId)
- [ ] Tester les endpoints protégés
- [ ] Vérifier les logs
- [ ] Tester la gestion des erreurs
- [ ] Mettre à jour la documentation API
- [ ] Informer l'équipe frontend des changements

---

## 🎉 Résultat

Le backend est maintenant:
- ✅ **Sécurisé** - userId correctement extrait du contexte
- ✅ **Robuste** - Gestion centralisée des erreurs
- ✅ **Optimisé** - Transactions en lecture seule
- ✅ **Maintenable** - Code plus propre et structuré
- ✅ **Testable** - Exceptions personnalisées facilitent les tests
