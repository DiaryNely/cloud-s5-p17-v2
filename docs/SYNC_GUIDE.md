# Guide de Synchronisation PostgreSQL ↔️ Firebase

## Architecture Hybride

Ce projet utilise une architecture **offline-first** avec :
- **PostgreSQL** : Base de données locale principale (fonctionne sans internet)
- **Firebase** : Synchronisation optionnelle pour accès cloud et temps réel

## 🎯 Principe Offline-First avec Synchronisation Bidirectionnelle

### ✅ Mode Local (Sans Internet)
1. **Création de comptes** : Les utilisateurs sont créés dans PostgreSQL
2. **Authentification** : Connexion via la base locale
3. **Signalements** : Création et stockage en local
4. **État** : Marqués comme "non synchronisés"

### ☁️ Mode Online (Avec Internet)

#### 📤 Synchronisation Local → Firebase
1. **Synchronisation manuelle** : Le manager déclenche la sync via le Dashboard
2. **Transfert vers Firebase** : Les données non synchronisées sont envoyées
3. **Mise à jour** : Les enregistrements sont marqués comme "synchronisés"
4. **Temps réel** : Les visiteurs voient les données sur la carte en temps réel

#### 📥 Synchronisation Firebase → Local
1. **Import depuis Firebase** : Le manager récupère les données existantes dans Firebase
2. **Création en local** : Les signalements qui n'existent pas localement sont créés
3. **Mise à jour** : Les signalements existants sont marqués comme synchronisés
4. **Cohérence** : Les bases de données locale et cloud sont synchronisées

## Flux de Travail

```
┌─────────────────────────────────────────────────────────────┐
│                  SYNCHRONISATION BIDIRECTIONNELLE            │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│   PostgreSQL (LOCAL)          ←→         Firebase (CLOUD)   │
│   ─────────────────                      ─────────────────   │
│                                                              │
│   📤 Upload (Local → Firebase)                               │
│   ════════════════════════════                               │
│   • Utilisateurs non sync      ────→    Firebase Auth       │
│   • Signalements non sync      ────→    Realtime Database   │
│   • Marqués comme synced                                     │
│                                                              │
│   📥 Download (Firebase → Local)                             │
│   ════════════════════════════                               │
│   • Firebase Realtime DB       ────→    Nouveaux signalements│
│   • Signalements existants     ────→    Mis à jour (synced) │
│   • Pas de doublons                                          │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

### 1. Création d'Utilisateurs en Local (PostgreSQL)

Les nouveaux utilisateurs sont créés **uniquement dans PostgreSQL** :

```powershell
# Créer le compte manager dans PostgreSQL
.\create_manager.ps1
```

Cela crée un utilisateur avec :
- ✅ Email : `manager@cloud-s5.mg`
- ✅ Mot de passe : `manager123`
- ✅ Rôle : `MANAGER`
- ⏳ État : **Non synchronisé avec Firebase**

### 2. Création de Signalements en Local

Les utilisateurs créent des signalements :
- ✅ Stockés immédiatement dans PostgreSQL
- ✅ Fonctionnent même hors ligne
- ⏳ État : **Non synchronisés avec Firebase**
- 🔄 Colonnes de tracking : `synced_to_firebase`, `firebase_id`

### 3. Connexion et Authentification

Les utilisateurs se connectent avec leurs credentials :
- L'application authentifie d'abord contre PostgreSQL (priorité locale)
- Si non trouvé en local, elle vérifie Firebase (fallback)
- **Fonctionne même sans connexion internet**

### 4. Synchronisation vers Firebase (Manager uniquement)

#### 🔄 Synchronisation Automatique au Démarrage

**Quand l'application démarre avec une connexion internet :**

1. **Import Firebase → Local** (automatique)
   - Récupère tous les signalements depuis Firebase
   - Crée en local ceux qui n'existent pas
   - Met à jour les existants
   - Log : `📥 Import des signalements depuis Firebase...`

2. **Export Local → Firebase** (automatique)
   - Envoie les signalements non synchronisés vers Firebase
   - Marque comme synchronisés
   - Log : `📤 Envoi des signalements non synchronisés vers Firebase...`

**Si l'application démarre SANS connexion internet :**
- Mode OFFLINE activé
- La synchronisation est ignorée
- Les données locales restent disponibles
- Log : `⚠️ Application en mode OFFLINE - Synchronisation Firebase ignorée`

#### 🖱️ Synchronisation Manuelle (Dashboard Admin)

Une fois connecté en tant que **Manager** sur `http://localhost:5173` :

