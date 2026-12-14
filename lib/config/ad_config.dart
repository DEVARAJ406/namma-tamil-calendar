import 'dart:io';

/// Google AdMob configuration for Namma Tamil Calendar.
///
/// Uses official Google AdMob Test Ad Unit IDs by default so manual testing
/// never triggers invalid traffic on live ads.
///
/// For Google Play production release, either:
/// 1. Pass production IDs via `--dart-define=ADMOB_BANNER_ID=...`, or
/// 2. Replace the fallback test IDs below before building your signed `.aab`.
class AdConfig {
  static const String _envBannerAndroid =
      String.fromEnvironment('ADMOB_BANNER_ID');
  static const String _envNativeAndroid =
      String.fromEnvironment('ADMOB_NATIVE_ID');
  static const String _envInterstitialAndroid =
      String.fromEnvironment('ADMOB_INTERSTITIAL_ID');
  static const String _envAppOpenAndroid =
      String.fromEnvironment('ADMOB_APP_OPEN_ID');

  static String get bannerAdUnitId {
    if (Platform.isAndroid) {
      return _envBannerAndroid.isNotEmpty
          ? _envBannerAndroid
          : 'ca-app-pub-3940256099942544/6300978111';
    }
    return 'ca-app-pub-3940256099942544/2934735716';
  }

  static String get nativeAdUnitId {
    if (Platform.isAndroid) {
      return _envNativeAndroid.isNotEmpty
          ? _envNativeAndroid
          : 'ca-app-pub-3940256099942544/2247696110';
    }
    return 'ca-app-pub-3940256099942544/3986624511';
  }

  static String get interstitialAdUnitId {
    if (Platform.isAndroid) {
      return _envInterstitialAndroid.isNotEmpty
          ? _envInterstitialAndroid
          : 'ca-app-pub-3940256099942544/1033173712';
    }
    return 'ca-app-pub-3940256099942544/4411468910';
  }

  static String get appOpenAdUnitId {
    if (Platform.isAndroid) {
      return _envAppOpenAndroid.isNotEmpty
          ? _envAppOpenAndroid
          : 'ca-app-pub-3940256099942544/9257395921';
    }
    return 'ca-app-pub-3940256099942544/5575463023';
  }
}
