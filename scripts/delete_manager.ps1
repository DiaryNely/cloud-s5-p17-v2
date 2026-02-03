# Script pour supprimer le compte manager de PostgreSQL

Write-Host "🗑️  Suppression du compte manager..." -ForegroundColor Yellow

# Connexion à PostgreSQL et suppression de l'utilisateur
$env:PGPASSWORD = "postgres123"
$deleteQuery = "DELETE FROM users WHERE email = 'manager@cloud-s5.mg';"

try {
    # Utiliser psql pour se connecter et exécuter la requête
    docker exec cloud-s5-postgres psql -U postgres -d cloud_s5 -c $deleteQuery
    
    Write-Host "✅ Compte manager supprimé avec succès!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Vous pouvez maintenant redémarrer le serveur et recréer le compte." -ForegroundColor Cyan
} catch {
    Write-Host "❌ Erreur lors de la suppression: $_" -ForegroundColor Red
}
