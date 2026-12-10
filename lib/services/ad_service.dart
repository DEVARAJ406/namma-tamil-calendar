import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../config/ad_config.dart';

class AdService {
  AdService._();
  static final AdService instance = AdService._();

  bool _initialized = false;
  InterstitialAd? _interstitialAd;
  AppOpenAd? _appOpenAd;
  DateTime? _lastInterstitialShown;
  DateTime? _lastAppOpenShown;

  Future<void> init() async {
    if (_initialized) return;
    try {
      // Request Google UMP consent update if applicable (failsafe when offline)
      final params = ConsentRequestParameters();
      ConsentInformation.instance.requestConsentInfoUpdate(
        params,
        () async {
          if (await ConsentInformation.instance.isConsentFormAvailable()) {
            ConsentForm.loadAndShowConsentFormIfRequired((_) {});
          }
        },
        (_) {},
      );
    } catch (_) {}

    try {
      await MobileAds.instance.initialize();
      _initialized = true;
      _loadInterstitial();
      _loadAppOpenAd();
    } catch (_) {
      _initialized = false;
    }
  }

  BannerAd? createBannerAd({
    required VoidCallback onLoaded,
    required VoidCallback onFailed,
  }) {
    if (!_initialized) return null;
    try {
      return BannerAd(
        adUnitId: AdConfig.bannerAdUnitId,
        size: AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (_) => onLoaded(),
          onAdFailedToLoad: (ad, _) {
            ad.dispose();
            onFailed();
          },
        ),
      )..load();
    } catch (_) {
      return null;
    }
  }

  NativeAd? createNativeAd({
    required VoidCallback onLoaded,
    required VoidCallback onFailed,
    required Color primaryColor,
    required bool isDark,
  }) {
    if (!_initialized) return null;
    try {
      return NativeAd(
        adUnitId: AdConfig.nativeAdUnitId,
        request: const AdRequest(),
        listener: NativeAdListener(
          onAdLoaded: (_) => onLoaded(),
          onAdFailedToLoad: (ad, _) {
            ad.dispose();
            onFailed();
          },
        ),
        nativeTemplateStyle: NativeTemplateStyle(
          templateType: TemplateType.small,
          mainBackgroundColor:
              isDark ? const Color(0xFF1F1A17) : Colors.white,
          cornerRadius: 14,
          callToActionTextStyle: NativeTemplateTextStyle(
            textColor: Colors.white,
            backgroundColor: primaryColor,
            style: NativeTemplateFontStyle.bold,
            size: 14,
          ),
          primaryTextStyle: NativeTemplateTextStyle(
            textColor: isDark ? Colors.white : Colors.black87,
            style: NativeTemplateFontStyle.bold,
            size: 15,
          ),
          secondaryTextStyle: NativeTemplateTextStyle(
            textColor: isDark ? Colors.white70 : Colors.black54,
            size: 13,
          ),
        ),
      )..load();
    } catch (_) {
      return null;
    }
  }

  void _loadInterstitial() {
    if (!_initialized) return;
    try {
      InterstitialAd.load(
        adUnitId: AdConfig.interstitialAdUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            _interstitialAd = ad;
            ad.fullScreenContentCallback = FullScreenContentCallback(
              onAdDismissedFullScreenContent: (ad) {
                ad.dispose();
                _interstitialAd = null;
                _loadInterstitial();
              },
              onAdFailedToShowFullScreenContent: (ad, _) {
                ad.dispose();
                _interstitialAd = null;
                _loadInterstitial();
              },
            );
          },
          onAdFailedToLoad: (_) {
            _interstitialAd = null;
          },
        ),
      );
    } catch (_) {
      _interstitialAd = null;
    }
  }

  /// Shows an interstitial ad only at safe navigation transitions,
  /// frequency-capped to at most once every 3 minutes.
  void showInterstitialIfReady() {
    final now = DateTime.now();
    if (_lastInterstitialShown != null &&
        now.difference(_lastInterstitialShown!).inMinutes < 3) {
      return;
    }
    if (_interstitialAd != null) {
      _lastInterstitialShown = now;
      _interstitialAd!.show();
      _interstitialAd = null;
    }
  }

  void _loadAppOpenAd() {
    if (!_initialized) return;
    try {
      AppOpenAd.load(
        adUnitId: AdConfig.appOpenAdUnitId,
        request: const AdRequest(),
        adLoadCallback: AppOpenAdLoadCallback(
          onAdLoaded: (ad) => _appOpenAd = ad,
          onAdFailedToLoad: (_) => _appOpenAd = null,
        ),
      );
    } catch (_) {
      _appOpenAd = null;
    }
  }

  void showAppOpenIfReady() {
    final now = DateTime.now();
    if (_lastAppOpenShown != null &&
        now.difference(_lastAppOpenShown!).inMinutes < 10) {
      return;
    }
    if (_appOpenAd != null) {
      _lastAppOpenShown = now;
      _appOpenAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _appOpenAd = null;
          _loadAppOpenAd();
        },
        onAdFailedToShowFullScreenContent: (ad, _) {
          ad.dispose();
          _appOpenAd = null;
          _loadAppOpenAd();
        },
      );
      _appOpenAd!.show();
      _appOpenAd = null;
    }
  }
}
