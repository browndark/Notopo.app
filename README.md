# 📱 No Topo - Aplicativo de Rankings

Seu voto, sua voz! Crie e participe de rankings sobre qualquer coisa.

---

## ✨ Features

- ✅ **Autenticação Segura**
  - Signup com validação robusta
  - Login com email/senha
  - Google Sign-In com seletor de contas
  - Logout seguro

- ✅ **Perfil Dinâmico**
  - Mostra dados do usuário autenticado
  - Edição de foto de perfil (4 avatares)
  - Estatísticas de uso

- ✅ **Rankings**
  - Criar novos rankings em 8 categorias
  - Filtrar por categoria
  - Buscar rankings
  - Votação simples

- ✅ **Categorias Populares**
  - 🎬 Filmes
  - 🎵 Músicas
  - 📺 Séries
  - 🍕 Comida
  - ✈️ Viagem
  - 💻 Tecnologia
  - 🎉 Entretenimento
  - 📚 Livros
  - 👗 Moda
  - 🎮 Games

---

## 🏗️ Arquitetura

```
lib/src/
├── core/
│   ├── constants/          (cores, strings, categorias)
│   ├── services/           (StorageService, ChatbotService)
│   ├── theme/              (Material 3 theme)
│   └── utils/              (AuthValidators)
└── features/
    ├── auth/               (Login, Signup, Google Sign-In)
    ├── rankings/           (Home, Rankings, Profile)
    └── splash/             (SplashPage, autenticação)
```

### Design Pattern
- **BLoC**: Gerenciamento de estado (flutter_bloc 9.1.1)
- **Clean Architecture**: Separação de concerns
- **Dependency Injection**: Providers ao nível da app

---

## 🧪 Testes

### Pirâmide de 3 Níveis

```
        🔴 E2E (10%)        4 testes
      🟠 Integração (20%)   6 testes
    🔷 Unitários (70%)      28+ testes
```

### Executar Testes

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
```

**Tempo**: ~35 segundos | **Cobertura**: 60-70%

Veja `TEST_GUIDE.md` para documentação completa.

---

## 🚀 Como Rodar

### Build Web
```bash
flutter build web --release
```

### Rodar Servidor Web
```bash
cd build/web
python -m http.server 8000

