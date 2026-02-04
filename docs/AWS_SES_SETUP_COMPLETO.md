# AWS SES Setup Completo - Guia Prático 🚀

## ⏱️ Tempo Total: ~20-30 minutos

---

## PASSO 1: Criar Conta AWS (Gratuita)

### 1.1 - Acesse o site
Vá para: **https://aws.amazon.com/pt/free/**

### 1.2 - Clique em "Criar uma conta AWS gratuita"
- Email: qualquer email válido (pode ser seu Gmail)
- Senha: crie uma senha segura
- Nome da conta: pode ser "no-topo-app" ou seu nome

### 1.3 - Preencha Dados
- Nome: Seu nome
- Email: seu email principal
- Telefone: seu celular (para verificação 2FA)
- País: Brasil
- Endereço: seu endereço

### 1.4 - Método de Pagamento
⚠️ **IMPORTANTE**: AWS pede cartão mesmo para FREE tier
- Adicione seu cartão (débito ou crédito)
- Não será cobrado nada se ficar no free tier
- AWS só cobra se ultrapassar limites

### 1.5 - Verificação Telefônica
- Receba SMS/ligação
- Digite o código

✅ **Conta criada com sucesso!**

---

## PASSO 2: Acessar AWS SES

### 2.1 - Faça Login
Vá para: **https://console.aws.amazon.com**

### 2.2 - Buscar SES
- Clique na barra de busca
- Digite: **SES** (Simple Email Service)
- Clique em "Simple Email Service"

### 2.3 - Selecionar Região
⚠️ **IMPORTANTE**: 
- No canto superior direito, veja a região
- Mude para: **us-east-1** (a mais barata e rápida)
- Clique em "us-east-1"

---

## PASSO 3: Verificar Seu Email como Remetente

### 3.1 - Verificar Email
No painel do SES, procure: **"Identities"** ou **"Verified identities"**

### 3.2 - Criar Nova Identidade
- Clique: **"Create identity"**
- Selecione: **"Email address"**
- Digite seu email (ex: seu@email.com)
- Clique: **"Create identity"**

### 3.3 - Confirmar Email
- Você receberá um email de verificação
- Abra o email
- Clique no link de verificação
- Volta ao console

✅ **Email verificado!**

---

## PASSO 4: Sair do Sandbox (Liberar Para Enviar Para Qualquer Email)

### 4.1 - Por que Sandbox?
Por padrão, AWS SES começa em "Sandbox Mode":
- Só pode enviar para emails verificados
- Limite: 200 emails/dia

Vamos liberar para produção:

### 4.2 - Solicitar Aumento
Na página do SES:
- Procure: **"Sending limits"** ou **"Account dashboard"**
- Ou clique no ⓘ (informação) perto de "Sandbox"

### 4.3 - Request for Production Access
- Clique: **"Move out of the Sandbox"**
- Ou: **"Request production access"**

### 4.4 - Preencher Formulário
```
Mail Type: Transactional
Website: seu website (ou "na-topo.com")
Description: "Plataforma de rankings - envio de códigos de verificação"
```

### 4.5 - Enviar
- Clique: **"Submit for review"**
- AWS geralmente aprova em 24 horas
- Você receberá email quando aprovado

⚠️ **ALTERNATIVA**: Se não quiser esperar, você pode:
- Apenas testar com emails verificados
- Depois liberar pra produção

---

## PASSO 5: Criar Credenciais IAM

### 5.1 - Acessar IAM
Na barra de busca do AWS:
- Digite: **IAM**
- Clique: **"Identity and Access Management"**

### 5.2 - Criar Novo Usuário
Na esquerda, clique: **"Users"**
- Clique: **"Create user"**
- Nome: **"ses-email-sender"**
- Clique: **"Next"**

### 5.3 - Adicionar Permissões
- Selecione: **"Attach policies directly"**
- Procure na barra: **"SesSendingUser"** ou **"SES"**
- Marque: **"AmazonSesSendingAccess"**
- Clique: **"Next"**

### 5.4 - Revisar
- Clique: **"Create user"**

✅ **Usuário IAM criado!**

---

## PASSO 6: Gerar Access Keys

### 6.1 - Abrir Usuário Criado
- Você será redirecionado ou vá em Users novamente
- Clique no usuário: **"ses-email-sender"**

### 6.2 - Security Credentials
- Abra a aba: **"Security credentials"**
- Procure: **"Access keys"**
- Clique: **"Create access key"**

### 6.3 - Selecionar Use Case
- Selecione: **"Other"**
- Clique: **"Next"**

### 6.4 - Copiar e Guardar
Uma tela mostrará:
```
Access Key ID: AKIAIOSFODNN7EXAMPLE
Secret Access Key: wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY
```

🔐 **CÓPIE E GUARDE ESSES VALORES** (use bloco de notas temporário)

---

## PASSO 7: Configurar Cloud Function com AWS Credentials

### 7.1 - Voltar ao Firebase Console
Vá para: **https://console.firebase.google.com**

