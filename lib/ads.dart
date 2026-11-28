import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

// معرّفات الإعلانات. القيم الافتراضية هي معرّفات الاختبار الرسمية من Google.
// عند النشر الحقيقي مرّر معرّفاتك عبر --dart-define (انظر README) أو متغيرات GitHub.
const String kBannerId = String.fromEnvironment('ADMOB_BANNER',
    defaultValue: 'ca-app-pub-3940256099942544/6300978111');
const String kInterstitialId = String.fromEnvironment('ADMOB_INTERSTITIAL',
    defaultValue: 'ca-app-pub-3940256099942544/1033173712');
const String kRewardedId = String.fromEnvironment('ADMOB_REWARDED',
    defaultValue: 'ca-app-pub-3940256099942544/5224354917');

class Ads {
  static InterstitialAd? _interstitial;
  static RewardedAd? _rewarded;
  static int _stageCounter = 0;
  static bool _started = false;

  /// true بعد الحصول على موافقة المستخدم (إن لزمت) وتهيئة الإعلانات.
  static final ValueNotifier<bool> ready = ValueNotifier(false);

  /// true إذا كان على المستخدم أن يجد زر «خيارات الخصوصية» في الإعدادات (مستخدمو أوروبا مثلاً).
  static final ValueNotifier<bool> privacyOptionsRequired = ValueNotifier(false);

  /// يطلب موافقة الإعلانات (UMP) أولاً ثم يهيّئ الإعلانات. إن لم تُضبط رسالة في AdMob أو
  /// لم يكن المستخدم في منطقة تتطلبها فلا تظهر أي نافذة وتبدأ الإعلانات مباشرة.
  static Future<void> init() async {
    final done = Completer<void>();
    void finish() {
      if (!done.isCompleted) done.complete();
    }

    try {
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () {
          ConsentForm.loadAndShowConsentFormIfRequired((formError) async {
            await _afterConsent();
            finish();
          });
        },
        (error) async {
          await _afterConsent();
          finish();
        },
      );
    } catch (_) {
      await _afterConsent();
      finish();
    }
    await done.future.timeout(const Duration(seconds: 30), onTimeout: () {});
  }

  static Future<void> _afterConsent() async {
    try {
      final status = await ConsentInformation.instance
          .getPrivacyOptionsRequirementStatus();
      privacyOptionsRequired.value =
          status == PrivacyOptionsRequirementStatus.required;
      final can = await ConsentInformation.instance.canRequestAds();
      if (can && !_started) {
        _started = true;
        await MobileAds.instance.initialize();
        ready.value = true;
        _loadInterstitial();
        _loadRewarded();
      }
    } catch (_) {
      // أي خطأ في الموافقة: لا نعرض إعلانات بدل المخاطرة
    }
  }

  /// يفتح نافذة تغيير خيارات الخصوصية (من الإعدادات).
  static void showPrivacyOptions() {
    ConsentForm.showPrivacyOptionsForm((formError) {});
  }

  static void _loadInterstitial() {
    if (!ready.value) return;
    InterstitialAd.load(
      adUnitId: kInterstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitial = ad,
        onAdFailedToLoad: (_) => _interstitial = null,
      ),
    );
  }

  static void _loadRewarded() {
    if (!ready.value) return;
    RewardedAd.load(
      adUnitId: kRewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => _rewarded = ad,
        onAdFailedToLoad: (_) => _rewarded = null,
      ),
    );
  }

  /// إعلان بيني كل [every] مرحلة منتهية (لا نزعج اللاعب كثيراً)
  static void stageFinished({int every = 2}) {
    _stageCounter++;
    if (_stageCounter % every != 0) return;
    final ad = _interstitial;
    if (ad == null) {
      _loadInterstitial();
      return;
    }
    _interstitial = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        _loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        a.dispose();
        _loadInterstitial();
      },
    );
    ad.show();
  }

  /// إعلان مكافأة: اللاعب يختار المشاهدة مقابل لمعات
  static void showRewarded({
    required VoidCallback onReward,
    required VoidCallback onUnavailable,
  }) {
    final ad = _rewarded;
    if (ad == null) {
      _loadRewarded();
      onUnavailable();
      return;
    }
    _rewarded = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        _loadRewarded();
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        a.dispose();
        _loadRewarded();
      },
    );
    ad.show(onUserEarnedReward: (view, reward) => onReward());
  }
}

/// بانر صغير أسفل الشاشة
class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({super.key});

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _ad;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    if (Ads.ready.value) {
      _create();
    } else {
      Ads.ready.addListener(_onReady);
    }
  }

  void _onReady() {
    if (Ads.ready.value && _ad == null && mounted) {
      Ads.ready.removeListener(_onReady);
      _create();
    }
  }

  void _create() {
    _ad = BannerAd(
      adUnitId: kBannerId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, _) => ad.dispose(),
      ),
    )..load();
  }

  @override
  void dispose() {
    Ads.ready.removeListener(_onReady);
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (!_loaded || ad == null) return const SizedBox.shrink();
    return SizedBox(
      width: ad.size.width.toDouble(),
      height: ad.size.height.toDouble(),
      child: AdWidget(ad: ad),
    );
  }
}