# Abra: http://localhost:8000
```

### Desenvolvimento
```bash
flutter run -d chrome
```

---

## 📁 Estrutura do Projeto

```
no_topo/
├── assets/                        (imagens, ícones)
│   └── images/
│       └── logo.png
├── lib/                           (código-fonte)
│   ├── main.dart                  (entrada da app)
│   └── src/
│       ├── core/
│       │   ├── constants/
│       │   ├── services/
│       │   ├── theme/
│       │   └── utils/
│       └── features/
│           ├── auth/
│           │   ├── presentation/
│           │   │   ├── bloc/
│           │   │   ├── pages/
│           │   │   └── widgets/
│           │   └── domain/
│           │       └── entities/
│           ├── rankings/
│           │   └── presentation/
│           └── splash/
├── test/                          (testes)
│   ├── unit/                      (testes unitários)
│   ├── integration/               (testes de integração)
│   └── e2e/                       (testes end-to-end)
├── web/                           (web assets)
├── pubspec.yaml                   (dependências)
└── analysis_options.yaml          (lint rules)
```

---

## 📦 Dependências

### State Management
- `flutter_bloc: ^9.1.1` - BLoC pattern
- `bloc: ^9.2.0` - Core bloc library

### Utilities
- `uuid: ^4.0.0` - Gerador de IDs
- `cupertino_icons: ^1.0.6` - iOS icons

### Dev
- `flutter_test` - Framework de testes
- `bloc_test` - Testes de BLoC

---

## 🔐 Validações

### Email
- Formato: `user@domain.com`
- Máx 100 caracteres
- Verifica duplicação no signup

### Senha
- Mínimo: 8 caracteres
- Máximo: 128 caracteres
- Força: 0-6 (baseada em complexidade)
- Validação em signup/login

### Nome
- Mínimo: 3 caracteres
- Máximo: 50 caracteres
- Apenas letras e espaços

---

## 🎯 Fluxos de Autenticação

### Signup
```
1. Usuário clica em "Não tem conta?"
2. Preenche: Email, Nome, Senha, Confirma Senha
3. Validações são aplicadas
4. Sucesso → AuthAuthenticatedState → Navega para /home
```

### Login
```
1. Usuário preenche Email e Senha
2. Valida email existe ("Email não encontrado")
3. Valida senha ("Senha incorreta")
4. Sucesso → AuthAuthenticatedState → Navega para /home
```

### Google Sign-In
```
1. Usuário clica "Ou continue com Google"
2. Abre diálogo seletor de contas
3. Seleciona uma conta
4. Sistema cria usuário com email @notopo.local
5. AuthAuthenticatedState → Navega para /home
```

---

## 👤 Profile

### Dados Dinâmicos ✨
- **Username**: Baseado no nome do usuário (@username)
- **Email**: Email autenticado
- **Avatar**: 4 opções do DiceBear API
- **Stats**: Rankings criados, votos, favoritos

### Ações
- 📷 Editar foto de perfil
- ⚙️ Configurações de privacidade
- 🔔 Notificações
- ❓ Ajuda e suporte
- 🚪 Logout

---

## 🐛 Bugs Corrigidos

### ✅ Bugs Anteriores (Corrigidos)

1. **Navegação não funcionava após login**
   - ❌ BlocListener capturava estado mas não navegava
   - ✅ Adicionado `Navigator.pushReplacementNamed('/home')`

2. **Profile mostrava dados hardcoded**
   - ❌ `@brunoccs100` e `bruno@email.com` sempre iguais
   - ✅ Integrado BlocBuilder para ler dados reais do AuthBloc

3. **Validação genérica de email/senha**
   - ❌ "Email ou senha incorretos" (não diferencia)
   - ✅ "Email não encontrado" vs "Senha incorreta"

4. **Google button mostrava ícone errado**
   - ❌ `google_logo.png` não existia
   - ✅ Fallback para `Icons.public`

5. **Email duplicado não era validado**
   - ❌ Deixava criar múltiplas contas com mesmo email
   - ✅ Verifica duplicação antes de signup

---

## 📚 Documentação

- **`TEST_GUIDE.md`** - Guia completo de testes (3 pirâmides)
- **`RUN_TESTS.md`** - Como executar testes
- **`SUMARIO_EXECUTIVO.md`** - Resumo de mudanças e tarefas

---

## 📊 Estatísticas

| Métrica | Valor |
|---------|-------|
| Testes | 38+ |
| Cobertura | 60-70% |
| Tempo de Teste | ~35s |
| BLoC Events | 5 |
| States | 6 |
| Features | 3 |
| Build Size | 2.1MB |

---

## 🎓 Padrões Utilizados

1. **BLoC Pattern** - Separação de UI e lógica
2. **Clean Architecture** - Domain/Data/Presentation
3. **Repository Pattern** - Abstração de dados
4. **Factory Pattern** - Criação de states/events
5. **Singleton** - StorageService

---

## 🚀 Roadmap

- [ ] Integração com Firebase (real auth)
- [ ] Banco de dados (Firebase Firestore)
- [ ] Push notifications
- [ ] Social sharing
- [ ] Leaderboards
- [ ] Dark mode
- [ ] Offline mode
- [ ] Múltiplos idiomas

---

## 📝 Licença

Projeto educacional. Livre para uso e modificação.

---

## 💬 Contato

Se encontrar bugs ou tiver sugestões, abra uma issue!

---

## ✅ Status

- ✅ Core auth system funcionando
- ✅ Profile dinâmico
- ✅ Testes completos (38+ testes)
- ✅ Documentação atualizada
- ✅ Build web otimizado

**Versão**: 1.0.0 | **Data**: 31/01/2026

