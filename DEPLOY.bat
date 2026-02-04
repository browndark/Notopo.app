@echo off
REM Deploy Firebase - Execute este arquivo na sua máquina local

echo.
echo ========================================
echo Firebase Deploy Script para No Topo App
echo ========================================
echo.

echo Step 1: Fazer login no Firebase...
echo Abra o navegador no link que aparecer e siga as instruções
firebase login

echo.
echo Step 2: Navegar para pasta do projeto...
cd "c:\Users\bruno\OneDrive\Desktop\C\no_topo"

echo.
echo Step 3: Inicializar Firebase (se for primeira vez)...
firebase init

echo.
echo Step 4: Deploy Cloud Function...
firebase deploy --only functions

echo.
echo Step 5: Deploy Hosting...
firebase deploy --only hosting

echo.
echo ========================================
echo Deploy concluído!
echo ========================================
echo.

pause
