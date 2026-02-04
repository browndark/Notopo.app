# ☁️ SETUP AWS SES FREE TIER + FIREBASE FUNCTIONS

## 🎯 O que você vai ter

- ✅ **AWS SES FREE**: 62.000 emails/mês
- ✅ **Firebase Firestore FREE**: 50k leituras, 20k escritas/dia
- ✅ **Envio automático de código de 4 dígitos**
- ✅ **Custo**: R$ 0 (100% grátis)

---

## 1️⃣ SETUP AWS SES (Passo-a-passo)

### Passo 1: Criar conta AWS (se não tem)
```
1. Ir em: https://aws.amazon.com/pt/
2. Clique em "Criar conta"
3. Inserir email, senha, dados pessoais
4. Escolher plano FREE
5. Confirmar email
```

### Passo 2: Acessar AWS SES
```
1. Fazer login na conta AWS
2. Ir em: https://console.aws.amazon.com/ses/
3. Selecionar região: US East (N. Virginia) - tem melhor free tier
4. No menu à esquerda: Identities → Verified Identities
```

### Passo 3: Verificar email remetente
```
1. Clique em "Create identity"
2. Escolher "Email address"
3. Inserir seu email: seu.email@gmail.com
4. Clique em "Create"
5. Você receberá email de confirmação
6. Confirme clicando no link
7. ✅ Email verificado!
```

### Passo 4: Gerar credenciais AWS
```
1. Clique na foto de perfil (canto superior direito)
2. Vá para "Security credentials"
3. Copiar "Access Key ID" e "Secret Access Key"
4. ⚠️ GUARDE ESTE INFO! Não compartilhe!
```

---

## 2️⃣ SETUP FIREBASE FUNCTIONS

### Passo 1: Instalar Firebase CLI
```bash
npm install -g firebase-tools
```

### Passo 2: Fazer login
```bash
firebase login
```

### Passo 3: Inicializar Functions
```bash
cd seu-projeto
firebase init functions
```

Escolher:
- JavaScript
- Instalar dependências

### Passo 4: Instalar AWS SDK
```bash
cd functions
npm install aws-sdk
npm install --save-dev firebase-functions
```

### Passo 5: Copiar arquivo
Copie o arquivo `functions/send_verification_email.js` que criei para:
```
seu-projeto/functions/send_verification_email.js
```

### Passo 6: Configurar variáveis de ambiente
Criar arquivo `functions/.env.local`:
```
AWS_ACCESS_KEY_ID=sua_access_key_aqui
AWS_SECRET_ACCESS_KEY=sua_secret_key_aqui
SES_EMAIL_FROM=seu.email@gmail.com
```

---

## 3️⃣ SETUP FIRESTORE

### Passo 1: Criar banco de dados
```
1. Firebase Console: https://console.firebase.google.com
2. Selecionar seu projeto
3. À esquerda: "Firestore Database"
4. Clique em "Create Database"
5. Modo: Start in test mode
6. Localização: us-central1
7. Clique em "Create"
```

### Passo 2: Criar índice (opcional)
Firestore vai sugerir criar índice para a query:
```
collection: email_verifications
where: expiresAt < now
```

Clique em "Create" quando sugerir.

---

## 4️⃣ CONFIGURAR PERMISSÕES

### Para Firestore
No Firebase Console:
```
1. Firestore Database → Rules
2. Copiar as regras abaixo:

rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Qualquer um pode criar novo documento de verificação
    match /email_verifications/{email} {
      allow create: if request.auth != null || 
                       request.data.email != null;
      allow read, update: if request.auth.uid != null;
      allow delete: if request.auth.uid != null;
    }
    
  }
}

3. Clique em "Publish"
```

---

## 5️⃣ DEPLOY

### Fazer deploy das Functions
```bash
cd seu-projeto
firebase deploy --only functions
```

Você receberá uma URL como:
```
https://us-central1-seu-projeto.cloudfunctions.net/sendVerificationEmail
```

### Copiar URL e colar em:
`lib/src/features/auth/data/datasources/email_verification_service_real.dart`:

Linha ~110, descomentar e usar:
```dart
final response = await http.post(
  Uri.parse('https://us-central1-seu-projeto.cloudfunctions.net/sendVerificationEmail'),
  headers: {'Content-Type': 'application/json'},
  body: jsonEncode({
    'email': email,
    'code': code,
  }),
);
return response.statusCode == 200;
```

