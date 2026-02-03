# Script pour supprimer le compte manager de Firebase via l'API Admin

Write-Host "Suppression du compte manager de Firebase..." -ForegroundColor Yellow

# D'abord, on doit se connecter avec un compte admin ou utiliser un token
# Pour l'instant, utilisons l'API Firebase REST pour supprimer

$firebaseApiKey = "AIzaSyDlN7kKauqgaI_YeXSLavCV976Ln3cDNAw"

# Liste les utilisateurs pour trouver l'UID du manager
Write-Host "Cette operation necessite les privileges admin Firebase." -ForegroundColor Red
Write-Host ""
Write-Host "Veuillez suivre ces etapes:" -ForegroundColor Cyan
Write-Host "1. Allez sur https://console.firebase.google.com" -ForegroundColor White
Write-Host "2. Selectionnez votre projet" -ForegroundColor White
Write-Host "3. Cliquez sur Authentication dans le menu" -ForegroundColor White
Write-Host "4. Trouvez l'utilisateur manager@cloud-s5.mg" -ForegroundColor White
Write-Host "5. Cliquez sur les 3 points a droite > Delete user" -ForegroundColor White
Write-Host "6. Confirmez la suppression" -ForegroundColor White
Write-Host ""
Write-Host "Ensuite, executez create_manager.ps1 pour recreer le compte avec le bon mot de passe." -ForegroundColor Green
