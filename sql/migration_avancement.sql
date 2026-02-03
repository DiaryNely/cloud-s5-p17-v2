-- Migration: Création de la table d'historique des signalements
-- Date: 2026-02-03

-- Créer la table d'historique des changements de statut
CREATE TABLE IF NOT EXISTS signalement_historique (
    id SERIAL PRIMARY KEY,
    signalement_id BIGINT NOT NULL,
    status VARCHAR(50) NOT NULL,
    date_changement TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    commentaire TEXT,
    CONSTRAINT fk_signalement_historique 
        FOREIGN KEY (signalement_id) 
        REFERENCES signalements(id) 
        ON DELETE CASCADE
);

-- Index pour améliorer les performances des requêtes
CREATE INDEX IF NOT EXISTS idx_historique_signalement_id ON signalement_historique(signalement_id);
CREATE INDEX IF NOT EXISTS idx_historique_date ON signalement_historique(date_changement);

-- Insérer l'historique initial pour les signalements existants
-- (Statut NOUVEAU à la date de création)
INSERT INTO signalement_historique (signalement_id, status, date_changement, commentaire)
SELECT id, 'NOUVEAU', created_at, 'Migration - État initial'
FROM signalements
WHERE id NOT IN (SELECT DISTINCT signalement_id FROM signalement_historique);

-- Insérer l'historique EN_COURS pour les signalements en cours
INSERT INTO signalement_historique (signalement_id, status, date_changement, commentaire)
SELECT id, 'EN_COURS', updated_at, 'Migration - Passage en cours'
FROM signalements
WHERE status = 'EN_COURS'
AND id NOT IN (SELECT signalement_id FROM signalement_historique WHERE status = 'EN_COURS');

-- Insérer l'historique TERMINE pour les signalements terminés
INSERT INTO signalement_historique (signalement_id, status, date_changement, commentaire)
SELECT id, 'EN_COURS', COALESCE(updated_at, created_at) - INTERVAL '1 day', 'Migration - Passage en cours'
FROM signalements
WHERE status = 'TERMINE'
AND id NOT IN (SELECT signalement_id FROM signalement_historique WHERE status = 'EN_COURS');

INSERT INTO signalement_historique (signalement_id, status, date_changement, commentaire)
SELECT id, 'TERMINE', updated_at, 'Migration - Terminé'
FROM signalements
WHERE status = 'TERMINE'
AND id NOT IN (SELECT signalement_id FROM signalement_historique WHERE status = 'TERMINE');
