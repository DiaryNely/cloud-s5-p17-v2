# Projet Cloud S5 — TODO

Date: 2026-01-17

Remarque importante : chaque tâche terminée doit être TESTÉE immédiatement avant de passer à la suivante.

## Statut global

- API Auth : endpoints principaux présents (`/api/auth/register`, `/api/auth/login`, `/api/auth/users/{uid}`, `/api/auth/reset-block/{uid}`).
- Security : `SecurityConfig` en place pour autoriser `/api/auth/**` et page de login par défaut.
- Firebase : initialisation via `FirebaseConfig` (vérifier la clé `src/main/resources/firebase-service-account.json`).

## Liste des tâches

1. Vérifier connexion Firebase
   - Status: not-started
   - Description: Confirmer que `src/main/resources/firebase-service-account.json` est valide et que l'API peut se connecter à Firebase (ou préparer une base locale Docker si pas de connexion).

2. Endpoints Auth API
   - Status: completed
   - Description: `/api/auth/register`, `/api/auth/login`, `/api/auth/users/{uid}`, `/api/auth/reset-block/{uid}` (implémentés).

3. Sécurité et accès
   - Status: completed
   - Description: `SecurityConfig` ajouté; identifiants de test locaux dans `application.properties` (`admin` / `admin123`).

4. Limiter tentatives de connexion
   - Status: not-started
   - Description: Implémenter le comptage des tentatives (par compte), blocage automatique après N tentatives paramétrables (par défaut N=3), endpoint de réinitialisation.

5. Durée de vie des sessions
   - Status: not-started
   - Description: Décider JWT vs Spring Session et implémenter expiration.

6. Gestion offline (Docker)
   - Status: not-started
   - Description: `docker-compose` avec DB locale (Postgres), Redis (tentatives) et serveur de tuiles (TileServer) pour fonctionnement hors-ligne.

7. Module Cartes
   - Status: not-started
   - Description: Préparer serveur de tuiles et importer Antananarivo (OSM), utiliser Leaflet côté web.

8. Documentation API (Swagger/OpenAPI)
   - Status: not-started
   - Description: Ajouter Springdoc OpenAPI et documenter tous les endpoints.

9. Web App minimal
   - Status: not-started
   - Description: Front-end pour tester l'API (login/inscription, affchage carte, rôle Manager/Utilisateur/Visiteur).

10. Mobile prototype (APK)
    - Status: not-started
    - Description: Application mobile minimale (utilise Firebase en ligne pour auth et synchronisation).

11. Tests & CI
    - Status: not-started
    - Description: Ajouter tests unitaires/integration et pipeline (GitHub Actions).

12. Sécurité & nettoyage
    - Status: not-started
    - Description: Ne pas committer la clé Firebase, ajouter `.gitignore`, utiliser variable d'environnement `GOOGLE_APPLICATION_CREDENTIALS`.

13. Livrables & documentation technique
    - Status: not-started
    - Description: MCD, scénarios d'utilisation avec captures, liste des membres, README, guide de déploiement.

---

Prochaine action recommandée : choisir une des tâches prioritaires suivantes à exécuter maintenant :

- Vérifier la connexion Firebase (redémarrer l'app et tester `POST /api/auth/register` avec `Content-Type: application/json`).
- Implémenter le comptage des tentatives (choix de stockage : Redis ou DB locale).
- Ajouter Swagger/OpenAPI.

Indiquez laquelle vous voulez que je fasse en premier — je l'implémente et on TESTE immédiatement.
