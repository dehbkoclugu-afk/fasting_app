import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../core/config/build_config.dart';

class AdmobService {
  static final AdmobService _instance = AdmobService._();
  factory AdmobService() => _instance;
  AdmobService._();

  // Banner Ad Unit IDs
  static String get bannerAdUnitId {
    // Do not enable ATT on iOS just because this is a debug build.
    if (Platform.isIOS && BuildConfig.admobBannerId.isEmpty) return '';
    if (kDebugMode) {
      return Platform.isAndroid
          ? 'ca-app-pub-3940256099942544/6300978111'
          : 'ca-app-pub-3940256099942544/2934735716';
    }
    return BuildConfig.admobBannerId;
  }

  // Interstitial Ad Unit IDs
  static String get interstitialAdUnitId {
    if (Platform.isIOS && BuildConfig.admobInterstitialId.isEmpty) return '';
    if (kDebugMode) {
      return Platform.isAndroid
          ? 'ca-app-pub-3940256099942544/1033173712'
          : 'ca-app-pub-3940256099942544/4411468910';
    }
    return BuildConfig.admobInterstitialId;
  }

  /// False when this build carries no ad units (the iOS build until its
  /// AdMob account exists). Nothing ad-related should run or be sold then.
  static bool get hasAdUnits =>
      bannerAdUnitId.isNotEmpty || interstitialAdUnitId.isNotEmpty;

  BannerAd? _bannerAd;
  InterstitialAd? _interstitialAd;
  bool _isInitialized = false;
  bool _canRequestAds = false;
  Future<void>? _initializing;
  bool get canLoadAds => _isInitialized && _canRequestAds;

  Future<void> initialize() {
    if (_isInitialized) return Future.value();
    return _initializing ??= _initialize().whenComplete(
      () => _initializing = null,
    );
  }

  Future<void> _initialize() async {
    if (!hasAdUnits) return;
    final consentUpdated = Completer<void>();

    void completeConsent() {
      if (!consentUpdated.isCompleted) consentUpdated.complete();
    }

    try {
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () async {
          try {
            await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
            _canRequestAds = await ConsentInformation.instance.canRequestAds();
          } catch (error) {
            debugPrint('Ad consent form error: $error');
            _canRequestAds = false;
          } finally {
            completeConsent();
          }
        },
        (error) async {
          debugPrint('Ad consent update error: $error');
          try {
            _canRequestAds = await ConsentInformation.instance.canRequestAds();
          } catch (_) {
            _canRequestAds = false;
          } finally {
            completeConsent();
          }
        },
      );
    } catch (error) {
      debugPrint('Ad consent initialization error: $error');
      _canRequestAds = false;
      completeConsent();
    }

    try {
      await consentUpdated.future.timeout(const Duration(seconds: 8));
    } on TimeoutException {
      debugPrint('Ad consent initialization timed out.');
      _canRequestAds = false;
    }

    if (!_canRequestAds) return;

    try {
      await MobileAds.instance.initialize();
      _isInitialized = true;
    } catch (error) {
      debugPrint('Mobile ads initialization error: $error');
    }
  }

  // Banner Ad
  BannerAd? get bannerAd => _bannerAd;

  void loadBannerAd({Function(BannerAd)? onLoaded}) {
    if (!_isInitialized || bannerAdUnitId.isEmpty) return;
    _bannerAd?.dispose();
    _bannerAd = BannerAd(
      adUnitId: bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        // A newer loadBannerAd() call may have replaced this ad already;
        // only the current one may update or clear _bannerAd.
        onAdLoaded: (ad) {
          if (!identical(_bannerAd, ad)) return;
          onLoaded?.call(ad as BannerAd);
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('Banner ad failed to load: $error');
          ad.dispose();
          if (identical(_bannerAd, ad)) _bannerAd = null;
        },
      ),
    )..load();
  }

  void disposeBannerAd() {
    _bannerAd?.dispose();
    _bannerAd = null;
  }

  // Interstitial Ad
  bool _loadingInterstitial = false;

  void loadInterstitialAd() {
    if (!_isInitialized || interstitialAdUnitId.isEmpty) return;
    // The timer screen asks every time its tab is rebuilt; a second ad would
    // overwrite the first without disposing it.
    if (_interstitialAd != null || _loadingInterstitial) return;
    _loadingInterstitial = true;
    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _loadingInterstitial = false;
          _interstitialAd = ad;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _interstitialAd = null;
              loadInterstitialAd(); // Preload next
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              _interstitialAd = null;
            },
          );
        },
        onAdFailedToLoad: (error) {
          _loadingInterstitial = false;
          debugPrint('Interstitial ad failed to load: $error');
          _interstitialAd = null;
        },
      ),
    );
  }

  Future<void> showInterstitialAd() async {
    if (!_isInitialized) return;
    if (_interstitialAd != null) {
      await _interstitialAd!.show();
    } else {
      loadInterstitialAd();
    }
  }

  Future<bool> showPrivacyOptions() async {
    final result = Completer<bool>();
    ConsentForm.showPrivacyOptionsForm(
      (error) => result.complete(error == null),
    );
    return result.future;
  }

  void dispose() {
    _bannerAd?.dispose();
    _interstitialAd?.dispose();
  }
}
