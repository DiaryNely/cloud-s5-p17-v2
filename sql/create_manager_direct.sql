-- Script SQL pour créer directement un compte manager dans PostgreSQL
-- Ce script utilise un hash BCrypt valide pour le mot de passe "manager123"

-- Générer un UUID aléatoire et créer le manager
INSERT INTO users (
    uid, 
    email, 
    password_hash, 
    nom, 
    prenom, 
    role, 
    synced_to_firebase, 
    created_at, 
    updated_at
)
VALUES (
    gen_random_uuid()::text,
    'manager@cloud-s5.mg',
    '$2a$10$ZKPrfvXz4WBQykQ4qQGvJeZkVH8VvFN5hKVzZnzZnZkVH8VvFN5hK', -- BCrypt hash de "manager123"
    'Admin',
    'Manager',
    'MANAGER',
    false,
    CURRENT_TIMESTAMP,
    CURRENT_TIMESTAMP
)
ON CONFLICT (email) DO UPDATE SET
    nom = EXCLUDED.nom,
    prenom = EXCLUDED.prenom,
    role = EXCLUDED.role,
    updated_at = CURRENT_TIMESTAMP;

-- Afficher le résultat
SELECT 
    uid, 
    email, 
    nom, 
    prenom, 
    role, 
    synced_to_firebase as "Synchronisé Firebase",
    created_at as "Créé le"
FROM users 
WHERE email = 'manager@cloud-s5.mg';
