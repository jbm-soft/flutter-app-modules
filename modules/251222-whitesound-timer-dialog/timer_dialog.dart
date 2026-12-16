import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/timer_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/premium_provider.dart';
import '../providers/rewarded_ad_provider.dart';
import '../services/monetization_manager.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../theme/app_theme.dart';

/// 타이머 설정 다이얼로그
class TimerDialog extends ConsumerStatefulWidget {
  const TimerDialog({super.key});

  @override
  ConsumerState<TimerDialog> createState() => _TimerDialogState();
}

class _TimerDialogState extends ConsumerState<TimerDialog> {
  int? _selectedMinutes;
  final _customController = TextEditingController();

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final timerState = ref.watch(timerNotifierProvider);
    final isPremium = ref.watch(premiumProvider);
    final isKorean = locale.languageCode == 'ko';

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.deepViolet.withOpacity(0.95),
            AppTheme.softIndigo.withOpacity(0.95),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: AlertDialog(
        backgroundColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.skyBlue.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                timerState.isActive ? Icons.timer : Icons.timer_outlined,
                color: AppTheme.skyBlue,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                isKorean ? '수면 타이머' : 'Sleep Timer',
                style: AppTheme.titleTextStyle.copyWith(fontSize: 22),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 빠른 선택 버튼
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _buildQuickButton(15, isKorean, false, isPremium),
                _buildQuickButton(30, isKorean, false, isPremium),
                _buildQuickButton(60, isKorean, false, isPremium),
                _buildQuickButton(240, isKorean, true, isPremium), // 4 hours
                _buildQuickButton(480, isKorean, true, isPremium), // 8 hours
              ],
            ),
            const SizedBox(height: 20),
            // 커스텀 입력 (프리미엄만 무제한)
            Container(
              decoration: BoxDecoration(
                color: AppTheme.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppTheme.white.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: TextField(
                controller: _customController,
                keyboardType: TextInputType.number,
                enabled: isPremium,
                style: AppTheme.bodyTextStyle,
                decoration: InputDecoration(
                  labelText: isKorean ? '커스텀 (분)' : 'Custom (minutes)',
                  labelStyle: AppTheme.secondaryTextStyle,
                  hintText: isPremium
                      ? (isKorean ? '원하는 시간 입력' : 'Enter desired time')
                      : (isKorean ? '프리미엄 필요' : 'Premium required'),
                  hintStyle: AppTheme.secondaryTextStyle,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.all(16),
                ),
                onChanged: isPremium
                    ? (value) {
                        final minutes = int.tryParse(value);
                        if (minutes != null && minutes > 0) {
                          setState(() {
                            _selectedMinutes = minutes;
                          });
                        }
                      }
                    : null,
              ),
            ),
            if (!isPremium) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.skyBlue.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.skyBlue.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: AppTheme.skyBlue, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isKorean
                            ? '무료 사용자는 최대 60분까지 설정 가능합니다'
                            : 'Free users can set up to 60 minutes',
                        style: AppTheme.secondaryTextStyle.copyWith(
                          fontSize: 12,
                          color: AppTheme.skyBlue,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            // 현재 타이머 상태
            if (timerState.isActive) ...[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.skyBlue.withOpacity(0.2),
                      AppTheme.softIndigo.withOpacity(0.2),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.skyBlue.withOpacity(0.5),
                    width: 2,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      isKorean ? '남은 시간' : 'Time Remaining',
                      style: AppTheme.secondaryTextStyle.copyWith(fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      timerState.formattedTime,
                      style: AppTheme.titleTextStyle.copyWith(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.skyBlue,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            // 광고 추가
            if (!isPremium) ...[
              const SizedBox(height: 20),
              Container(
                height: 60,
                decoration: BoxDecoration(
                  color: AppTheme.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const BannerAdWidget(
                  adSize: AdSize.banner,
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (timerState.isActive)
            TextButton(
              onPressed: () {
                ref.read(timerNotifierProvider.notifier).cancelTimer();
                Navigator.of(context).pop();
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.red.withOpacity(0.8),
              ),
              child: Text(isKorean ? '취소' : 'Cancel'),
            ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.white.withOpacity(0.7),
            ),
            child: Text(isKorean ? '닫기' : 'Close'),
          ),
          if (_selectedMinutes != null)
            ElevatedButton(
              onPressed: () =>
                  _handleStartTimer(_selectedMinutes!, isPremium, isKorean),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.skyBlue,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(isKorean ? '시작' : 'Start',
                  style: AppTheme.bodyTextStyle),
            ),
        ],
      ),
    );
  }

  Widget _buildQuickButton(
      int minutes, bool isKorean, bool isLocked, bool isPremium) {
    final isSelected = _selectedMinutes == minutes;
    final canUse = !isLocked || isPremium || minutes <= 60;

    return Container(
      decoration: BoxDecoration(
        gradient: isSelected
            ? LinearGradient(
                colors: [
                  AppTheme.skyBlue,
                  AppTheme.softIndigo,
                ],
              )
            : null,
        color: isSelected
            ? null
            : (!canUse
                ? AppTheme.white.withOpacity(0.1)
                : AppTheme.white.withOpacity(0.1)),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected
              ? AppTheme.skyBlue
              : (!canUse
                  ? AppTheme.white.withOpacity(0.2)
                  : AppTheme.white.withOpacity(0.3)),
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            if (canUse) {
              setState(() {
                _selectedMinutes = minutes;
              });
            } else if (isLocked && !isPremium) {
              // 리워드 광고 다이얼로그 표시
              _showRewardedAdDialog(minutes, isKorean);
            }
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${minutes}${isKorean ? '분' : 'm'}',
                  style: AppTheme.bodyTextStyle.copyWith(
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected
                        ? AppTheme.white
                        : (!canUse
                            ? AppTheme.white.withOpacity(0.5)
                            : AppTheme.white),
                  ),
                ),
                if (isLocked && !isPremium) ...[
                  const SizedBox(width: 6),
                  Icon(
                    Icons.lock,
                    size: 16,
                    color: isSelected
                        ? AppTheme.white
                        : AppTheme.white.withOpacity(0.5),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showRewardedAdDialog(int minutes, bool isKorean) {
    showDialog(
      context: context,
      builder: (context) => Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppTheme.deepViolet.withOpacity(0.95),
              AppTheme.softIndigo.withOpacity(0.95),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: AlertDialog(
          backgroundColor: Colors.transparent,
          title: Row(
            children: [
              Icon(Icons.video_library, color: AppTheme.skyBlue),
              const SizedBox(width: 8),
              Text(
                isKorean ? '리워드 광고' : 'Rewarded Ad',
                style: AppTheme.titleTextStyle,
              ),
            ],
          ),
          content: Text(
            isKorean
                ? '짧은 동영상을 시청하여 ${minutes ~/ 60}시간 수면 모드를 잠금 해제하시겠습니까?'
                : 'Watch a short video to unlock ${minutes ~/ 60}-hour sleep mode?',
            style: AppTheme.bodyTextStyle,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(isKorean ? '취소' : 'Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _showRewardedAd(minutes, isKorean);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.skyBlue,
              ),
              child: Text(isKorean ? '시청하기' : 'Watch'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showRewardedAd(int minutes, bool isKorean) async {
    final adManager = ref.read(rewardedAdManagerProvider);
    final success = await adManager.showRewardedAd(
      onRewarded: () {
        // 리워드 획득 - 8시간 타이머 시작
        ref.read(timerNotifierProvider.notifier).startTimer(minutes);
        Navigator.of(context).pop(); // 타이머 다이얼로그 닫기

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isKorean
                  ? '${minutes ~/ 60}시간 타이머가 시작되었습니다!'
                  : '${minutes ~/ 60}-hour timer started!',
            ),
            backgroundColor: AppTheme.softIndigo,
          ),
        );
      },
      onError: (error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isKorean
                  ? '광고를 불러올 수 없습니다. 다시 시도해주세요.'
                  : 'Failed to load ad. Please try again.',
            ),
            backgroundColor: Colors.red,
          ),
        );
      },
    );

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isKorean
                ? '광고가 준비되지 않았습니다. 잠시 후 다시 시도해주세요.'
                : 'Ad is not ready. Please try again later.',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _handleStartTimer(int minutes, bool isPremium, bool isKorean) {
    // 무료 사용자는 60분 제한
    if (!isPremium && minutes > 60) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isKorean
                ? '무료 사용자는 최대 60분까지 설정할 수 있습니다.'
                : 'Free users can set up to 60 minutes.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    ref.read(timerNotifierProvider.notifier).startTimer(minutes);
    Navigator.of(context).pop();
  }
}
