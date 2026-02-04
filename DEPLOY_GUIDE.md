# 🚀 No Topo - Guia de Deploy para Produção

## 📋 Passo 1: Configurar Firebase

### 1.1 Criar projeto no Firebase Console
1. Acesse [Firebase Console](https://console.firebase.google.com)
2. Clique em **"Adicionar projeto"**
3. Nome: `no-topo-app` (ou outro de sua escolha)
4. Desative Google Analytics (opcional)
5. Clique **"Criar projeto"**

### 1.2 Adicionar App Web
1. No painel do projeto, clique no ícone **Web** `</>`
2. Nome do app: `No Topo Web`
3. ✅ Marque **"Configurar Firebase Hosting"**
4. Clique **"Registrar app"**
5. **COPIE as credenciais que aparecem:**
   ```javascript
   const firebaseConfig = {
     apiKey: "AIza...",
     authDomain: "seu-projeto.firebaseapp.com",
     projectId: "seu-projeto",
     storageBucket: "seu-projeto.appspot.com",
     messagingSenderId: "123456789",
     appId: "1:123456789:web:abc123"
   };
   ```

### 1.3 Atualizar firebase_options.dart
Abra `lib/firebase_options.dart` e substitua os valores:

```dart
static const FirebaseOptions web = FirebaseOptions(
  apiKey: 'COLE_SUA_API_KEY_AQUI',
  appId: 'COLE_SEU_APP_ID_AQUI',
  messagingSenderId: 'COLE_SEU_SENDER_ID_AQUI',
  projectId: 'COLE_SEU_PROJECT_ID_AQUI',
  authDomain: 'seu-projeto.firebaseapp.com',
  storageBucket: 'seu-projeto.appspot.com',
);
```

---

## 📋 Passo 2: Configurar Firestore

### 2.1 Criar banco de dados
1. No Firebase Console, vá em **Build > Firestore Database**
2. Clique **"Criar banco de dados"**
3. Escolha **"Iniciar no modo de produção"**
4. Selecione localização: `southamerica-east1` (São Paulo)
5. Clique **"Ativar"**

### 2.2 Configurar regras de segurança
Vá em **Firestore > Regras** e cole:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Rankings: leitura pública, escrita autenticada
    match /rankings/{rankingId} {
      allow read: if true;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null && 
        request.auth.uid == resource.data.creatorId;
    }
    
    // Usuários: apenas o próprio usuário
    match /users/{userId} {
      allow read, write: if request.auth != null && 
        request.auth.uid == userId;
    }
    
    // Favoritos: apenas o próprio usuário
    match /users/{userId}/favorites/{favoriteId} {
      allow read, write: if request.auth != null && 
        request.auth.uid == userId;
    }
  }
}
```

### 2.3 Criar índices (se necessário)
Se aparecer erro de índice, o Firebase vai mostrar um link para criar automaticamente.

---

## 📋 Passo 3: Configurar Authentication

### 3.1 Ativar métodos de login
1. Vá em **Build > Authentication**
2. Clique em **"Começar"**
3. Ative os provedores:
   - ✅ **Email/Senha**
   - ✅ **Google** (requer configuração OAuth)

### 3.2 Configurar Google Sign-In (Web)
1. Vá em **Project Settings > General**
2. Role até **"Your apps"** > Web app
3. Adicione os domínios autorizados:
   - `localhost`
   - `seu-projeto.web.app`
   - `seu-projeto.firebaseapp.com`

---

## 📋 Passo 4: Deploy com Firebase Hosting

### 4.1 Instalar Firebase CLI
```powershell
npm install -g firebase-tools
```

### 4.2 Login no Firebase
```powershell
firebase login
```

### 4.3 Inicializar projeto
```powershell
cd C:\Users\bruno\OneDrive\Desktop\C\no_topo
firebase init hosting
```
- Selecione seu projeto
- Public directory: `build/web`
- Single-page app: **Yes**
- Overwrite index.html: **No**

### 4.4 Build e Deploy
```powershell
# Rebuild com as credenciais corretas
C:\flutter\bin\flutter.bat build web --release

# Deploy
firebase deploy --only hosting
```

### 4.5 Acessar seu app! 🎉
Após o deploy, seu app estará disponível em:
- `https://seu-projeto.web.app`
- `https://seu-projeto.firebaseapp.com`

---

## 📋 Passo 5: Configurações Finais

### 5.1 Domínio customizado (opcional)
1. Firebase Console > Hosting > **Adicionar domínio personalizado**
2. Siga as instruções para configurar DNS

### 5.2 Adicionar rankings iniciais
Use o Firestore Console para adicionar alguns rankings de exemplo:

```json
{
  "title": "Melhores Linguagens 2026",
  "description": "Vote nas suas linguagens favoritas",
  "category": "Tecnologia",
  "creatorId": "admin",
  "creatorName": "No Topo Team",
  "items": [
    {"id": "1", "name": "Python", "position": 1, "votes": 100},
    {"id": "2", "name": "JavaScript", "position": 2, "votes": 85},
    {"id": "3", "name": "Rust", "position": 3, "votes": 70}
  ],
  "totalVotes": 255,
  "createdAt": "2026-02-01T00:00:00Z",
  "durationDays": 30,
  "likes": 50,
  "isPublished": true
}
```

---

## ✅ Checklist Final

- [ ] Firebase project criado
- [ ] Credenciais copiadas para `firebase_options.dart`
- [ ] Firestore ativado com regras de segurança
- [ ] Authentication configurado (Email + Google)
- [ ] Firebase CLI instalado
- [ ] `firebase init hosting` executado
- [ ] `flutter build web --release` executado
- [ ] `firebase deploy` executado
- [ ] App acessível em `https://seu-projeto.web.app`

---

## 🆘 Troubleshooting

### Erro: "Firebase not initialized"
- Verifique se `firebase_options.dart` tem as credenciais corretas
- Verifique se `main.dart` chama `Firebase.initializeApp()`

### Erro: "Permission denied" no Firestore
- Verifique as regras de segurança
- Certifique-se que o usuário está autenticado

### App não carrega
- Abra DevTools (F12) e veja o Console
- Verifique se há erros de CORS ou credenciais

---

## 📞 Suporte
Em caso de dúvidas, verifique a documentação oficial:
- [Firebase Docs](https://firebase.google.com/docs)
- [FlutterFire](https://firebase.flutter.dev/)