### 7.2 - Abrir Seu Projeto
Selecione: **no_topo** (ou seu projeto)

### 7.3 - Ir Para Cloud Functions
Na esquerda: **"Build"** → **"Functions"**

### 7.4 - Buscar Função
Procure: **"send_verification_email"**

### 7.5 - Editar Runtime Variables
Se sua função já existe:
- Clique na função
- Clique: **"Edit"**
- Role para: **"Runtime service account"**

Ou crie uma nova função com as credenciais:

### 7.6 - Adicionar Environment Variables
Na seção de Environment:
```
AWS_ACCESS_KEY_ID: AKIAIOSFODNN7EXAMPLE
AWS_SECRET_ACCESS_KEY: wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY
AWS_REGION: us-east-1
AWS_SES_SENDER_EMAIL: seu@email.com
```

---

## PASSO 8: Atualizar Node.js Code (Já Fornecido)

Seu arquivo `functions/send_verification_email.js` já tem:
```javascript
const AWS = require('aws-sdk');

const ses = new AWS.SES({
  accessKeyId: process.env.AWS_ACCESS_KEY_ID,
  secretAccessKey: process.env.AWS_SECRET_ACCESS_KEY,
  region: process.env.AWS_REGION || 'us-east-1',
});
```

Isso já está pronto! ✅

---

## PASSO 9: Deploy da Cloud Function

### 9.1 - Navegar até Functions
No seu projeto Flutter, abra terminal:
```bash
cd functions
```

### 9.2 - Deploy
```bash
firebase deploy --only functions:send_verification_email
```

### 9.3 - Copiar URL
Após deploy bem-sucedido, você verá:
```
Function URL:
https://us-central1-seu-projeto.cloudfunctions.net/send_verification_email
```

🔐 **COPIE ESSA URL!**

---

## PASSO 10: Atualizar App com Cloud Function URL

### 10.1 - Abrir Arquivo
Abra: `lib/src/features/auth/data/datasources/google_signin_service.dart`

### 10.2 - Procurar Linha
Procure por: `_sendEmailViaCloudFunction` (aproximadamente linha 180)

### 10.3 - Atualizar URL
Substitua:
```dart
// DE:
final url = Uri.parse('YOUR_CLOUD_FUNCTION_URL_HERE');

// PARA:
final url = Uri.parse('https://us-central1-seu-projeto.cloudfunctions.net/send_verification_email');
```

### 10.4 - Salvar e Recompilar
```bash
cd.. (volta pra raiz)
flutter pub get
flutter build web --release --web-renderer html
```

---

## PASSO 11: Testar Envio de Email

### 11.1 - Iniciar Servidor
```bash
cd build/web
python -m http.server 8000
```

### 11.2 - Acessar App
Abra: **http://localhost:8000**

### 11.3 - Testar Fluxo
1. Clique: **"Sign Up"** ou **"Login com Google"**
2. Digite seu email
3. Clique: **"Verificar Email"**
4. Cheque sua caixa de entrada
5. Procure por email com 4 dígitos
6. Digite o código no app
7. ✅ Código aceito!

---

## 📊 Resumo de Custos

### FREE TIER AWS SES:
| Item | Limite Mensal | Custo |
|------|---|---|
| Emails enviados | 62.000 | **R$ 0** |
| Acima de 62k | Por 1.000 emails | ~R$ 0,10 |
| Dados recebidos | Sempre | **R$ 0** |

### Para 1 ano:
- **744.000 emails gratuitos** (62k × 12 meses)
- Total de R$ 0

---

## 🐛 Troubleshooting

### Problema: "Access Denied - Invalid credentials"
**Solução**: 
- Verificar Access Key e Secret Key
- Garantir que estão no ambiente correto
- Regenerar keys se necessário

### Problema: "Email rate exceeded"
**Solução**: 
- Você está em Sandbox (máx 200/dia)
- Solicitar production access
- Aguardar aprovação (24h)

### Problema: "InvalidParameterValue: Email address not verified"
**Solução**: 
- Apenas emails verificados podem ser remetentes
- Ou passar production access

### Problema: "Não recebo o email"
**Solução**:
- Verificar spam/lixo eletrônico
- Verificar que SES está em produção (não sandbox)
- Testar com email do Gmail primeiro

---

## ✅ Checklist Final

- [ ] Conta AWS criada
- [ ] Email verificado no SES
- [ ] Produção liberada (ou testando com email verificado)
- [ ] Usuário IAM criado
- [ ] Access Keys geradas
- [ ] Environment variables adicionadas ao Firebase
- [ ] Cloud Function deployada
- [ ] App atualizado com URL da função
- [ ] Teste de email bem-sucedido

---

## 🎉 Tudo Pronto!

Seus emails agora estão sendo enviados REALMENTE via AWS SES!

Próximos passos:
1. Testar com vários emails
2. Monitorar uso no AWS Console
3. Adicionar logs para rastrear entrega

---

*Generated: 31/01/2026*  
*Cost: R$ 0 - 100% FREE*  
*Emails/month available: 62,000 (renewable)*