---

## 🧪 TESTANDO LOCALMENTE

### Antes de fazer deploy em produção

#### Teste 1: Simular envio
```dart
// Em email_verification_page.dart, adicionar log do código
print('🔐 CÓDIGO PARA TESTE: $code');
```

Abrir DevTools e ver o código no console.

#### Teste 2: Testar fluxo completo
```
1. Abrir app em http://localhost:8000
2. Criar conta
3. Insira seu email real
4. Clique "Verificar"
5. Você deve receber EMAIL com código
6. Copie código e insira no app
7. ✅ Email verificado!
```

---

## 💰 COSTS

### AWS SES FREE TIER
- **62.000 emails por mês** (FREE)
- Após 1 ano de contínuo: ainda grátis enquanto baixo volume
- Cobrado se passar de 62k/mês: $0.10 por 1000 emails

### Firebase FREE TIER
- **Firestore**: 50k leituras + 20k escritas/dia
- **Cloud Functions**: 2 milhões de invocações/mês
- Seu uso estimado: ~100 emails/mês = **GRÁTIS**

**Custo total por mês: R$ 0** ✅

---

## ⚠️ LIMITAÇÕES AWS SES

### Sandbox (Começo)
Quando cria conta, fica em "Sandbox":
- Só pode enviar para emails verificados
- Max 1 email/segundo
- Max 50 emails/dia

### Como sair do Sandbox
```
1. AWS Console → SES → Account dashboard
2. "Request production access"
3. Preencher formulário
4. Aprovar em 2-4 horas
5. Agora: Unlimited!
```

---

## 📧 TEMPLATE DO EMAIL

O email será enviado assim:

```
━━━━━━━━━━━━━━━━━━━━━━
      🚀 No Topo
━━━━━━━━━━━━━━━━━━━━━━

Verifique seu Email

Use o código abaixo para confirmar sua conta

┌─────────────┐
│   4 7 2 9   │  ← Código de 4 dígitos
└─────────────┘

Código válido por 10 minutos

⚠️ Nunca compartilhe este código!

Se não solicitou, ignore este email.

━━━━━━━━━━━━━━━━━━━━━━
© 2026 No Topo
━━━━━━━━━━━━━━━━━━━━━━
```

---

## 🔧 TROUBLESHOOTING

### Erro: "AWS credentials not found"
```
Solução:
1. Verificar arquivo .env.local em functions/
2. Ter AWS_ACCESS_KEY_ID e AWS_SECRET_ACCESS_KEY
3. Fazer: firebase deploy --only functions
```

### Erro: "Email not verified"
```
Solução:
1. Ir em AWS SES Console
2. Verified Identities
3. Verificar que seu email está lá
4. Confirmar o email de teste
```

### Erro: "Firestore permission denied"
```
Solução:
1. Firebase Console → Firestore Rules
2. Adicionar regra permitindo criar documentos
3. Publicar rules
```

### Não recebendo email
```
Solução:
1. Verificar spam/lixo
2. Usar email diferente (evita bloqueios)
3. Verificar logs em Firebase Console
4. Testar manualmente: AWS SES Console → Send test email
```

---

## ✅ CHECKLIST FINAL

- [ ] Conta AWS criada
- [ ] Email verificado em AWS SES
- [ ] Access Key e Secret Key copiados
- [ ] Firebase Functions criadas
- [ ] Arquivo `send_verification_email.js` copiado
- [ ] Variáveis de ambiente (.env.local) configuradas
- [ ] Firestore criado e pronto
- [ ] Functions deployadas
- [ ] URL da Cloud Function copiada
- [ ] Email verification service atualizado
- [ ] Testar fluxo completo

---

## 🚀 PRÓXIMAS ETAPAS

Após tudo configurado:

1. **Teste local** com http://localhost:8000
2. **Build para produção** com `flutter build web --release`
3. **Deploy no Firebase Hosting**
4. **Monitorar** via Firebase Console

---

**Custo Total**: R$ 0 ✅
**Emails/mês**: 62.000 FREE ✅
**Setup**: ~30 minutos ⏱️
**Status**: 🟢 PRONTO PARA IMPLEMENTAR

Qualquer dúvida, me chama! 🚀
