import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  static final AdService instance = AdService._();
  AdService._();

  // Production Ad Unit IDs (Real IDs)
  static const String _prodBannerId = 'ca-app-pub-3057303161949340/7647459298';
  static const String _prodRewardedId = 'ca-app-pub-3057303161949340/5247467176';
  static const String _prodInterstitialId = 'ca-app-pub-3057303161949340/2395132619';

  // Official Google AdMob Test Ad Unit IDs (Android)
  static const String _testBannerId = 'ca-app-pub-3940256099942544/6300978111';
  static const String _testRewardedId = 'ca-app-pub-3940256099942544/5224354917';
  static const String _testInterstitialId = 'ca-app-pub-3940256099942544/1033173712';

  // Dynamic router based on build mode (Debug vs Release) to protect your account from suspension
  static String get bannerAdUnitId => kDebugMode ? _testBannerId : _prodBannerId;
  static String get rewardedAdUnitId => kDebugMode ? _testRewardedId : _prodRewardedId;
  static String get interstitialAdUnitId => kDebugMode ? _testInterstitialId : _prodInterstitialId;

  bool get _isMobile => !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> initialize() async {
    if (_isMobile) {
      await MobileAds.instance.initialize();
    }
  }

  BannerAd? createBannerAd({required Function(Ad) onAdLoaded, required Function(Ad, LoadAdError) onAdFailedToLoad}) {
    if (!_isMobile) return null;
    
    return BannerAd(
      adUnitId: bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: onAdLoaded,
        onAdFailedToLoad: onAdFailedToLoad,
      ),
    );
  }

  void loadRewardedAd({
    required Function(RewardedAd) onAdLoaded,
    required Function(LoadAdError) onAdFailedToLoad,
  }) {
    if (!_isMobile) {
      onAdFailedToLoad(LoadAdError(0, 'Ads not supported on this platform', '', null));
      return;
    }

    RewardedAd.load(
      adUnitId: rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: onAdLoaded,
        onAdFailedToLoad: onAdFailedToLoad,
      ),
    );
  }

  void loadInterstitialAd({
    required Function(InterstitialAd) onAdLoaded,
    required Function(LoadAdError) onAdFailedToLoad,
  }) {
    if (!_isMobile) {
      onAdFailedToLoad(LoadAdError(0, 'Ads not supported on this platform', '', null));
      return;
    }

    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: onAdLoaded,
        onAdFailedToLoad: onAdFailedToLoad,
      ),
    );
  }

  void disposeAll() {}
}
