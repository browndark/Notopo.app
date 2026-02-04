# 🚀 Configuração para App Real - No Topo

## 1. GOOGLE SIGN-IN (Real)

### Passos para Ativar:

1. **Criar Projeto no Google Cloud Console**
   - Acesse: https://console.cloud.google.com
   - Crie um novo projeto "No Topo"

2. **Configurar OAuth 2.0**
   - Vá para "Credenciais" > "Criar Credenciais" > "ID do Cliente OAuth"
   - Selecione "Aplicativo Web"
   - Adicione URIs autorizados:
     - http://localhost:8000
     - https://seu-dominio.com
     - https://www.seu-dominio.com

3. **Para Android/iOS**
   - Gere SHA-1 do seu app: `keytool -list -v -keystore ~/.android/debug.keystore`
   - Adicione em "Credenciais" > "OAuth consent screen"

4. **Para Web (Flutter)**
   - Use o Client ID no seu `index.html`

### Credenciais Necessárias:
```
Google Client ID: YOUR_GOOGLE_CLIENT_ID
Google Client Secret: YOUR_GOOGLE_CLIENT_SECRET
```

---

## 2. FIREBASE AUTHENTICATION

### Setup:

1. **Criar Projeto no Firebase**
   - Acesse: https://console.firebase.google.com
   - Crie um novo projeto "No Topo"

2. **Habilitar Google Sign-In**
   - Vá para "Authentication" > "Sign-in method"
   - Ative "Google"
   - Configure o email de suporte

3. **Configurar para Web**
   - Registre seu app web no Firebase
   - Copie as credenciais e adicione ao `web/index.html`

4. **Configurar para iOS/Android** (Opcional)
   - Baixe `google-services.json` (Android)
   - Baixe `GoogleService-Info.plist` (iOS)
   - Coloque nos diretórios respectivos

---

## 3. EMAIL VERIFICATION

### Usar Serviço de Verificação Real:

Opções recomendadas:
- **Debounce**: https://debounce.io (grátis para 300/mês)
- **NeverBounce**: https://neverbounce.com (pago, mais preciso)
- **Mailcheck**: https://mailcheck.ai (grátis para verificações limitadas)

### Implementação:
```dart
// Em email_verification_service.dart, adicione sua API Key
static const String _apiKey = 'sua_chave_api_aqui';
```

---

## 4. MONETIZAÇÃO - GOOGLE ADMOB

### Setup AdMob:

1. **Criar Conta no Google AdMob**
   - Acesse: https://admob.google.com
   - Cadastre seu app
   - Você receberá: `App ID` e `Ad Unit IDs`

2. **Ad Unit IDs que você precisa:**
   - Banner Ad: ca-app-pub-xxxxxxxxxxxxxxxx/xxxxxxxx
   - Interstitial Ad: ca-app-pub-xxxxxxxxxxxxxxxx/xxxxxxxx
   - Rewarded Ad: ca-app-pub-xxxxxxxxxxxxxxxx/xxxxxxxx

3. **Para Teste**
   - Banner Test ID: `ca-app-pub-3940256099942544/6300978111`
   - Interstitial Test ID: `ca-app-pub-3940256099942544/1033173712`
   - Rewarded Test ID: `ca-app-pub-3940256099942544/5224354917`

4. **Implementação**
   - Adicione em `web/index.html` (se necessário)
   - Use os `Ad Unit IDs` reais em produção
   - Em teste, use os IDs acima

---

## 5. ARQUIVO: firebase.json

```json
{
  "hosting": {
    "public": "build/web",
    "ignore": ["firebase.json", "**/.*", "**/node_modules/**"],
    "rewrites": [
      {
        "source": "**",
        "destination": "/index.html"
      }
    ]
  }
}
```

---

## 6. ARQUIVO: web/index.html

Adicione antes de `</head>`:

```html
<!-- Google Sign-In -->
<script src="https://accounts.google.com/gsi/client" async defer></script>

<!-- Firebase -->
<script src="https://www.gstatic.com/firebasejs/10.0.0/firebase-app.js"></script>
<script src="https://www.gstatic.com/firebasejs/10.0.0/firebase-auth.js"></script>

<script>
  // Initialize Firebase
  const firebaseConfig = {
    apiKey: "YOUR_API_KEY",
    authDomain: "seu-projeto.firebaseapp.com",
    projectId: "seu-projeto",
    storageBucket: "seu-projeto.appspot.com",
    messagingSenderId: "xxxxxxxxxxxxx",
    appId: "1:xxxxxxxxxxxxx:web:xxxxxxxxxxxxx"
  };
  
  firebase.initializeApp(firebaseConfig);
</script>

<!-- Google AdMob -->
<script async src="https://pagead2.googlesyndication.com/pagead/js/adsbygoogle.js?client=ca-app-pub-xxxxxxxxxxxxxxxx"
     crossorigin="anonymous"></script>
```

---

## 7. VARIÁVEIS DE AMBIENTE

Crie arquivo `.env`:

```
GOOGLE_CLIENT_ID=seu_google_client_id
GOOGLE_CLIENT_SECRET=seu_google_client_secret
FIREBASE_API_KEY=sua_firebase_api_key
EMAIL_VERIFICATION_API_KEY=sua_chave_email_verification
ADMOB_APP_ID=seu_admob_app_id
```

---

## 8. DEPLOYMENT - FIREBASE HOSTING

### Passos:

```bash
# 1. Instale Firebase CLI
npm install -g firebase-tools

# 2. Login
firebase login

# 3. Inicialize Firebase no seu projeto
firebase init hosting

# 4. Build do app
flutter build web --release

# 5. Deploy
firebase deploy

# Seu app estará em: https://seu-projeto.firebaseapp.com
```

---

## 9. TERMOS DE SERVIÇO

✅ Página criada: `lib/src/features/auth/presentation/pages/terms_of_service_page.dart`

Atualize com:
- Email de contato real
- Política de privacidade real
- Links para suas redes sociais

---

## 10. CHECKLIST ANTES DO LANÇAMENTO

- [ ] Google Sign-In funcionando com contas reais
- [ ] Email verification ativo
- [ ] Terms of Service página completa
- [ ] AdMob configurado com Ad Unit IDs reais
- [ ] Firebase Hosting deployado
- [ ] SSL/HTTPS ativo
- [ ] Privacy Policy publicada
- [ ] Contact email funcional
- [ ] App testado em produção
- [ ] Analytics ativado (Firebase)
- [ ] Error tracking ativado (Sentry/Firebase Crashlytics)
- [ ] Database backup configurado

---

## 11. ESTIMATIVA DE GANHOS ADMOB

**Para Blog/App com 10k users/mês:**
- CPM Médio (Banner): $1-3
- RPM Médio: $0.50-1.50
- **Ganho estimado: $50-150/mês**

**Com Interstitial + Rewarded (melhor otimização):**
- CPM Médio: $2-5
- **Ganho estimado: $200-500/mês**

*Notas: Valores variam por país, niche, e qualidade de tráfego*

---

## 📞 SUPORTE

Para dúvidas sobre cada serviço:
- **Google Cloud**: https://cloud.google.com/support
- **Firebase**: https://firebase.google.com/support
- **Google AdMob**: https://support.google.com/admob
- **Email Verification APIs**: Consulte documentação do serviço

---

**Status**: 📋 Documento de Configuração para Lançamento Real
