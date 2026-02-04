# ✅ PRÉ-REQUISITOS PARA DEPLOY

## 1️⃣ Projeto Firebase Criado

```
OBRIGATÓRIO: Criar projeto em https://console.firebase.google.com

Nome sugerido: no-topo-app
Ativar: 
  ✓ Authentication (Google)
  ✓ Firestore Database
  ✓ Cloud Functions
  ✓ Hosting
```

**Status:** [ ] Não feito  [ ] EM PROGRESSO  [X] FEITO

---

## 2️⃣ Credenciais Firebase Coletadas

```
Arquivo: .env
Obtenha em: Firebase Console → Settings → General

FIREBASE_API_KEY=               ← Copie do Web config
FIREBASE_AUTH_DOMAIN=           ← Copie do Web config
FIREBASE_PROJECT_ID=no-topo-app ← Seu ID do projeto
FIREBASE_STORAGE_BUCKET=        ← Copie do Web config
FIREBASE_MESSAGING_SENDER_ID=   ← Copie do Web config
FIREBASE_APP_ID=                ← Copie do Web config
```

**Status:** [ ] Não feito  [ ] EM PROGRESSO  [ ] FEITO

---

## 3️⃣ Credenciais AWS SES

```
Arquivo: functions/.env.local
JÁ PREENCHIDO:

AWS_REGION=us-east-1
AWS_ACCESS_KEY_ID=AKIAW2MTCCLZD4CP24FJ
AWS_SECRET_ACCESS_KEY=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
AWS_SES_SENDER_EMAIL=brunodecastro2909@gmail.com
```

**Status:** [X] FEITO

---

## 4️⃣ Firebase CLI Instalado

```powershell
npm install -g firebase-tools
firebase --version
```

**Status:** [X] FEITO

---

## 5️⃣ Fazer Login Firebase

```powershell
firebase login
# Ou use este script:
.\DEPLOY.ps1
```

**Status:** [ ] Não feito  [ ] EM PROGRESSO  [ ] FEITO

---

## 6️⃣ Cloud Function Deployada

```powershell
firebase deploy --only functions
# Nota: Salve a URL retornada!
# https://us-central1-no-topo-app.cloudfunctions.net/sendVerificationEmail
```

**Status:** [ ] Não feito  [ ] EM PROGRESSO  [ ] FEITO

---

## 7️⃣ App Atualizado com URL Function

```dart
// Arquivo: lib/src/features/auth/data/datasources/email_verification_service_real.dart
// Procure por: cloudFunctionUrl
// Substitua com: https://us-central1-no-topo-app.cloudfunctions.net/sendVerificationEmail
```

**Status:** [ ] Não feito  [ ] EM PROGRESSO  [ ] FEITO

---

## 8️⃣ App Recompilado

```powershell
cd "c:\Users\bruno\OneDrive\Desktop\C\no_topo"
flutter build web --release
```

**Status:** [X] FEITO

---

## 9️⃣ Hosting Deployado

```powershell
firebase deploy --only hosting
```

**Status:** [ ] Não feito  [ ] EM PROGRESSO  [ ] FEITO

---

## 🧪 Teste Final

```
1. Acesse: https://no-topo-app.firebaseapp.com
2. Clique em "Sign Up"
3. Digite seu email
4. Você deve receber um email com código 4 dígitos
5. Digite o código para verificar email
6. Se funcionou, parabéns! 🎉
```

**Status:** [ ] Não testado  [ ] EM PROGRESSO  [ ] FUNCIONANDO

---

## 📞 Comandos Rápidos

### Login
```powershell
firebase login
```

### Ver logs da função
```powershell
firebase functions:log
```

### Lista de funções deployadas
```powershell
firebase functions:list
```

### Redeploy apenas função
```powershell
firebase deploy --only functions:sendVerificationEmail
```

### Redeploy apenas hosting
```powershell
firebase deploy --only hosting
```

---

## 🆘 Troubleshooting

### Erro: "Module not found"
```powershell
cd functions
npm install
```

### Erro: "Permission denied"
```powershell
firebase logout
firebase login --reauth
```

### Erro: "Cloud Function returns 404"
- Verificar URL no app
- Checar logs: `firebase functions:log`
- Verificar CORS em `functions/index.js`

### Email não chega
1. Verificar se email está verificado no AWS SES
2. Ver logs: `firebase functions:log`
3. Testar com curl:
```powershell
$url = "https://us-central1-no-topo-app.cloudfunctions.net/sendVerificationEmail"
$body = @{
    email = "seu-email@gmail.com"
    code = "1234"
    userId = "test"
} | ConvertTo-Json

Invoke-WebRequest -Uri $url -Method POST -Body $body -ContentType "application/json"
```

---

## ✅ Tudo pronto quando:

- [X] Firebase CLI instalado
- [X] Cloud Function pronta
- [X] App compilado
- [ ] Projeto Firebase criado
- [ ] Login Firebase feito
- [ ] Cloud Function deployada
- [ ] App testado e funcionando

---

**Próximo passo: Execute `.\DEPLOY.ps1` quando estiver pronto!** 🚀
