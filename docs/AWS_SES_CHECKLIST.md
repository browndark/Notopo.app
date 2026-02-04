# 📋 AWS SES Setup - Checklist Interativo

## 🚀 FASE 1: Preparação (5 min)

- [ ] Abri o documento `AWS_SES_SETUP_COMPLETO.md`
- [ ] Tenho um editor de texto aberto (Notepad, VSCode)
- [ ] Estou pronto para seguir os passos

---

## 🌐 FASE 2: Criar Conta AWS (5-10 min)

- [ ] Acessei https://aws.amazon.com/pt/free/
- [ ] Cliquei em "Criar uma conta AWS gratuita"
- [ ] Preenchi email
- [ ] Criei senha segura
- [ ] Confirmei por SMS
- [ ] Fiz login na AWS Console

**Resultado**: ✅ Conta AWS criada

---

## 📧 FASE 3: Configurar SES (5 min)

- [ ] Acessei AWS Console (https://console.aws.amazon.com)
- [ ] Procurei por "SES" na barra de busca
- [ ] Abri "Simple Email Service"
- [ ] **Mudei região para: us-east-1** (canto superior direito)
- [ ] Cliquei em "Create identity"
- [ ] Selecionei "Email address"
- [ ] Digitei meu email (ex: bruno@gmail.com)
- [ ] Cliquei "Create identity"
- [ ] ✅ Recebi email de verificação
- [ ] ✅ Cliquei no link de confirmação

**Resultado**: ✅ Email verificado no SES

---

## 🔑 FASE 4: Criar Credenciais IAM (5-10 min)

### 4.1 - Criar Usuário
- [ ] Fui em IAM (AWS Console)
- [ ] Cliquei em "Users" na esquerda
- [ ] Cliquei "Create user"
- [ ] Nome: `ses-email-sender`
- [ ] Cliquei "Next"

### 4.2 - Adicionar Permissões
- [ ] Selecionei "Attach policies directly"
- [ ] Procurei por "SesSendingUser" ou "SES"
- [ ] Marquei "AmazonSesSendingAccess"
- [ ] Cliquei "Next"
- [ ] Cliquei "Create user"

### 4.3 - Gerar Access Keys
- [ ] Cliquei no usuário criado
- [ ] Abri aba "Security credentials"
- [ ] Procurei "Access keys"
- [ ] Cliquei "Create access key"
- [ ] Selecionei "Other"
- [ ] Cliquei "Next"

**Resultado**: Obtive 2 valores importantes:

```
Access Key ID: AKIA_________
Secret Access Key: wJalr_________
```

📌 **COPIE ESSES VALORES E GUARDE COM SEGURANÇA!**

---

## 💾 FASE 5: Adicionar Credenciais ao Projeto (2 min)

### 5.1 - Criar arquivo .env
- [ ] No seu projeto (raiz), criei arquivo: `.env`
- [ ] Copiei conteúdo de `.env.template`
- [ ] Preenchi com meus valores:

```env
AWS_ACCESS_KEY_ID=AKIA_________
AWS_SECRET_ACCESS_KEY=wJalr_________
AWS_REGION=us-east-1
AWS_SES_SENDER_EMAIL=bruno@gmail.com
```

### 5.2 - Verificar .gitignore
- [ ] Abri `.gitignore`
- [ ] Adicionei linhas:
```
.env
.env.local
.env.*.local
```

**Por quê?** 🔐 NUNCA commitar credenciais no Git!

---

## ✅ FASE 6: Validar Credenciais (2 min)

### 6.1 - Rodar script de validação
```bash
# Na raiz do projeto
node scripts/validate-aws-credentials.js
```

### 6.2 - Resultado esperado
Se tudo estiver correto, você verá:
```
✅ Variáveis de ambiente encontradas
✅ Conexão com AWS SES bem-sucedida!
✅ Email enviado com sucesso!
🎉 Todas as validações passaram!
```

- [ ] Script de validação passou ✅

**Se falhar?** 
- Verifique Access Key e Secret Key
- Verifique se email está verificado
- Verifique região (us-east-1)

---

## 🚀 FASE 7: Deploy Cloud Function (5 min)

### 7.1 - Preparar
- [ ] Abri terminal na raiz do projeto
- [ ] Naveguei para: `cd functions`

### 7.2 - Deploy
- [ ] Executei: `firebase deploy --only functions`
- [ ] Aguardei conclusão

### 7.3 - Copiar URL
Após deploy, vi:
```
Function URL:
https://us-central1-[seu-projeto].cloudfunctions.net/send_verification_email
```

- [ ] **Copiei essa URL** (salve em um arquivo txt temporário)

**Resultado**: ✅ Cloud Function deployada com sucesso

---

## 🔧 FASE 8: Atualizar App (2 min)

### 8.1 - Abrir arquivo
- [ ] Abri: `lib/src/features/auth/data/datasources/google_signin_service.dart`

### 8.2 - Procurar por Cloud Function URL
- [ ] Procurei por: `_sendEmailViaCloudFunction` (linha ~180)
- [ ] Encontrei linha com: `final url = Uri.parse(...)`

### 8.3 - Atualizar URL
```dart
// ANTES:
final url = Uri.parse('YOUR_CLOUD_FUNCTION_URL_HERE');

// DEPOIS:
final url = Uri.parse('https://us-central1-[seu-projeto].cloudfunctions.net/send_verification_email');
```

- [ ] Substituí a URL corretamente
- [ ] Salvei o arquivo

---

## 🏗️ FASE 9: Compilar App (5-10 min)

```bash
# Na raiz do projeto
flutter pub get
flutter build web --release --web-renderer html
```

- [ ] Comando `flutter pub get` rodou sem erros
- [ ] Comando `flutter build web` rodou com sucesso
- [ ] Vi mensagem: "Built build\web" ✅

---

## 🧪 FASE 10: Testar (5 min)

### 10.1 - Iniciar servidor
```bash
cd build/web
python -m http.server 8000
```

- [ ] Servidor rodando em http://localhost:8000

### 10.2 - Testar fluxo
- [ ] Abri http://localhost:8000 no navegador
- [ ] Cliquei em "Sign Up"
- [ ] Digitei meu email
- [ ] Cliquei "Verificar Email"
- [ ] ✅ Recebi email com código de 4 dígitos
- [ ] Digitei o código no app
- [ ] ✅ Email marcado como verificado

**Resultado**: 🎉 Tudo funcionando!

---

## 📊 Resumo Final

| Item | Status |
|------|--------|
| Conta AWS | ✅ |
| Email verificado | ✅ |
| Usuário IAM | ✅ |
| Access Keys | ✅ |
| Credenciais adicionadas | ✅ |
| Validação de credenciais | ✅ |
| Cloud Function deployada | ✅ |
| URL atualizada no app | ✅ |
| App compilado | ✅ |
| Email enviado com sucesso | ✅ |

---

## 🎯 Status Geral

Se todos os itens acima estão ✅, então:

### ✨ **SETUP COMPLETO COM SUCESSO!**

- ✅ Emails reais sendo enviados
- ✅ AWS SES funcionando
- ✅ 62.000 emails/mês gratuitos
- ✅ Código de 4 dígitos funcional

---

## 🚀 Próximos Passos

1. **Testar com mais usuários** - Convide amigos para testarem
2. **Monitorar uso** - Check AWS Console → SES → Send Statistics
3. **Implementar FASE 3** - Google AdMob (monetização)
4. **Deploy Final** - Firebase Hosting

---

## 💡 Dicas

- 📧 Se não receber email, cheque **Spam/Lixo eletrônico**
- 🔐 **NUNCA compartilhe** suas credenciais AWS
- 📝 Adicione `.env` ao `.gitignore`
- 🆘 Se tiver erro, veja `AWS_SES_SETUP_COMPLETO.md` seção "Troubleshooting"

---

**Status**: 🔄 Pronto para começar

**Tempo Total**: ~40-50 minutos

**Custo**: **R$ 0** ✅

---

*Quando terminar todas as etapas, mande ✅ aqui que eu confirmo!*
