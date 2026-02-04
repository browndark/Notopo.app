# 🔧 Guia Passo a Passo - Deploy Firebase + Cloud Function

## Etapa 1: Criar Projeto Firebase

### 1.1 No console Firebase

1. Acesse https://console.firebase.google.com
2. Clique em **"Criar projeto"**
3. Nome: `no-topo-app`
4. Clique em **"Continuar"**
5. Desabilite Google Analytics (podemos ativar depois)
6. Clique em **"Criar projeto"**
7. Aguarde completar (2-3 minutos)

### 1.2 Ativar serviços necessários

1. No menu lateral, vá para **"Compilação"**
2. Ative:
   - **Authentication** (Google Sign-In)
   - **Firestore Database**
   - **Cloud Functions**
   - **Hosting**

---

## Etapa 2: Instalar Firebase CLI

```powershell
npm install -g firebase-tools
```

Verificar instalação:
```powershell
firebase --version
```

---

## Etapa 3: Login Firebase

```powershell
firebase login
```

- Abre navegador
- Aceita permissões
- Volta para terminal (diz "✔ Success!")

---

## Etapa 4: Inicializar Firebase no Projeto

```powershell
cd "c:\Users\bruno\OneDrive\Desktop\C\no_topo"
firebase init
```

Respostas esperadas:
```
? Which Firebase features do you want to set up?
  → Selecionar: Functions, Hosting

? What language for Cloud Functions? 
  → JavaScript

? Do you want to use ESLint?
  → No

? Do you want to install dependencies?
  → Yes

? What do you want to use as your public directory?
  → build/web

? Configure as a single-page app?
  → Yes
```

---

## Etapa 5: Conectar Credenciais Firebase ao App

### 5.1 Obter credenciais Firebase

1. No console Firebase, vá para: **Configurações do Projeto** (⚙️)
2. Selecione aba: **"Contas de Serviço"**
3. Copie `projectId` (ex: `no-topo-app`)
4. Vá para aba: **"Seu aplicativo"**
5. Clique em **"Criar app"** → **Web** (</> icon)
6. Nome do app: `No Topo Web`
7. Copie o config JSON

### 5.2 Atualizar .env

Atualize `C:\Users\bruno\OneDrive\Desktop\C\no_topo\.env`:

```
FIREBASE_API_KEY=SEU_API_KEY_DO_CONFIG
FIREBASE_AUTH_DOMAIN=no-topo-app.firebaseapp.com
FIREBASE_PROJECT_ID=no-topo-app
FIREBASE_STORAGE_BUCKET=no-topo-app.appspot.com
FIREBASE_MESSAGING_SENDER_ID=SEU_SENDER_ID_DO_CONFIG
FIREBASE_APP_ID=SEU_APP_ID_DO_CONFIG
```

---

## Etapa 6: Deploy Cloud Function

### 6.1 Verificar credenciais SES

```powershell
cd "c:\Users\bruno\OneDrive\Desktop\C\no_topo\functions"
cat .env.local
```

Deve ter:
```
AWS_REGION=us-east-1
AWS_ACCESS_KEY_ID=AKIAW2MTCCLZD4CP24FJ
AWS_SECRET_ACCESS_KEY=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
AWS_SES_SENDER_EMAIL=brunodecastro2909@gmail.com
```

### 6.2 Deploy

```powershell
cd "c:\Users\bruno\OneDrive\Desktop\C\no_topo"
firebase deploy --only functions
```

**Aguarde 2-3 minutos...**

Procure por mensagem como:
```
✓ Function URL (sendVerificationEmail): 
  https://us-central1-no-topo-app.cloudfunctions.net/sendVerificationEmail
```

**COPIE ESSA URL!**

---

## Etapa 7: Atualizar App com URL Cloud Function

### 7.1 Abrir arquivo

`lib/src/features/auth/data/datasources/email_verification_service_real.dart`

### 7.2 Procurar por:

```dart
const String cloudFunctionUrl = 'https://us-central1-no-topo-app.cloudfunctions.net/sendVerificationEmail';
```

### 7.3 Substituir por:

```dart
const String cloudFunctionUrl = 'https://us-central1-SEU-PROJETO.cloudfunctions.net/sendVerificationEmail';
```

---

## Etapa 8: Recompilar App

```powershell
cd "c:\Users\bruno\OneDrive\Desktop\C\no_topo"
flutter build web --release
```

---

## Etapa 9: Deploy Web

### 9.1 Se for primeira vez

```powershell
firebase deploy --only hosting
```

### 9.2 Se já foi deployado antes

```powershell
firebase deploy --only hosting
```

**Sua app estará em:** `https://no-topo-app.firebaseapp.com`

---

## ✅ Checklist Final

- [ ] Projeto Firebase criado
- [ ] Credenciais Firebase obtidas
- [ ] `.env` atualizado com Firebase
- [ ] `functions/.env.local` com AWS SES
- [ ] Cloud Function deployada
- [ ] URL copiada e atualizada no app
- [ ] App recompilado
- [ ] Hosting deployado
- [ ] Teste manual de email

---

## 🧪 Teste Email

1. Acesse: `https://no-topo-app.firebaseapp.com`
2. Faça signup com seu email
3. Você deve receber um email com código 4 dígitos
4. Digite o código para verificar

**Se chegou até aqui, parabéns! 🎉**

---

## ❓ Troubleshooting

### Erro: "Module not found"
```powershell
cd functions
npm install
```

### Erro: "Permission denied"
```powershell
firebase login
```

### Erro: "Cloud Function returns 404"
- Verifique se a URL está correta no app
- Verifique se a Cloud Function foi deployada: `firebase functions:list`

### Email não chega
- Verifique se email está verificado no AWS SES
- Verifique logs: `firebase functions:log`

---

**Próximo passo: Implementar Google AdMob para monetização! 💰**
