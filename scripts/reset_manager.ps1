# Script pour supprimer et recreer le compte manager

Write-Host "==================================" -ForegroundColor Cyan
Write-Host "Reinitialisation du compte manager" -ForegroundColor Cyan
Write-Host "==================================" -ForegroundColor Cyan
Write-Host ""

# Etape 1: Trouver l'UID du manager dans PostgreSQL
Write-Host "1. Recherche du compte manager..." -ForegroundColor Yellow

$managerUid = docker exec cloud-s5-postgres psql -U postgres -d cloud_s5 -t -c "SELECT uid FROM users WHERE email = 'manager@cloud-s5.mg';" 2>$null | ForEach-Object { $_.Trim() }

if ($managerUid) {
    Write-Host "   Compte trouve avec UID: $managerUid" -ForegroundColor Green
    
    # Etape 2: Supprimer de PostgreSQL
    Write-Host "2. Suppression du compte PostgreSQL..." -ForegroundColor Yellow
    docker exec cloud-s5-postgres psql -U postgres -d cloud_s5 -c "DELETE FROM users WHERE email = 'manager@cloud-s5.mg';" | Out-Null
    Write-Host "   Compte supprime de PostgreSQL" -ForegroundColor Green
} else {
    Write-Host "   Aucun compte trouve en local" -ForegroundColor Gray
}

# Etape 3: Instructions pour Firebase
Write-Host ""
Write-Host "3. Suppression dans Firebase (IMPORTANT):" -ForegroundColor Yellow
Write-Host "   Allez sur: https://console.firebase.google.com" -ForegroundColor White
Write-Host "   > Authentication > Users" -ForegroundColor White
Write-Host "   > Trouvez manager@cloud-s5.mg" -ForegroundColor White
Write-Host "   > Cliquez sur les 3 points > Delete user" -ForegroundColor White
Write-Host ""

Read-Host "Appuyez sur Entree apres avoir supprime le compte dans Firebase"

# Etape 4: Recreer le compte
Write-Host ""
Write-Host "4. Recreation du compte manager..." -ForegroundColor Yellow
Start-Sleep -Seconds 2

$body = @{
    email = "manager@cloud-s5.mg"
    password = "manager123"
    role = "MANAGER"
    nom = "Admin"
    prenom = "Manager"
} | ConvertTo-Json

try {
    $response = Invoke-RestMethod -Uri "http://localhost:8083/api/auth/register" `
        -Method Post `
        -Body $body `
        -ContentType "application/json"

    Write-Host ""
    Write-Host "================================" -ForegroundColor Green
    Write-Host "COMPTE MANAGER CREE AVEC SUCCES!" -ForegroundColor Green
    Write-Host "================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "Email:    manager@cloud-s5.mg" -ForegroundColor White
    Write-Host "Password: manager123" -ForegroundColor White
    Write-Host "Role:     MANAGER" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "UID: $($response.uid)" -ForegroundColor Gray
    Write-Host "Provider: $($response.provider)" -ForegroundColor Gray
    
} catch {
    Write-Host ""
    Write-Host "ERREUR lors de la creation:" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    
    if ($_.Exception.Response) {
        $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
        $responseBody = $reader.ReadToEnd()
        Write-Host "Details: $responseBody" -ForegroundColor Red
    }
}
