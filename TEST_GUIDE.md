# 🧪 Testes - Pirâmide de 3 Níveis

## Estrutura dos Testes

```
test/
  ├── unit/                          # 🔷 Testes Unitários (70%)
  │   ├── auth_validators_test.dart   # Validação de email, senha, nome
  │   └── auth_bloc_test.dart        # Lógica de autenticação
  ├── integration/                    # 🟠 Testes de Integração (20%)
  │   └── auth_integration_test.dart  # Fluxos de auth: signup/login/logout
  └── e2e/                            # 🔴 Testes End-to-End (10%)
      └── app_e2e_test.dart          # App completo: UI + Lógica
```

---

## 1️⃣ Testes Unitários 🔷 (70%)

### `auth_validators_test.dart` - 28 testes

**Objetivo**: Validar funções isoladas de validação

**Testes Inclusos**:
- ✅ Email válido/inválido
- ✅ Senha (comprimento, força)
- ✅ Nome (comprimento, espaços)
- ✅ Sanitização de email/nome
- ✅ Força de senha (0-6)

**Executar**:
```bash
flutter test test/unit/auth_validators_test.dart
```

---

### `auth_bloc_test.dart` - 10+ testes

**Objetivo**: Testar fluxo de estados do BLoC

**Testes Inclusos**:
- ✅ Check status: Usuário não autenticado
- ✅ Login: Validação de campos
- ✅ Login: Email não encontrado
- ✅ Login: Senha incorreta
- ✅ Signup: Campos vazios
- ✅ Signup: Senhas não coincidem
- ✅ Google Sign-In: Cria usuário
- ✅ Logout: Remove autenticação

**Executar**:
```bash
flutter test test/unit/auth_bloc_test.dart
```

---

## 2️⃣ Testes de Integração 🟠 (20%)

### `auth_integration_test.dart` - 6 fluxos

**Objetivo**: Testar fluxos completos de múltiplos componentes

**Fluxos Testados**:

1. **Signup → Login → Authenticated**
   - Cria conta
   - Faz logout
   - Faz login com mesmas credenciais
   - Verifica email/nome retornados

2. **Validação de Email Duplicado**
   - Primeira conta criada
   - Tenta criar segunda com mesmo email
   - Verifica erro apropriado

3. **Login com Email Inexistente**
   - Tenta login com email nunca cadastrado
   - Verifica erro: "Email não encontrado"

4. **Login com Senha Errada**
   - Cria conta
   - Tenta login com senha incorreta
   - Verifica erro: "Senha incorreta"

5. **Google Sign-In**
   - Aciona Google Sign-In
   - Verifica criação de usuário com @notopo.local
   - Verifica autenticação

6. **Fluxo com Check Status**
   - Verifica comportamento ao reiniciar app

**Executar**:
```bash
flutter test test/integration/auth_integration_test.dart
```

---

## 3️⃣ Testes E2E 🔴 (10%)

### `app_e2e_test.dart` - 4 cenários completos

**Objetivo**: Testar a app inteira com interações reais de UI

**Cenários Testados**:

1. **E2E: Signup → Home → Profile**
   - Inicializa app
   - Navega para signup
   - Preenche formulário
   - Verifica que entra em Home
   - Vai para Profile
   - ✨ **Valida que Profile mostra dados DINÂMICOS cadastrados**

2. **E2E: Login com credenciais**
   - Está em tela de login
   - Preenche email/password
   - Clica em Login
   - Verifica resposta (erro ou sucesso)

3. **E2E: Google Sign-In com Picker**
   - Clica no botão Google
   - Verifica se abre diálogo com "Selecione uma conta"
   - Seleciona uma conta
   - Verifica que vai para Home

4. **E2E: Fluxo completo com Logout**
   - Faz signup
   - Vai para perfil
   - Clica em Sair
   - Confirma no diálogo
   - Volta ao login

**Executar**:
```bash
flutter test test/e2e/app_e2e_test.dart
```

**Executar com UI**:
```bash
flutter test integration_test/app_test.dart
```

---

## 📊 Resumo da Pirâmide

```
        🔴 E2E (10%)
        Cenários completos
        
      🟠 Integração (20%)
      Fluxos com múltiplos componentes
      
    🔷 Unitários (70%)
    Funções isoladas, lógica pura
```

---

## ✅ Como Executar Todos os Testes

```bash
# Todos os testes
flutter test

# Apenas unitários
flutter test test/unit

# Apenas integração
flutter test test/integration

# Apenas E2E
flutter test test/e2e

# Com cobertura
flutter test --coverage

# Com output detalhado
flutter test -v

# Teste específico
flutter test test/unit/auth_validators_test.dart -v
```

---

## 📈 Métricas Esperadas

- **Unitários**: ~28 testes (4-5 segundos)
- **Integração**: ~6 testes (8-10 segundos)
- **E2E**: ~4 testes (15-20 segundos)
- **Total**: ~38 testes (~30 segundos)
- **Cobertura**: 60-70% do código

---

## 🎯 O que foi testado em E2E

### ✨ Validação: Profile mostra dados DINÂMICOS

O teste E2E mais importante verifica que:

```dart
// Faz signup com dados específicos
authBloc.add(const AuthSignupEvent(
  email: 'TestUser@email.com',
  name: 'TestUser',
  ...
));

// Navega para profile
await tester.tap(find.byIcon(Icons.person));

// Verifica que mostra o EMAIL CADASTRADO
expect(find.text('TestUser@email.com'), findsWidgets);

// Verifica que mostra o NOME em format @nome
expect(find.byWidgetPredicate(
  (widget) => widget is Text && widget.data?.contains('testuser') ?? false,
), findsOneWidget);
```

Isso prova que o Profile está **conectado ao AuthBloc** e mostrando dados dinâmicos!

---

## 🔍 Dicas para Debug

Se um teste falhar:

1. **Unitário falha**: Verificar lógica da função isolada
2. **Integração falha**: Verificar ordem de eventos/estados
3. **E2E falha**: 
   - Adicionar `await tester.pumpAndSettle()` para sincronizar
   - Verificar se widgets existem com `find.byType()` ou `find.text()`
   - Usar `await tester.takeScreenshot()` para debug visual

```bash
flutter test -v test/e2e/app_e2e_test.dart::E2E 2>&1 | tail -50
```

---

## 📝 Exemplo: Rodando os Testes

```bash
$ flutter test

Compiling lib/main.dart for the Web...
00:00 +38 ~E2E: Signup -> Entra em Home -> Profile mostra dados

00:05 +38 E2E: Signup -> Entra em Home -> Profile mostra dados (22s)
00:12 +37 Unit: AuthValidators - 28 testes
00:15 +10 Integration: Auth Flow - 6 testes  
00:30 +4 E2E: Complete App - 4 testes

✅ All tests passed! (38 tests, 30s)
```

---

## 🚀 Próximos Passos

Para melhorar ainda mais os testes:

1. **CI/CD**: Rodar testes em cada push (GitHub Actions)
2. **Coverage Reports**: Gerar relatórios de cobertura
3. **Performance**: Adicionar testes de performance
4. **Accessibility**: Testes de acessibilidade
5. **Visual Regression**: Screenshots para validar UI

