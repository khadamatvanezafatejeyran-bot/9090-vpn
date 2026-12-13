import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdsService extends ChangeNotifier {
  AdsService._();

  static final AdsService instance = AdsService._();
  static const _testBannerId = 'ca-app-pub-3940256099942544/6300978111';
  static const _testInterstitialId = 'ca-app-pub-3940256099942544/1033173712';

  BannerAd? _bannerAd;
  InterstitialAd? _interstitialAd;
  bool _initialized = false;
  bool _adsAllowed = false;

  BannerAd? get bannerAd => _bannerAd;

  String get _bannerId => kDebugMode
      ? _testBannerId
      : const String.fromEnvironment('ADMOB_BANNER_AD_UNIT_ID');

  String get _interstitialId => kDebugMode
      ? _testInterstitialId
      : const String.fromEnvironment('ADMOB_INTERSTITIAL_AD_UNIT_ID');

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    final consentFinished = Completer<void>();
    try {
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () async {
          try {
            await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
            await _initializeAdsIfAllowed();
          } catch (_) {
            // Ad failures must never prevent access to the VPN service.
          } finally {
            if (!consentFinished.isCompleted) consentFinished.complete();
          }
        },
        (_) async {
          try {
            await _initializeAdsIfAllowed();
          } catch (_) {
            // Ad failures must never prevent access to the VPN service.
          } finally {
            if (!consentFinished.isCompleted) consentFinished.complete();
          }
        },
      );
      await consentFinished.future.timeout(const Duration(seconds: 15));
    } catch (_) {
      // Consent service outages must never block the VPN.
    }
  }

  Future<void> _initializeAdsIfAllowed() async {
    if (!await ConsentInformation.instance.canRequestAds()) return;
    await MobileAds.instance.initialize();
    _adsAllowed = true;
    _loadBanner();
    _loadInterstitial();
  }

  void _loadBanner() {
    if (!_adsAllowed || _bannerId.isEmpty || _bannerAd != null) return;
    final ad = BannerAd(
      adUnitId: _bannerId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (loadedAd) {
          _bannerAd = loadedAd as BannerAd;
          notifyListeners();
        },
        onAdFailedToLoad: (failedAd, _) {
          failedAd.dispose();
          _bannerAd = null;
          notifyListeners();
        },
      ),
    );
    _bannerAd = ad;
    ad.load();
  }

  void _loadInterstitial() {
    if (!_adsAllowed || _interstitialId.isEmpty || _interstitialAd != null) {
      return;
    }
    InterstitialAd.load(
      adUnitId: _interstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitialAd = ad,
        onAdFailedToLoad: (_) => _interstitialAd = null,
      ),
    );
  }

  Future<void> showBeforeConnect() => _showInterstitial();

  Future<void> showAfterConnected() => _showInterstitial();

  Future<void> _showInterstitial() async {
    final ad = _interstitialAd;
    _interstitialAd = null;
    _loadInterstitial();
    if (ad == null) return;

    final dismissed = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback<InterstitialAd>(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        if (!dismissed.isCompleted) dismissed.complete();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        if (!dismissed.isCompleted) dismissed.complete();
      },
    );
    try {
      await ad.show();
      await dismissed.future.timeout(const Duration(seconds: 30));
    } catch (_) {
      ad.dispose();
    }
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    _interstitialAd?.dispose();
    _bannerAd = null;
    _interstitialAd = null;
    super.dispose();
  }
}
