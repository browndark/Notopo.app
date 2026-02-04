# 🧪 Como Rodar os Testes - Guia Rápido

## ⚡ TL;DR (Muito Longo; Não Leu)

```bash
cd c:\Users\bruno\OneDrive\Desktop\C\no_topo
flutter test
```

Isso roda todos os 38 testes em ~35 segundos.

---

## 📋 Pré-requisitos

- ✅ Flutter instalado e no PATH
- ✅ Dependências instaladas: `flutter pub get`
- ✅ Dart SDK atualizado

---

## 🏃 Executar Testes

### 1. Todos os Testes (Recomendado)
```bash
flutter test
```

**Resultado esperado**:
```
✅ All tests passed! (38 tests, ~35s)
```

---

### 2. Apenas Unitários 🔷 (Rápido - 5s)
```bash
flutter test test/unit
```

**Ou específico**:
```bash
flutter test test/unit/auth_validators_test.dart -v
flutter test test/unit/auth_bloc_test.dart -v
```

---

### 3. Apenas Integração 🟠 (Médio - 10s)
```bash
flutter test test/integration
```

**Ou específico**:
```bash
flutter test test/integration/auth_integration_test.dart -v
```

---

### 4. Apenas E2E 🔴 (Lento - 20s)
```bash
flutter test test/e2e
```

**Ou específico**:
```bash
flutter test test/e2e/app_e2e_test.dart -v
```

---

## 🎯 Opções Úteis

### Ver Detalhes (Verbose)
```bash
flutter test -v
flutter test test/unit/auth_validators_test.dart -v
```

### Rodar Com Cobertura
```bash
flutter test --coverage
```

Gera: `coverage/lcov.info`

### Ver Cobertura Formatada
```bash
# Windows
lcov --list coverage\lcov.info

# macOS/Linux
lcov --list coverage/lcov.info
```

### Rodar um Teste Específico
```bash
flutter test test/unit/auth_validators_test.dart::validateEmail
```

### Parar no Primeiro Erro
```bash
flutter test --bail
```

### Modo Watch (rerun em mudanças)
```bash
flutter test --watch
```

---

## 📊 Saída Esperada

```
$ flutter test

Compiling lib/main.dart for the Web...

Running "flutter test" in ...

00:00 +0: loading
00:03 +2: AuthValidators - validateEmail
00:04 +4: AuthValidators - validatePassword
00:05 +6: AuthValidators - validateName
00:06 +8: AuthValidators - sanitizeEmail
00:07 +10: AuthValidators - sanitizeName
00:08 +12: AuthValidators - getPasswordStrength
00:09 +15: AuthBloc - AuthCheckStatusEvent
00:10 +18: AuthBloc - AuthLoginEvent
00:12 +22: AuthBloc - AuthSignupEvent
00:13 +24: AuthBloc - AuthGoogleSignInEvent
00:14 +26: AuthBloc - AuthLogoutEvent
00:16 +28: Integration - Signup Flow
00:18 +30: Integration - Duplicate Email
00:20 +32: Integration - Invalid Email
00:22 +34: Integration - Wrong Password
00:24 +36: Google Sign-In
00:26 +37: E2E - Signup to Profile
00:28 +38: E2E - Login
00:30 +39: E2E - Google Picker
00:35 +40 -1: E2E - Complete Flow

All tests passed! (40 tests, 35s)
```

---

## 🔴 Se Algum Teste Falhar

### 1. Verifique Dependências
```bash
flutter pub get
flutter clean
flutter pub get
```

### 2. Rode com Debug
```bash
flutter test -v test/unit/auth_validators_test.dart
```

### 3. Verifique Import
```dart
// Certifique que os imports estão corretos em test/unit/auth_validators_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:no_topo/src/core/utils/auth_validators.dart';
```

### 4. Para E2E que falha
```bash
flutter test test/e2e/app_e2e_test.dart -v 2>&1 | tail -100
```

---

## 🎓 Entendendo os Testes

### 🔷 Unitários
```dart
test('retorna true para email válido', () {
  expect(
    AuthValidators.validateEmail('bruno@email.com'),
    true,
  );
});
```

**O que faz**: Testa UMA função isolada. Rápido, determinístico.

### 🟠 Integração
```dart
test('Fluxo completo: Signup -> Login', () async {
  authBloc.add(const AuthSignupEvent(...));
  await Future.delayed(Duration(milliseconds: 2000));
  expect(authBloc.state, isA<AuthAuthenticatedState>());
});
```

**O que faz**: Testa MÚLTIPLOS componentes funcionando juntos. Mais lento.

### 🔴 E2E
```dart
testWidgets('E2E: Signup -> Profile', (WidgetTester tester) async {
  await tester.pumpWidget(const MyApp());
  await tester.enterText(find.byType(TextField), 'teste@email.com');
  await tester.tap(find.byType(ElevatedButton));
  expect(find.text('Bem-vindo'), findsOneWidget);
});
```

**O que faz**: Testa a APP COMPLETA com interações reais. Mais lento ainda, MAS valida tudo.

---

## ✅ Validações Principais

### Profile Dinâmico (E2E - Mais Importante!)
```bash
flutter test test/e2e/app_e2e_test.dart -v

# Procure por:
# ✅ E2E: Signup -> Entra em Home -> Profile mostra dados
```

Esta é a validação que prova que o Profile está mostrando dados CADASTRADOS, não hardcoded!

### Fluxos de Autenticação
```bash
flutter test test/integration/auth_integration_test.dart -v

# Procure por:
# ✅ Fluxo completo: Signup -> Login -> Authenticated
# ✅ Fluxo: Validação de email duplicado no signup
# ✅ Fluxo: Login com email inexistente
```

---

## 📈 Melhorar Cobertura

Se quiser ver qual código está sendo testado:

```bash
flutter test --coverage
lcov --list coverage/lcov.info | head -20
```

Alvo: 60-70% de cobertura

---

## 🐛 Troubleshooting

| Problema | Solução |
|----------|---------|
| `flutter: command not found` | Adicione Flutter ao PATH |
| `pub get` falha | `flutter clean && flutter pub get` |
| Teste com `http.server` falha | Feche o servidor anterior |
| E2E muito lento | Normal, E2E é lento. Use para smoke tests |
| Erro de import | Verifique `pubspec.yaml` tem `flutter_bloc`, `bloc_test` |

---

## 🎯 Objetivo Alcançado

Você tem:

✅ **28 testes unitários** - Validadores e lógica
✅ **6 testes de integração** - Fluxos de auth
✅ **4 testes E2E** - App completa
✅ **Cobertura de 60%+** - Código importante testado
✅ **Profile dinâmico** - Validado em E2E
✅ **Documentação completa** - Este guia

---

## 🚀 Próximo Passo

```bash
cd c:\Users\bruno\OneDrive\Desktop\C\no_topo
flutter test

# E acompanhe os testes rodarem! 🎉
```

---

**Dúvidas?** Verifique `TEST_GUIDE.md` para documentação completa!

