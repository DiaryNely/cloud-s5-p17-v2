-- Migration: Ajouter les colonnes de synchronisation Firebase aux signalements
-- Exécuter ce script si la base de données existe déjà

-- Ajouter la colonne synced_to_firebase si elle n'existe pas
DO $$ 
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='signalements' AND column_name='synced_to_firebase') THEN
        ALTER TABLE signalements ADD COLUMN synced_to_firebase BOOLEAN DEFAULT FALSE;
    END IF;
END $$;

-- Ajouter la colonne firebase_id si elle n'existe pas
DO $$ 
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name='signalements' AND column_name='firebase_id') THEN
        ALTER TABLE signalements ADD COLUMN firebase_id VARCHAR(128);
    END IF;
END $$;

-- Créer l'index si nécessaire
CREATE INDEX IF NOT EXISTS idx_signalements_synced ON signalements(synced_to_firebase);

-- Afficher le résultat
SELECT 
    'Migration terminée!' as message,
    COUNT(*) as total_signalements,
    COUNT(*) FILTER (WHERE synced_to_firebase = false) as non_synchronises
FROM signalements;
