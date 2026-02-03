-- Création d'un compte MANAGER
-- Email: manager@cloud-s5.mg
-- Mot de passe: manager123
-- Le mot de passe est haché avec BCrypt

INSERT INTO users (uid, email, password_hash, role, nom, prenom, created_at, updated_at)
VALUES (
    'manager-cloud-s5-001',
    'manager@cloud-s5.mg',
    '$2a$10$8YLl5h5JZQx5JW5L5P5P5.5P5P5P5P5P5P5P5P5P5P5P5P5P5P5P5O',  -- mot de passe: manager123
    'MANAGER',
    'Admin',
    'Cloud S5',
    NOW(),
    NOW()
)
ON CONFLICT (email) DO NOTHING;

-- Note: Le hash ci-dessus est un exemple. Pour générer le vrai hash, exécutez ce code Java :
-- String hash = new BCryptPasswordEncoder().encode("manager123");
-- Ou utilisez l'endpoint de création d'utilisateur via l'API
