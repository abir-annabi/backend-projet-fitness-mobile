# 🔍 DIAGNOSTIC "MES PROGRAMMES" - LOGS DE DEBUG ACTIVÉS

## 🚀 **Serveur Status**
- ✅ **Port** : 8100
- ✅ **Process ID** : 39980
- ✅ **Logs de Debug** : ACTIVÉS
- ✅ **Status** : RUNNING avec diagnostic complet

---

## 🧪 **TESTS À EFFECTUER MAINTENANT**

### **1. Test Direct avec cURL/Postman**

```bash
# Remplacez YOUR_JWT_TOKEN par le token de votre utilisateur
curl -X GET "http://localhost:8100/api/programmes/historique" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -H "Content-Type: application/json"
```

### **2. Test depuis votre Application Android**

1. **Ouvrez votre application Android**
2. **Connectez-vous avec l'utilisateur qui a plus de 2 programmes**
3. **Allez dans "Mes Programmes"**
4. **Observez les logs du serveur backend**

---

## 📊 **LOGS À SURVEILLER**

### **Dans la console du serveur, vous devriez voir :**

```
=== DEBUG MES PROGRAMMES ===
User ID from JWT: [ID_UTILISATEUR]
=== SERVICE DEBUG ===
getHistoriqueProgrammes called for userId: [ID_UTILISATEUR]
Repository returned X programmes
Returning X programmes after processing
=============================
Programme 1: ID=1, Nom=Programme A, Statut=EN_COURS
Programme 2: ID=2, Nom=Programme B, Statut=TERMINE
Programme 3: ID=3, Nom=Programme C, Statut=PAUSE
...
```

### **Si vous voyez le fallback :**

```
Error in getHistoriqueProgrammes: [ERROR_MESSAGE]
=== FALLBACK DEBUG ===
Using fallback method for User ID: [ID_UTILISATEUR]
=== BASIC SERVICE DEBUG ===
getBasicHistoriqueProgrammes called for userId: [ID_UTILISATEUR]
Basic repository returned X programmes
============================
```

---

## 🎯 **INTERPRÉTATION DES RÉSULTATS**

### **Cas 1: Repository retourne < 3 programmes**
```
Repository returned 2 programmes
```
**→ PROBLÈME DANS LA BASE DE DONNÉES**
- Vérifiez que l'utilisateur a bien plus de 2 programmes assignés
- Vérifiez l'ID utilisateur extrait du JWT

### **Cas 2: Repository retourne > 2 mais API retourne 2**
```
Repository returned 5 programmes
Returning 2 programmes after processing
```
**→ PROBLÈME DANS LE TRAITEMENT**
- Erreur dans la boucle de traitement des programmes
- Possible exception qui coupe la liste

### **Cas 3: Utilisation du Fallback**
```
Error in getHistoriqueProgrammes: [ERROR]
Using fallback method
```
**→ EXCEPTION DANS LA MÉTHODE PRINCIPALE**
- Erreur lors du chargement des données complètes des programmes
- Le fallback devrait retourner tous les programmes de base

### **Cas 4: ID Utilisateur Incorrect**
```
User ID from JWT: null
```
**→ PROBLÈME D'AUTHENTIFICATION**
- Token JWT invalide ou expiré
- Problème d'extraction de l'ID utilisateur

---

## 🔧 **ACTIONS SELON LES RÉSULTATS**

### **Si Repository retourne 2 programmes :**

1. **Vérifiez la base de données :**
```sql
-- Connectez-vous à PostgreSQL
SELECT up.id, up.date_debut, up.statut, p.nom as programme_nom 
FROM user_programmes up 
JOIN programmes p ON up.programme_id = p.id 
WHERE up.user_id = [ID_UTILISATEUR_DES_LOGS];

-- Comptez le total
SELECT COUNT(*) as total_programmes 
FROM user_programmes 
WHERE user_id = [ID_UTILISATEUR_DES_LOGS];
```

2. **Si la DB a plus de 2 programmes mais le repository en retourne 2 :**
   - Problème dans la requête JPA
   - Possible cache ou pagination cachée

### **Si Repository retourne > 2 mais traitement échoue :**

1. **Cherchez les erreurs dans les logs :**
```
Warning: Could not load complete programme data for ID [X]
```

2. **Le problème est dans `getProgrammeById()` :**
   - Erreur de chargement des plats/activités
   - Exception qui interrompt le traitement

### **Si Fallback est utilisé :**

1. **Le fallback devrait retourner tous les programmes de base**
2. **Si le fallback retourne aussi 2 programmes :**
   - Le problème est définitivement dans le repository ou la DB

---

## 🚨 **SOLUTIONS RAPIDES**

### **Solution 1: Désactiver le Chargement Complexe**

Si le problème vient du chargement des plats/activités, modifiez temporairement :

```java
@GetMapping("/historique")
public ResponseEntity<?> getHistoriqueProgrammes() {
    Long userId = com.project.api.security.SecurityUtils.getCurrentUserId();
    // BYPASS: Utilisez directement la méthode basique
    List<UserProgramme> programmes = programmeService.getBasicHistoriqueProgrammes(userId);
    return ResponseEntity.ok(programmes);
}
```

### **Solution 2: Requête JPA Explicite**

Ajoutez une méthode de test dans le repository :

```java
@Query("SELECT up FROM UserProgramme up WHERE up.user.id = :userId ORDER BY up.dateDebut DESC")
List<UserProgramme> findAllByUserIdExplicit(@Param("userId") Long userId);
```

---

## 📋 **CHECKLIST DE DIAGNOSTIC**

### **Étape 1: Lancez le test**
- [ ] Application Android ouverte
- [ ] Utilisateur connecté
- [ ] "Mes Programmes" ouvert
- [ ] Logs du serveur visibles

### **Étape 2: Analysez les logs**
- [ ] User ID extrait du JWT
- [ ] Nombre de programmes retournés par le repository
- [ ] Nombre de programmes après traitement
- [ ] Présence d'erreurs ou warnings

### **Étape 3: Vérifiez la DB**
- [ ] Nombre réel de programmes pour cet utilisateur
- [ ] Statuts des programmes
- [ ] Cohérence avec les logs

### **Étape 4: Identifiez la cause**
- [ ] Problème de DB/Repository
- [ ] Problème de traitement
- [ ] Problème d'authentification
- [ ] Problème de chargement des données

---

## 🎯 **PROCHAINES ÉTAPES**

1. **Effectuez le test maintenant**
2. **Copiez-collez les logs complets**
3. **Analysez selon ce guide**
4. **Appliquez la solution appropriée**

**Les logs de debug vont révéler exactement où se situe le problème !** 🔍

---

## 📞 **Résultats Attendus**

Après le test, vous devriez avoir :
- ✅ **L'ID utilisateur exact** extrait du JWT
- ✅ **Le nombre de programmes** retournés par la DB
- ✅ **La cause exacte** de la limitation à 2 programmes
- ✅ **La solution précise** à appliquer

**Lancez le test maintenant et partagez les logs !** 🚀