# 📋 CHECKLIST - Transformação para App Real

## FASE 1: Email + Termos (Hoje - 1-2 horas)

### Email Verification
- [ ] Copiar `signup_page_v2.dart` conteúdo
- [ ] Usar `EmailVerificationServiceImpl` em signup
- [ ] Testar validação com emails reais
- [ ] Validar comportamento de erros

### Termos de Serviço
- [ ] Criar/atualizar `terms_of_service_page.dart`
- [ ] Integrar em fluxo de signup
- [ ] Testar scroll obrigatório
- [ ] Testar accept/reject flow

### Testes FASE 1
```bash
flutter test --verbose
```
- [ ] Todos os testes existentes passando
- [ ] Novos testes de email verification
- [ ] Novos testes de termo acceptance

**Resultado esperado**: Signup com email verificado + Termos aceitos ✅

---

## FASE 2: Google Sign-In Real (Amanhã - 1-2 horas)

### Google Cloud Setup
- [ ] Criar projeto em https://console.cloud.google.com
- [ ] Ativar Google Sign-In API
- [ ] Criar credencial OAuth 2.0
- [ ] Baixar JSON do projeto

### Firebase Setup
- [ ] Criar projeto em https://firebase.google.com/console
- [ ] Conectar ao Google Cloud Project
- [ ] Adicionar app Flutter for Web
- [ ] Copiar dados de configuração

### Integração em Código
- [ ] Atualizar `main.dart` com Firebase config
- [ ] Criar provider de `GoogleSignInServiceImpl`
- [ ] Atualizar `auth_bloc.dart` com lógica real
- [ ] Remover mock de Google Sign-In

### Testes FASE 2
- [ ] Testar login com conta Google real
- [ ] Testar foto de perfil sendo sincronizada
- [ ] Testar logout
- [ ] Testar erro quando cancela login

**Resultado esperado**: Login com Google funcional + Perfil sincronizado ✅

---

## FASE 3: Google AdMob (Próxima semana - 2-3 horas)

### AdMob Setup
- [ ] Criar conta em https://admob.google.com
- [ ] Criar App "No Topo"
- [ ] Gerar 3 Ad Unit IDs:
  - [ ] Banner ID
  - [ ] Interstitial ID
  - [ ] Rewarded ID

### Integração em Código
- [ ] Inicializar `MobileAds` em `main.dart`
- [ ] Adicionar `AdBannerWidget` na Home
- [ ] Adicionar `InterstitialAdWidget` entre navegação
- [ ] Adicionar `RewardedAdWidget` para incentivos
- [ ] Substituir Test IDs pelos IDs reais

### Testes FASE 3
- [ ] Testar Banner ads aparecem
- [ ] Testar Interstitial popup
- [ ] Testar Rewarded video
- [ ] Monitorar AdMob dashboard

**Resultado esperado**: Ads funcionando + Começar a gerar renda ✅

---

## FASE 4: Deploy Produção (Lançamento - 2-4 horas)

### Pré-Deploy Checklist
- [ ] Todos os testes passando
- [ ] App build sem warnings críticos
- [ ] Firebase conectado
- [ ] AdMob configurado
- [ ] Email verification ativa

### Deploy Firebase Hosting
```bash
# 1. Instalar Firebase CLI
npm install -g firebase-tools

# 2. Login
firebase login

# 3. Inicializar
firebase init

# 4. Build
flutter build web --release

# 5. Deploy
firebase deploy
```

- [ ] App disponível em https://seu-projeto.firebaseapp.com
- [ ] Testar todas as features em produção
- [ ] Monitorar logs e erros

### Lançamento
- [ ] Publicar no Google Play Store
- [ ] Publicar no Apple App Store
- [ ] Publicar no PWA (web)
- [ ] Anunciar nas redes sociais

**Resultado esperado**: App ao vivo para usuários reais 🚀

---

## RECURSOS NECESSÁRIOS

### Contas (GRATUITAS):
- ✅ Google Cloud (free tier)
- ✅ Firebase (free tier)
- ✅ Google AdMob (free para começar)
- ✅ Debounce.io (300 verificações/mês grátis)

### Tempo Total:
- Fase 1: ~1-2h
- Fase 2: ~1-2h
- Fase 3: ~2-3h
- Fase 4: ~2-4h
- **Total: 6-11 horas de desenvolvimento**

### Conhecimento Necessário:
- ✅ Flutter básico (você tem)
- ✅ BLoC pattern (você tem)
- ✅ Firebase (vamos aprender)
- ✅ Google APIs (vamos aprender)

---

## ARQUIVOS JÁ CRIADOS

```
✅ signup_page_v2.dart (nova)
✅ email_verification_service.dart (nova)
✅ google_signin_service_real.dart (nova)
✅ terms_of_service_page.dart (nova)
✅ ad_banner_widget.dart (nova)
✅ INTEGRAÇÃO_FEATURES_REAIS.md (este)
✅ CHECKLIST.md (você está aqui)
```

---

## COMO COMEÇAR AGORA?

### Opção 1: Quer que eu execute FASE 1 para você?
```
Responda: "Faz a FASE 1"
```

### Opção 2: Quer que eu execute FASE 2?
```
Responda: "Faz a FASE 2"
```

### Opção 3: Quer que eu execute tudo?
```
Responda: "Faz tudo"
```

### Opção 4: Quer fazer você mesmo (com minha ajuda)?
```
Responda: "Me ensina"
```

---

## ⚡ QUICK START (Executar agora)

```bash
# 1. Instalar pacotes
cd c:\Users\bruno\OneDrive\Desktop\C\no_topo
flutter pub get

# 2. Rodar testes atuais
flutter test

# 3. Build web
flutter build web --release

# 4. Servir localmente
cd build/web
python -m http.server 8000

# 5. Abrir no navegador
# http://localhost:8000
```

---

**Status**: 🟢 PRONTO PARA INÍCIO
**Responsável**: Bruno (Você decide)
**Prazo**: Quanto tempo quer gastar?
