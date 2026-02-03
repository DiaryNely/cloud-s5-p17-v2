# Attendre que PostgreSQL soit pret
Write-Host "Attente que PostgreSQL soit pret..." -ForegroundColor Yellow
Start-Sleep -Seconds 3

Write-Host "Creation du compte manager dans PostgreSQL..." -ForegroundColor Cyan

try {
    # Exécuter le script SQL via docker exec
    $result = docker exec -i cloud-s5-postgres psql -U postgres -d cloud_s5 -f - < create_manager_direct.sql
    
    Write-Host ""
    Write-Host "Compte manager cree avec succes dans PostgreSQL!" -ForegroundColor Green
    Write-Host "Email: manager@cloud-s5.mg" -ForegroundColor White
    Write-Host "Password: manager123" -ForegroundColor White
    Write-Host "Role: MANAGER" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Resultat:" -ForegroundColor Cyan
    Write-Host $result
    Write-Host ""
    Write-Host "Note: Le compte n'est pas encore synchronise avec Firebase." -ForegroundColor Yellow
    Write-Host "Connectez-vous avec le compte manager et utilisez le bouton de synchronisation." -ForegroundColor Yellow
} catch {
    Write-Host ""
    Write-Host "Erreur lors de la creation du compte:" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
}
