import 'dart:io';

/// Google AdMob configuration for Namma Tamil Calendar.
/// Uses official Google AdMob Test Ad Unit IDs during development.
/// Replace these with your live AdMob IDs before Google Play production release.
class AdConfig {
  static String get bannerAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/6300978111';
    }
    return 'ca-app-pub-3940256099942544/2934735716';
  }

  static String get nativeAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/2247696110';
    }
    return 'ca-app-pub-3940256099942544/3986624511';
  }

  static String get interstitialAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/1033173712';
    }
    return 'ca-app-pub-3940256099942544/4411468910';
  }

  static String get appOpenAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/9257395921';
    }
    return 'ca-app-pub-3940256099942544/5575463023';
  }
}
