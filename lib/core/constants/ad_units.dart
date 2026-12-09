import 'dart:io';

/// IDs de unidades de anúncio do Google AdMob.
///
/// Por padrão, utiliza os IDs oficiais de teste do Google para Android.
/// Antes de publicar na Google Play Store, defina [useProductionIds] como `true`
/// e substitua os valores `_prod*` pelos seus IDs reais do painel AdMob.
class AdUnits {
  AdUnits._();

  static const bool useProductionIds = false;

  // IDs oficiais de teste do Google AdMob (Android)
  static const String _testBannerAndroid =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _testInterstitialAndroid =
      'ca-app-pub-3940256099942544/1033173712';
  static const String _testRewardedAndroid =
      'ca-app-pub-3940256099942544/5224354917';

  // Substitua pelos seus IDs reais de produção antes de lançar na Play Store
  static const String _prodBannerAndroid =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _prodInterstitialAndroid =
      'ca-app-pub-3940256099942544/1033173712';
  static const String _prodRewardedAndroid =
      'ca-app-pub-3940256099942544/5224354917';

  static String get bannerAdUnitId {
    if (Platform.isAndroid) {
      return useProductionIds ? _prodBannerAndroid : _testBannerAndroid;
    }
    return _testBannerAndroid;
  }

  static String get interstitialAdUnitId {
    if (Platform.isAndroid) {
      return useProductionIds
          ? _prodInterstitialAndroid
          : _testInterstitialAndroid;
    }
    return _testInterstitialAndroid;
  }

  static String get rewardedAdUnitId {
    if (Platform.isAndroid) {
      return useProductionIds ? _prodRewardedAndroid : _testRewardedAndroid;
    }
    return _testRewardedAndroid;
  }
}
