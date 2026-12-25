import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../core/platform_utils.dart';
import '../providers.dart';

// Google official Android rewarded test ad unit ID for debug/profile builds.
const String _testRewardedAdUnitId = 'ca-app-pub-XXXXXXXXXXXXXXXX/YYYYYYYYYY';

String get rewardedBuffAdUnitId => kReleaseMode
    ? 'ca-app-pub-XXXXXXXXXXXXXXXX/YYYYYYYYYY'
    : _testRewardedAdUnitId;

String get rewardedEssenceAdUnitId => kReleaseMode
    ? 'ca-app-pub-XXXXXXXXXXXXXXXX/YYYYYYYYYY'
    : _testRewardedAdUnitId;

String get rewardedSunSpiritAdUnitId => kReleaseMode
    ? 'ca-app-pub-XXXXXXXXXXXXXXXX/YYYYYYYYYY'
    : _testRewardedAdUnitId;

class AdHelper {
  static bool _initialized = false;
  static Future<bool>? _initFuture;

  static bool get isSupported => PlatformUtils.supportsAds;

  static Future<bool> initialize() {
    if (!isSupported) return Future.value(false);
    if (_initialized) return Future.value(true);
    return _initFuture ??= () async {
      try {
        await MobileAds.instance.initialize();
        _initialized = true;
        return true;
      } catch (error) {
        if (kDebugMode) {
          debugPrint('MobileAds init error: $error');
        }
        return false;
      }
    }();
  }
}

class AdManager {
  AdManager(this.ref);

  final Ref ref;
  final Map<String, RewardedAd> _cachedAds = {};
  final Set<String> _loadingIds = {};
  bool _isShowing = false;
  bool _isLoadingForShow = false;
  bool _disposed = false;

  Future<void> preloadAll() async {
    if (!AdHelper.isSupported || _disposed) return;
    final ok = await AdHelper.initialize();
    if (!ok || _disposed) return;
    _preload(rewardedBuffAdUnitId);
    _preload(rewardedEssenceAdUnitId);
    _preload(rewardedSunSpiritAdUnitId);
  }

  void _preload(String adUnitId) {
    if (_disposed ||
        _cachedAds.containsKey(adUnitId) ||
        _loadingIds.contains(adUnitId)) {
      return;
    }
    _loadingIds.add(adUnitId);
    RewardedAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (RewardedAd ad) {
          _loadingIds.remove(adUnitId);
          if (_disposed) {
            ad.dispose();
            return;
          }
          _cachedAds[adUnitId]?.dispose();
          _cachedAds[adUnitId] = ad;
        },
        onAdFailedToLoad: (LoadAdError error) {
          _loadingIds.remove(adUnitId);
          if (kDebugMode) {
            debugPrint('Rewarded preload failed ($adUnitId): $error');
          }
        },
      ),
    );
  }

  Future<void> showRewardedAd({
    required String adUnitId,
    required VoidCallback onRewardEarned,
    required VoidCallback onAdFailed,
    VoidCallback? onAdDismissedWithoutReward,
  }) async {
    if (!AdHelper.isSupported) {
      onAdFailed();
      return;
    }
    if (_isShowing || _isLoadingForShow) return;

    await AdHelper.initialize();
    final cached = _cachedAds.remove(adUnitId);
    if (cached != null) {
      _presentAd(
        adUnitId: adUnitId,
        ad: cached,
        onRewardEarned: onRewardEarned,
        onAdFailed: onAdFailed,
        onAdDismissedWithoutReward: onAdDismissedWithoutReward,
      );
      return;
    }

    _isLoadingForShow = true;
    ref.read(gameProvider.notifier).addNotification('광고를 준비하고 있습니다...');
    RewardedAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (RewardedAd ad) {
          _isLoadingForShow = false;
          if (_disposed) {
            ad.dispose();
            return;
          }
          _presentAd(
            adUnitId: adUnitId,
            ad: ad,
            onRewardEarned: onRewardEarned,
            onAdFailed: onAdFailed,
            onAdDismissedWithoutReward: onAdDismissedWithoutReward,
          );
        },
        onAdFailedToLoad: (LoadAdError error) {
          _isLoadingForShow = false;
          onAdFailed();
        },
      ),
    );
  }

  void _presentAd({
    required String adUnitId,
    required RewardedAd ad,
    required VoidCallback onRewardEarned,
    required VoidCallback onAdFailed,
    VoidCallback? onAdDismissedWithoutReward,
  }) {
    _isShowing = true;
    var rewardEarned = false;
    final soundManager = ref.read(soundManagerProvider);
    unawaited(soundManager.pauseForAd());

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _isShowing = false;
        unawaited(soundManager.resumeAfterAd());
        if (!rewardEarned) {
          onAdDismissedWithoutReward?.call();
        }
        _preload(adUnitId);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _isShowing = false;
        unawaited(soundManager.resumeAfterAd());
        onAdFailed();
        _preload(adUnitId);
      },
    );

    ad.show(
      onUserEarnedReward: (AdWithoutView ad, RewardItem reward) {
        rewardEarned = true;
        onRewardEarned();
      },
    );
  }

  void dispose() {
    _disposed = true;
    for (final ad in _cachedAds.values) {
      ad.dispose();
    }
    _cachedAds.clear();
  }
}
