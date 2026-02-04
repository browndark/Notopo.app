# Deploy Firebase para No Topo App
# Execute: powershell -ExecutionPolicy Bypass -File "DEPLOY.ps1"

Write-Host "`n========================================`n" -ForegroundColor Cyan
Write-Host "Firebase Deploy - No Topo App" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Cyan

# Step 1: Verificar se está no diretório correto
$projectPath = "c:\Users\bruno\OneDrive\Desktop\C\no_topo"
if (-not (Test-Path $projectPath)) {
    Write-Host "❌ Projeto não encontrado em $projectPath" -ForegroundColor Red
    exit 1
}

Write-Host "✅ Projeto encontrado: $projectPath`n" -ForegroundColor Green
Set-Location $projectPath

# Step 2: Verificar Firebase CLI
Write-Host "Verificando Firebase CLI..." -ForegroundColor Yellow
$firebaseVersion = firebase --version
Write-Host "✅ Firebase CLI: $firebaseVersion`n" -ForegroundColor Green

# Step 3: Login Firebase
Write-Host "Step 1/4: Fazer login no Firebase..." -ForegroundColor Cyan
Write-Host "Será aberto seu navegador. Faça login com sua conta Google.`n" -ForegroundColor Yellow
firebase login

# Step 4: Inicializar Firebase (se necessário)
if (-not (Test-Path ".firebaserc")) {
    Write-Host "`nStep 2/4: Inicializando Firebase..." -ForegroundColor Cyan
    firebase init --json
}

# Step 5: Deploy Cloud Function
Write-Host "`nStep 3/4: Deployando Cloud Function..." -ForegroundColor Cyan
firebase deploy --only functions

# Step 6: Deploy Hosting
Write-Host "`nStep 4/4: Deployando Hosting..." -ForegroundColor Cyan
firebase deploy --only hosting

Write-Host "`n========================================`n" -ForegroundColor Cyan
Write-Host "✅ Deploy concluído com sucesso!" -ForegroundColor Green
Write-Host "Sua app estará em: https://no-topo-app.firebaseapp.com`n" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Cyan

pause
