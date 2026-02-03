# Script pour reinitialiser le mot de passe du manager dans Firebase
# Ce script suppose que vous avez acces a la console Firebase

Write-Host "Pour reinitialiser le compte manager dans Firebase:" -ForegroundColor Yellow
Write-Host ""
Write-Host "Option 1: Via Firebase Console" -ForegroundColor Cyan
Write-Host "1. Allez sur https://console.firebase.google.com" -ForegroundColor White
Write-Host "2. Selectionnez votre projet" -ForegroundColor White
Write-Host "3. Allez dans Authentication > Users" -ForegroundColor White
Write-Host "4. Trouvez manager@cloud-s5.mg" -ForegroundColor White
Write-Host "5. Cliquez sur les 3 points > Delete user" -ForegroundColor White
Write-Host "6. Ensuite, executez create_manager.ps1 pour recreer le compte" -ForegroundColor White
Write-Host ""
Write-Host "Option 2: Via l'API (necessite le token admin)" -ForegroundColor Cyan
Write-Host "Contactez l'administrateur Firebase pour supprimer et recreer le compte" -ForegroundColor White
Write-Host ""
Write-Host "Option 3: Utiliser le mode local temporairement" -ForegroundColor Cyan
Write-Host "Changez auth.mode=auto en auth.mode=local dans application.properties" -ForegroundColor White
Write-Host "Rebuild le projet et recreez le compte" -ForegroundColor White
