// Collection principale : users
users/{userId}  (document ID = UID Firebase)
{
  email: "user@example.com",
  nom: "Rakoto",
  prenom: "Jean",
  numEtu: "ETU001234",
  role: db.doc("roles/UTILISATEUR"),          // ← référence Firestore
  loginAttempts: {
    count: 0,
    lastAttempt: Timestamp,
    blockedUntil: Timestamp | null
  },
  createdAt: Timestamp,
  updatedAt: Timestamp
}

// Collection rôles (très petite, statique)
roles/{roleId}    // ex: roles/VISITEUR, roles/UTILISATEUR, roles/MANAGER
{
  libelle: "VISITEUR",
  description: "Peut seulement voir la carte"   // optionnel
}

// Collection sessions (optionnelle - bonus sécurité/audit)
sessions/{sessionId}   // sessionId = UUID ou auto-id
{
  user: db.doc("users/" + userId),             // ← référence
  createdAt: Timestamp,
  expiresAt: Timestamp,                        // ← durée paramétrable depuis config
  lastActive: Timestamp,
  deviceInfo: "Chrome 120 - Windows",
  ip: "41.204.XX.XX",
  revoked: false
}

// Collection signalements (cœur du projet)
signalements/{signalementId}  // auto-id
{
  user: db.doc("users/" + userId),
  localisation: {
    latitude: -18.8792,
    longitude: 47.5079,
    geohash: "kk..."   // bonus : ajouter geohash pour requêtes géo performantes
  },
  dateSignalement: Timestamp,
  description: "Nid de poule...",
  photos: ["storage-path/signalement-abc/photo1.jpg"],  // ← chemins Storage
  status: db.doc("statuts/NOUVEAU"),
  surfaceM2: 25.5,
  budget: 5000000,
  entreprise: db.doc("entreprises/ENT001"),
  synchronise: true,
  createdAt: Timestamp,
  updatedAt: Timestamp
}

// Collections de référence (petites et statiques)
statuts/{statusId}   // ex: statuts/NOUVEAU, statuts/EN_COURS, statuts/TERMINE
{
  libelle: "NOUVEAU"
}

entreprises/{entrepriseId}
{
  nom: "TRAVAUX PUBLICS SA",
  contact: "+261 34 00 000 00",
  email: "contact@tp.mg",
  createdAt: Timestamp
}

// Document unique de configuration globale
parametres/config   (document unique)
{
  maxTentativesConnexion: 3,
  dureeBlocageMinutes: 15,
  dureeSessionMinutes: 60,
  versionApp: "1.0.0"
}