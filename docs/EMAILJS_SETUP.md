# Configuração do EmailJS - Envio de Emails Real

## Passo 1: Criar conta no EmailJS (Gratuito)

1. Acesse: https://www.emailjs.com/
2. Clique em **"Sign Up Free"**
3. Crie sua conta (pode usar Google)

## Passo 2: Conectar seu Email

1. No dashboard, vá em **"Email Services"**
2. Clique em **"Add New Service"**
3. Escolha **"Gmail"** (mais fácil)
4. Clique em **"Connect Account"**
5. Autorize com sua conta Google
6. Dê o nome: `service_notopo`
7. Clique em **"Create Service"**

## Passo 3: Criar Template de Verificação

1. Vá em **"Email Templates"**
2. Clique em **"Create New Template"**
3. Configure:

**Template ID:** `template_verify`

**Subject:** `Código de Verificação - No Topo`

**Content:**
```
Olá {{to_name}},

Seu código de verificação para o app {{app_name}} é:

╔═══════════════════════════╗
║         {{verification_code}}          ║
╚═══════════════════════════╝

Este código expira em {{expiry_minutes}} minutos.

Se você não solicitou este código, ignore este email.

---
Equipe No Topo
https://no-topo-web.web.app
```

4. Clique em **"Save"**

## Passo 4: Criar Template de Suporte

1. Clique em **"Create New Template"**
2. Configure:

**Template ID:** `template_support`

**Subject:** `[Suporte] {{subject}}`

**To Email:** `seu-email@gmail.com` (seu email para receber)

**Content:**
```
Nova mensagem de suporte do app {{app_name}}

De: {{from_name}}
Email: {{from_email}}

Mensagem:
{{message}}

---
Enviado via No Topo Web
```

3. Clique em **"Save"**

## Passo 5: Pegar sua Public Key

1. Vá em **"Account"** (canto superior direito)
2. Copie a **"Public Key"**

## Passo 6: Atualizar o código

Abra o arquivo:
`lib/src/core/services/email_service.dart`

Atualize as constantes:

```dart
static const String _serviceId = 'service_notopo';  // O ID do seu service
static const String _templateId = 'template_verify'; // O ID do template
static const String _publicKey = 'SUA_PUBLIC_KEY_AQUI';  // Cole aqui
```

## Passo 7: Deploy

```bash
flutter build web --release
firebase deploy
```

## Limites do Plano Gratuito

- ✅ 200 emails/mês
- ✅ 2 templates
- ✅ 1 serviço de email
- ✅ Sem cartão de crédito

Para mais emails, upgrade para plano pago ($9/mês = 1000 emails).

---

## Teste

1. Acesse https://no-topo-web.web.app
2. Clique em "Criar Conta"
3. Digite um email real
4. Clique em "Verificar Email"
5. O código deve chegar no email em segundos!
