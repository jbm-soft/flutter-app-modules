import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/commerce_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../features/monetization/data/services/rewarded_ad_service.dart';
export '../../features/monetization/data/services/rewarded_ad_service.dart';

/// 리워드 광고 표시 유틸리티 (오프라인/광고차단 우회 방어 포함)
class AdUtils {
  AdUtils._();

  static const _loadTimeout = Duration(seconds: 10);

  /// 리워드 광고 시청 후 결과 반환
  static Future<RewardedAdResult> showRewardedAdWithFeedback({
    required BuildContext context,
  }) async {
    final service = RewardedAdService.instance;

    if (service.isReady) {
      final result = await _showAdSafely(context);
      if (!context.mounted) return result;
      return _resolveFinalResult(context, result);
    }

    await service.reset();

    final completer = Completer<RewardedAdResult>();

    if (context.mounted) {
      unawaited(
        showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (dialogCtx) => _AdLoadingDialog(
            timeout: _loadTimeout,
            onAdReady: () async {
              if (dialogCtx.mounted) {
                Navigator.of(dialogCtx, rootNavigator: true).pop();
              }
              await Future<void>.delayed(const Duration(milliseconds: 200));
              if (context.mounted) {
                final result = await _showAdSafely(context);
                if (!completer.isCompleted) completer.complete(result);
              } else {
                if (!completer.isCompleted) {
                  completer.complete(RewardedAdResult.failed);
                }
              }
            },
            onTimeout: () {
              if (dialogCtx.mounted) {
                Navigator.of(dialogCtx, rootNavigator: true).pop();
              }
              if (!completer.isCompleted) {
                completer.complete(RewardedAdResult.failed);
              }
            },
            onCancel: () {
              if (dialogCtx.mounted) {
                Navigator.of(dialogCtx, rootNavigator: true).pop();
              }
              if (!completer.isCompleted) {
                completer.complete(RewardedAdResult.cancelled);
              }
            },
          ),
        ),
      );
    } else {
      return RewardedAdResult.failed;
    }

    final rawResult = await completer.future;
    if (!context.mounted) return rawResult;
    return _resolveFinalResult(context, rawResult);
  }

  /// 실패 시 실제 네트워크 연결 여부를 확인하고 하루 1회만 양해 열람 허용
  static Future<RewardedAdResult> _resolveFinalResult(
    BuildContext context,
    RewardedAdResult result,
  ) async {
    if (result != RewardedAdResult.failed) return result;

    final online = await _hasAdNetworkAccess();
    if (!online) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('네트워크 연결 또는 광고 차단(DNS) 설정을 확인해주세요.'),
            duration: Duration(seconds: 3),
          ),
        );
      }
      return RewardedAdResult.failed;
    }

    // 온라인 상태에서 AdMob 물량 부족(No-fill)일 경우 하루 최대 1회 양해 개방
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final today =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final lastCourtesy = prefs.getString(CommerceConstants.settingAdFallbackDate);

    if (lastCourtesy != today) {
      await prefs.setString(CommerceConstants.settingAdFallbackDate, today);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('광고 물량이 일시 부족하여 오늘 1회 무료로 열어드렸습니다.'),
            duration: Duration(seconds: 2),
          ),
        );
      }
      return RewardedAdResult.courtesyFallback;
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('현재 준비된 광고가 없습니다. 잠시 후 다시 시도하거나 토큰/구독을 이용해주세요.'),
          duration: Duration(seconds: 3),
        ),
      );
    }
    return RewardedAdResult.failed;
  }

  static Future<bool> _hasAdNetworkAccess() async {
    if (kIsWeb) return false;
    try {
      final addrs = await InternetAddress.lookup('googleads.g.doubleclick.net')
          .timeout(const Duration(seconds: 3));
      if (addrs.isEmpty) return false;
      final ip = addrs.first.address;
      // DNS 광고 차단기(0.0.0.0 / 127.0.0.1) 판별
      if (ip == '0.0.0.0' || ip == '127.0.0.1' || ip == '::' || ip == '::1') {
        return false;
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<RewardedAdResult> _showAdSafely(BuildContext context) async {
    final result = await RewardedAdService.instance.showAd();
    if (result == RewardedAdResult.cancelled && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('광고를 끝까지 시청해야 해석이 해제됩니다.'),
          duration: Duration(seconds: 2),
        ),
      );
    }
    return result;
  }
}

class _AdLoadingDialog extends StatefulWidget {
  const _AdLoadingDialog({
    required this.timeout,
    required this.onAdReady,
    required this.onTimeout,
    required this.onCancel,
  });

  final Duration timeout;
  final Future<void> Function() onAdReady;
  final VoidCallback onTimeout;
  final VoidCallback onCancel;

  @override
  State<_AdLoadingDialog> createState() => _AdLoadingDialogState();
}

class _AdLoadingDialogState extends State<_AdLoadingDialog> {
  Timer? _countdown;
  Timer? _pollTimer;
  int _secondsLeft = 10;
  bool _adHandled = false;

  @override
  void initState() {
    super.initState();
    _secondsLeft = widget.timeout.inSeconds;
    _startPolling();
  }

  void _startPolling() {
    _adHandled = false;
    _pollTimer = Timer.periodic(const Duration(milliseconds: 400), (_) {
      if (RewardedAdService.instance.isReady && !_adHandled) {
        _adHandled = true;
        _pollTimer?.cancel();
        _countdown?.cancel();
        widget.onAdReady();
      }
    });

    _countdown = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final next = _secondsLeft - 1;
      if (next <= 0) {
        _countdown?.cancel();
        _pollTimer?.cancel();
        if (!_adHandled) {
          _adHandled = true;
          widget.onTimeout();
        }
        return;
      }
      setState(() => _secondsLeft = next);
    });
  }

  @override
  void dispose() {
    _countdown?.cancel();
    _pollTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: AppColors.backgroundCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 48,
                height: 48,
                child: CircularProgressIndicator(
                  color: AppColors.primaryPurpleLight,
                  strokeWidth: 3,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '광고 준비 중...',
                style:
                    AppTextStyles.heading4.copyWith(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                '잠시만 기다려 주세요 ($_secondsLeft초)',
                style:
                    AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: widget.onCancel,
                child: Text(
                  '취소',
                  style: AppTextStyles.labelMd
                      .copyWith(color: AppColors.textDisabled),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
