-- Cloud S5 - PostgreSQL Schema for Offline Auth
-- This script runs automatically when the Docker container is created

-- Users table
CREATE TABLE IF NOT EXISTS users (
    id BIGSERIAL PRIMARY KEY,
    uid VARCHAR(128) UNIQUE NOT NULL,  -- Local UUID or Firebase UID after sync
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    nom VARCHAR(100),
    prenom VARCHAR(100),
    num_etu VARCHAR(50),
    role VARCHAR(50) DEFAULT 'UTILISATEUR',
    synced_to_firebase BOOLEAN DEFAULT FALSE,  -- Synchronization status
    firebase_uid VARCHAR(128),  -- Firebase UID after sync
    login_attempts INTEGER DEFAULT 0,
    blocked_until TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Roles table (reference data)
CREATE TABLE IF NOT EXISTS roles (
    id SERIAL PRIMARY KEY,
    libelle VARCHAR(50) UNIQUE NOT NULL,
    description TEXT
);

-- Insert default roles
INSERT INTO roles (libelle, description) VALUES
    ('VISITEUR', 'Peut seulement voir la carte'),
    ('UTILISATEUR', 'Peut signaler des incidents'),
    ('MANAGER', 'Peut gérer les signalements et utilisateurs')
ON CONFLICT (libelle) DO NOTHING;

-- Sessions table (for JWT refresh tokens or session tracking)
CREATE TABLE IF NOT EXISTS sessions (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
    token_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMP NOT NULL,
    revoked BOOLEAN DEFAULT FALSE,
    device_info VARCHAR(255),
    ip_address VARCHAR(50)
);

-- Sync queue for offline-to-Firebase synchronization
CREATE TABLE IF NOT EXISTS sync_queue (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
    action VARCHAR(50) NOT NULL,  -- 'CREATE', 'UPDATE', 'DELETE'
    payload JSONB,
    status VARCHAR(50) DEFAULT 'PENDING',  -- 'PENDING', 'SYNCED', 'FAILED'
    attempts INTEGER DEFAULT 0,
    last_attempt TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Signalements table
CREATE TABLE IF NOT EXISTS signalements (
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
    synced_to_firebase BOOLEAN DEFAULT FALSE,  -- État de synchronisation Firebase
    firebase_id VARCHAR(128),  -- ID Firebase après sync
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Index for faster queries
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_users_synced ON users(synced_to_firebase);
CREATE INDEX IF NOT EXISTS idx_sync_queue_status ON sync_queue(status);
CREATE INDEX IF NOT EXISTS idx_signalements_status ON signalements(status);
CREATE INDEX IF NOT EXISTS idx_signalements_user_uid ON signalements(user_uid);
CREATE INDEX IF NOT EXISTS idx_signalements_synced ON signalements(synced_to_firebase);

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Trigger for auto-updating updated_at
DROP TRIGGER IF EXISTS update_users_updated_at ON users;
CREATE TRIGGER update_users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_signalements_updated_at ON signalements;
CREATE TRIGGER update_signalements_updated_at
    BEFORE UPDATE ON signalements
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();
