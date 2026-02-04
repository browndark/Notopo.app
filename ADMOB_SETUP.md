# Configuração Google AdMob para No Topo

## ✅ Passo 1: Criar conta Google AdMob

1. Acesse: https://admob.google.com
2. Clique em "Começar" e faça login com sua conta Google
3. Clique em "Criar aplicativo"
4. Escolha "Android" (e depois "iOS" também)

## ✅ Passo 2: Obter ID de Publicador (Publisher ID)

1. Na home do AdMob, você verá seu **ID de publicador** (formato: ca-app-pub-xxxxxxxxxxxxxxxx)
2. **Copie esse ID** - você vai usar em android/app/build.gradle

## ✅ Passo 3: Criar IDs de Unidade de Anúncio

### No AdMob console:

1. Clique em "Aplicativos" → "Adicionar aplicativo"
2. Nome: "No Topo"
3. Plataforma: Android (ou iOS)
4. Clique em "Criar"

5. Agora vá para "Unidades de anúncio" e crie 3 tipos:

**a) Banner (Small)**
- Tipo: Banner
- Nome: "No Topo - Banner"
- Tamanho: 320x50
- Copie o ID gerado (começa com ca-app-pub-)

**b) Intersticial (Tela Cheia)**
- Tipo: Intersticial
- Nome: "No Topo - Intersticial"
- Copie o ID

**c) Recompensado (Reward)**
- Tipo: Recompensado
- Nome: "No Topo - Recompensado"
- Copie o ID

## ✅ Passo 4: Configurar Flutter App

### 1. Atualizar `lib/src/core/services/admob_service.dart`:

```dart
static const String bannerAdUnitId = 'ca-app-pub-SEU_ID_BANNER';
static const String interstitialAdUnitId = 'ca-app-pub-SEU_ID_INTERSTICIAL';
static const String rewardedAdUnitId = 'ca-app-pub-SEU_ID_RECOMPENSADO';
```

### 2. Configurar Android (`android/app/build.gradle`):

Adicione depois de `dependencies {`:

```gradle
dependencies {
    google {
        url "https://maven.google.com"
    }
}
```

E no final:

```gradle
dependencies {
    implementation 'com.google.android.gms:play-services-ads:22.6.0'
}
```

### 3. Configurar `android/app/src/main/AndroidManifest.xml`:

Adicione dentro de `<application>`:

```xml
<!-- Google Mobile Ads Configuration -->
<meta-data
    android:name="com.google.android.gms.ads.APPLICATION_ID"
    android:value="ca-app-pub-xxxxxxxxxxxxxxxx~yyyyyyyyyyyyyy"/>
```

**Substitua:**
- `ca-app-pub-xxxxxxxxxxxxxxxx~yyyyyyyyyyyyyy` pelo seu ID de Publicador (com ~ no meio)

### 4. Configurar iOS (`ios/Runner/Info.plist`):

Adicione:

```xml
<key>GADApplicationIdentifier</key>
<string>ca-app-pub-xxxxxxxxxxxxxxxx~yyyyyyyyyyyyyy</string>
```

## ✅ Passo 5: Inicializar AdMob no App

Em `lib/main.dart`, adicione no `main()`:

```dart
import 'src/core/services/admob_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializar AdMob
  await AdMobService.initializeMobileAds();
  
  runApp(const MyApp());
}
```

## ✅ Passo 6: Usar Anúncios no App

### Banner (simples, no topo/rodapé):

```dart
import 'src/presentation/widgets/banner_ad_widget.dart';

// No seu Widget:
Column(
  children: [
    // Seu conteúdo
    const BannerAdWidget(),
  ],
)
```

### Intersticial (ao passar de tela):

```dart
import 'src/core/services/admob_service.dart';

// Ao navegar entre telas:
final interstitialAd = await AdMobService.loadInterstitialAd();
if (interstitialAd != null) {
  interstitialAd.show();
}
```

### Recompensado (quando usuário clica em botão):

```dart
final rewardedAd = await AdMobService.loadRewardedAd();
if (rewardedAd != null) {
  rewardedAd.show(
    onUserEarnedReward: (AdWithoutView ad, RewardItem reward) {
      // Dar recompensa ao usuário
      print('Usuário ganhou ${reward.amount} ${reward.type}');
    },
  );
}
```

## ✅ Passo 7: Testar com IDs de Teste

**IMPORTANTE:** Sempre teste com IDs de teste antes de usar IDs reais!

IDs de teste Google:

```dart
// Banner
ca-app-pub-3940256099942544/6300978111

// Intersticial
ca-app-pub-3940256099942544/1033173712

// Recompensado
ca-app-pub-3940256099942544/5224354917
```

**Já estão configurados em `admob_service.dart`!**

## ✅ Passo 8: Compilar para Android

```bash
cd C:\Users\bruno\OneDrive\Desktop\C\no_topo

# Build APK (para testes)
flutter build apk --release

# Build Bundle (para Play Store)
flutter build appbundle --release
```

## ✅ Passo 9: Publicar na Play Store

1. Acesse: https://play.google.com/console
2. Crie um novo aplicativo
3. Preencha informações:
   - Nome: "No Topo"
   - Descrição: "Social ranking platform para tech enthusiasts"
   - Screenshots: 2-5 screenshots do app
   - Ícone: 512x512 PNG

4. Upload:
   - Em "Produção", clique "Criar release"
   - Upload: `build/app/outputs/bundle/release/app-release.aab`

5. Preencha:
   - Categoria: Social
   - Faixa etária: 13+
   - Política de privacidade (use Google Privacy Policy Generator)

6. Clique "Enviar para revisão"

**Tempo de revisão:** 2-4 horas

## 💰 Ganhar Dinheiro

Após publicação e ~1000 usuários ativos:

1. AdMob vai começar a pagar por:
   - **Banner Ads**: ~$0.25-1 por 1000 impressões
   - **Intersticial**: ~$1-3 por 1000 impressões
   - **Recompensado**: ~$0.50-3 por 1000 impressões

2. **Payout mínimo**: $100 (transferido para sua conta bancária via Google AdSense)

3. **Previsão**: Com 10k usuários ativos = ~$50-200/mês

## ⚠️ Dicas Importantes

❌ NÃO faça:
- Clique em seus próprios anúncios
- Peça para outros clicarem
- Coloque muitos anúncios (máximo 3 por tela)
- Esconda anúncios com cores iguais ao fundo

✅ FAÇA:
- Teste com IDs de teste primeiro
- Monitore seu CTR (clique) no AdMob console
- Otimize posicionamento dos anúncios
- Ganhe mais com anuários recompensados

## 📊 Monitorar Ganhos

1. AdMob Console: https://admob.google.com
2. Veja em tempo real:
   - Impressões (quantas vezes anúncio foi visto)
   - Cliques (quantas vezes foi clicado)
   - CTR (taxa de clique)
   - Estimated Earnings ($)

## 🔗 Links Úteis

- AdMob: https://admob.google.com
- Play Store Console: https://play.google.com/console
- Flutter Google Mobile Ads: https://pub.dev/packages/google_mobile_ads
- Privacy Policy Generator: https://termsfeed.com/privacy-policy-generator/
