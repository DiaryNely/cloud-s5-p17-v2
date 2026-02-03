# Création du compte MANAGER

## Méthode 1 : Via l'API (recommandé)

Utilisez Postman, curl ou l'interface web :

### Avec curl :
```bash
curl -X POST http://localhost:8083/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "manager@cloud-s5.mg",
    "password": "manager123",
    "role": "MANAGER"
  }'
```

### Informations de connexion :
- **Email** : `manager@cloud-s5.mg`
- **Mot de passe** : `manager123`

---

## Méthode 2 : Via la base de données

Si vous avez déjà des utilisateurs et voulez promouvoir un utilisateur existant en MANAGER :

```sql
-- Mettre à jour le rôle d'un utilisateur existant
UPDATE users 
SET role = 'MANAGER' 
WHERE email = 'votre-email@example.com';
```

---

## Test de connexion

1. Accédez à : http://localhost:5174/login
2. Connectez-vous avec :
   - Email : `manager@cloud-s5.mg`
   - Mot de passe : `manager123`
3. Vous serez automatiquement redirigé vers l'espace manager : `/admin`

---

## Fonctionnalités Manager

Une fois connecté en tant que MANAGER, vous pouvez :

### Gestion des utilisateurs :
- ➕ Créer de nouveaux utilisateurs
- ✏️ Modifier les informations (nom, prénom, n° étudiant, rôle)
- 🔒 Bloquer/Débloquer des comptes
- 🗑️ Supprimer des utilisateurs

### Gestion des signalements :
- 📋 Voir tous les signalements avec les détails de l'auteur
- 🔄 Modifier le statut (NOUVEAU, EN_COURS, TERMINE)
- 📏 Mettre à jour surface, budget, entreprise
- 💾 Sauvegarder les modifications

---

## Redirection automatique

Les utilisateurs avec le rôle MANAGER sont automatiquement redirigés vers `/admin` après connexion, tandis que les utilisateurs USER vont vers `/dashboard`.