**📤 Pour Synchroniser Local → Firebase (Upload)**

1. Allez sur le **Dashboard Admin** (après connexion en tant que manager)
2. Section **Utilisateurs** :
   - Cliquez sur **🔄 Synchroniser vers Firebase**
   - Envoie les utilisateurs non synchronisés

3. Section **Signalements** :
   - Cliquez sur **📤 Envoyer vers Firebase**
   - Endpoint : `POST /api/admin/sync-signalements`
   - Envoie les signalements non synchronisés

**📥 Pour Synchroniser Firebase → Local (Download)**

1. Allez sur le **Dashboard Admin**
2. Section **Signalements** :
   - Cliquez sur **📥 Importer depuis Firebase**
   - Endpoint : `POST /api/admin/sync-from-firebase`
   - Importe les signalements de Firebase en local

**📊 Pour Voir le Statut de Synchronisation**

1. Allez sur le **Dashboard Admin**
2. Section **Signalements** :
   - Affiche : Total, Synchronisés, Non synchronisés
   - Endpoint : `GET /api/admin/signalements/sync-status`

### 5. Vérification

#### Tableau des Utilisateurs
- ✅ **Synchronisé** : Utilisateur existe dans Firebase
- ⏳ **Non synchronisé** : Utilisateur existe uniquement en local

#### Tableau des Signalements
- ✅ **Synchronisé** : Signalement visible en temps réel sur Firebase
- ⏳ **Non synchronisé** : Signalement uniquement en local

## Avantages de cette Architecture

### ✅ Mode Offline First
- Création et authentification sans connexion Firebase
- Fonctionne même si Firebase est indisponible
- Les données sont toujours sauvegardées localement

### ✅ Flexibilité
- Synchronisation à la demande (pas automatique)
- Le manager contrôle quand synchroniser
- Pas de conflit de données
- **Synchronisation bidirectionnelle** : Local ↔ Firebase

### ✅ Performance
- PostgreSQL pour les requêtes complexes et les rapports
- Firebase pour le temps réel et la visualisation publique
- Séparation des responsabilités

### ✅ Résilience
- Pas de perte de données si Firebase est hors ligne
- Continue à fonctionner en mode dégradé
- Synchronisation différée possible
- **Import possible** depuis Firebase vers local

### ✅ Récupération de Données
- **Import depuis Firebase** : Récupération des données existantes dans Firebase
- **Nouveau déploiement** : Synchronisation initiale facilitée
- **Backup** : Les données Firebase peuvent être importées en local

## Structure des Tables

### Table Users

