// Dummy implementation to avoid web compilation issues
// Full implementation only works on Android/iOS

class AdMobService {
  // IMPORTANTE: Substitua com seus IDs reais de AdMob
  // Obtenha em: https://admob.google.com
  
  static const String bannerAdUnitId = 'ca-app-pub-xxxxxxxxxxxxxxxx/yyyyyyyyyyyyyy';
  static const String interstitialAdUnitId = 'ca-app-pub-xxxxxxxxxxxxxxxx/yyyyyyyyyyyyyy';
  static const String rewardedAdUnitId = 'ca-app-pub-xxxxxxxxxxxxxxxx/yyyyyyyyyyyyyy';

  // IDs para testes (remover em produção)
  static const String testBannerId = 'ca-app-pub-3940256099942544/6300978111';
  static const String testInterstitialId = 'ca-app-pub-3940256099942544/1033173712';
  static const String testRewardedId = 'ca-app-pub-3940256099942544/5224354917';

  static bool isProduction = false;

  static Future<void> initializeMobileAds() async {
    // TODO: Implementar para Android/iOS com google_mobile_ads
    print('AdMob Service: Função disponível apenas em Android/iOS');
  }

  static dynamic createBannerAd() {
    // TODO: Implementar para Android/iOS
    print('Banner Ad: Função disponível apenas em Android/iOS');
    return null;
  }

  static Future<dynamic> loadInterstitialAd() async {
    // TODO: Implementar para Android/iOS
    print('Intersticial Ad: Função disponível apenas em Android/iOS');
    return null;
  }

  static Future<dynamic> loadRewardedAd() async {
    // TODO: Implementar para Android/iOS
    print('Rewarded Ad: Função disponível apenas em Android/iOS');
    return null;
  }
}
