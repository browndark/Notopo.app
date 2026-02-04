# AWS SES - Resumo Rápido (5 Passos) ⚡

## 🎯 O que você precisa fazer:

### **Passo 1: Criar Conta AWS**
- Vá para: https://aws.amazon.com/pt/free/
- Crie conta (pede cartão, mas não cobra)
- Confirme por SMS

### **Passo 2: Verificar Email no SES**
- Console AWS → SES (mudar região para us-east-1)
- Create Identity → Email address
- Digite seu email
- Confirme o link que chegar no email

### **Passo 3: Criar Usuário IAM com Permissões**
- AWS Console → IAM → Users
- Create user: `ses-email-sender`
- Attach policy: `AmazonSesSendingAccess`
- Security credentials → Create access key
- **COPIE**: Access Key ID e Secret Access Key

### **Passo 4: Adicionar Credenciais ao Firebase**
- Firebase Console → Cloud Functions
- Sua função: `send_verification_email`
- Add Runtime environment variables:
  ```
  AWS_ACCESS_KEY_ID=seu_access_key_aqui
  AWS_SECRET_ACCESS_KEY=sua_secret_aqui
  AWS_REGION=us-east-1
  AWS_SES_SENDER_EMAIL=seu@email.com
  ```

### **Passo 5: Deploy e Testar**
- Terminal: `firebase deploy --only functions`
- Copie a URL gerada
- Atualize no app em `google_signin_service.dart`
- Compile: `flutter build web --release --web-renderer html`
- Teste!

---

## ⏱️ Tempo: ~20 minutos

## 💰 Custo: **R$ 0** (62k emails/mês gratuitos)

---

**Documentação completa**: Ver `AWS_SES_SETUP_COMPLETO.md`
