import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../constants/ad_units.dart';

/// Gerencia inicialização do Google Mobile Ads, pré-carregamento e exibição
/// controlada de Intersticial (máx. 1x/dia ao bater meta) e Rewarded (desbloqueio de temas).
class AdService {
  AdService._();

  static InterstitialAd? _interstitialAd;
  static bool _isLoadingInterstitial = false;

  static RewardedAd? _rewardedAd;
  static bool _isLoadingRewarded = false;

  static Future<void> init() async {
    try {
      await MobileAds.instance.initialize();
      preloadInterstitial();
      preloadRewarded();
    } catch (_) {
      // Fallback silencioso offline ou em ambientes sem Google Play Services.
    }
  }

  static void preloadInterstitial() {
    if (_interstitialAd != null || _isLoadingInterstitial) return;
    _isLoadingInterstitial = true;

    InterstitialAd.load(
      adUnitId: AdUnits.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isLoadingInterstitial = false;
        },
        onAdFailedToLoad: (_) {
          _interstitialAd = null;
          _isLoadingInterstitial = false;
        },
      ),
    );
  }

  /// Exibe o intersticial pré-carregado, se disponível.
  /// Retorna `true` se o anúncio foi disparado.
  static Future<bool> showInterstitialIfAvailable() async {
    final ad = _interstitialAd;
    if (ad == null) {
      preloadInterstitial();
      return false;
    }

    _interstitialAd = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        preloadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        preloadInterstitial();
      },
    );

    try {
      await ad.show();
      return true;
    } catch (_) {
      ad.dispose();
      preloadInterstitial();
      return false;
    }
  }

  static void preloadRewarded() {
    if (_rewardedAd != null || _isLoadingRewarded) return;
    _isLoadingRewarded = true;

    RewardedAd.load(
      adUnitId: AdUnits.rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _isLoadingRewarded = false;
        },
        onAdFailedToLoad: (_) {
          _rewardedAd = null;
          _isLoadingRewarded = false;
        },
      ),
    );
  }

  /// Exibe um anúncio recompensado para desbloquear temas de garrafa.
  static void showRewardedAd({
    required VoidCallback onRewardEarned,
    required VoidCallback onAdUnavailable,
  }) {
    final cached = _rewardedAd;
    if (cached != null) {
      _rewardedAd = null;
      _presentRewarded(cached, onRewardEarned, onAdUnavailable);
      return;
    }

    // Tenta carregar sob demanda se ainda não estava em cache
    RewardedAd.load(
      adUnitId: AdUnits.rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _presentRewarded(ad, onRewardEarned, onAdUnavailable);
        },
        onAdFailedToLoad: (_) {
          onAdUnavailable();
        },
      ),
    );
  }

  static void _presentRewarded(
    RewardedAd ad,
    VoidCallback onRewardEarned,
    VoidCallback onAdUnavailable,
  ) {
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        preloadRewarded();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        preloadRewarded();
        onAdUnavailable();
      },
    );

    ad.show(
      onUserEarnedReward: (AdWithoutView ad, RewardItem reward) {
        onRewardEarned();
      },
    );
  }
}