```sql
CREATE TABLE users (
    id BIGSERIAL PRIMARY KEY,
    uid VARCHAR(128) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    nom VARCHAR(100),
    prenom VARCHAR(100),
    num_etu VARCHAR(50),
    role VARCHAR(50) DEFAULT 'UTILISATEUR',
    synced_to_firebase BOOLEAN DEFAULT FALSE,  -- ⭐ État de synchronisation
    firebase_uid VARCHAR(128),                  -- ⭐ UID Firebase après sync
    login_attempts INTEGER DEFAULT 0,
    blocked_until TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### Table Signalements

```sql
CREATE TABLE signalements (
    id BIGSERIAL PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    description TEXT,
    latitude DOUBLE PRECISION NOT NULL,
    longitude DOUBLE PRECISION NOT NULL,
    status VARCHAR(50) DEFAULT 'NOUVEAU',
    surface_m2 DOUBLE PRECISION,
    budget_ar DOUBLE PRECISION,
    entreprise VARCHAR(150),
    user_uid VARCHAR(128),
    user_email VARCHAR(255),
    synced_to_firebase BOOLEAN DEFAULT FALSE,  -- ⭐ État de synchronisation
    firebase_id VARCHAR(128),                   -- ⭐ ID Firebase après sync
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

## API Endpoints

### POST `/api/admin/sync-to-firebase`
**Synchroniser les utilisateurs Local → Firebase**

**Authentification** : MANAGER uniquement

**Réponse** :
```json
{
  "usersTotal": 5,
  "usersSynced": 5,
  "usersFailed": 0,
  "message": "5 utilisateur(s) synchronisé(s) avec succès"
}
```

### POST `/api/admin/sync-signalements`
**Synchroniser les signalements Local → Firebase**

**Authentification** : MANAGER uniquement

**Réponse** :
```json
{
  "success": true,
  "syncedCount": 12,
  "failedCount": 0,
  "totalSignalements": 12,
  "message": "12 signalement(s) synchronisé(s) avec succès"
}
```

### POST `/api/admin/sync-from-firebase`
**Synchroniser Firebase → Local (Import)**

**Authentification** : MANAGER uniquement

**Réponse** :
```json
{
  "success": true,
  "createdCount": 5,
  "updatedCount": 7,
  "skippedCount": 3,
  "totalProcessed": 15,
  "message": "5 créé(s), 7 mis à jour, 3 ignoré(s)"
}
```

### GET `/api/admin/signalements/sync-status`
**Obtenir le statut de synchronisation**

**Authentification** : MANAGER uniquement

**Réponse** :
```json
{
  "totalLocalSignalements": 15,
  "unsyncedCount": 3,
  "syncedCount": 12,
  "online": true
}
```

## Scripts Disponibles

| Script | Description |
|--------|-------------|
| `create_manager.ps1` | Crée le compte manager dans PostgreSQL |
| `create_manager_direct.sql` | Script SQL brut pour insertion directe |
| `reset_manager.ps1` | Réinitialise le compte manager (PostgreSQL) |
| `reset_manager_firebase.ps1` | Réinitialise le compte manager (Firebase) |

## Troubleshooting

### L'utilisateur ne peut pas se connecter
- Vérifiez que le conteneur PostgreSQL est lancé : `docker ps`
- Vérifiez que l'utilisateur existe : Accédez au shell PostgreSQL et faites `SELECT * FROM users WHERE email = 'manager@cloud-s5.mg';`

### La synchronisation échoue
- Vérifiez les logs backend pour les erreurs Firebase
- Assurez-vous que `firebase-service-account.json` est configuré
- Vérifiez que le service Firebase Authentication est activé

### Mot de passe incorrect après synchronisation
- Les mots de passe PostgreSQL ne sont PAS synchronisés vers Firebase
- Firebase génère un mot de passe temporaire
- L'utilisateur doit utiliser le mot de passe PostgreSQL pour se connecter

## Architecture Recommandée

```
┌─────────────────┐
│   Utilisateur   │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│   Frontend      │
│   (React/Vite)  │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│   Backend API   │
│   (Spring Boot) │
└────┬────────┬───┘
     │        │
     │        └──────────────┐
     ▼                       ▼
┌──────────┐         ┌──────────────┐
│PostgreSQL│         │   Firebase   │
│  (Local) │         │   (Cloud)    │
└──────────┘         └──────────────┘
     │                       │
     └───────Sync────────────┘
         (À la demande)
```

## Notes Importantes

⚠️ **Le mot de passe PostgreSQL est différent du mot de passe Firebase**
- Utilisez toujours le mot de passe PostgreSQL pour vous connecter
- Firebase utilise un mot de passe temporaire généré automatiquement

⚠️ **La synchronisation est unidirectionnelle** (PostgreSQL → Firebase)
- Les modifications Firebase ne sont pas reflétées dans PostgreSQL
- Source de vérité : PostgreSQL

✅ **Authentification intelligente**
- L'API vérifie d'abord PostgreSQL
- Fallback sur Firebase si non trouvé en local
