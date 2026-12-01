import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/locale_provider.dart';

/// 도움말 다이얼로그
class HelpDialog extends ConsumerWidget {
  const HelpDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final isKorean = locale.languageCode == 'ko';

    return AlertDialog(
      title: Text(isKorean ? '사용 방법' : 'How to Use'),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildSection(
              context,
              isKorean ? '사운드 재생' : 'Playing Sounds',
              isKorean
                  ? '• 사운드 아이콘을 탭하여 재생/중지\n• 길게 누르면 볼륨 조절 슬라이더 표시'
                  : '• Tap sound icon to play/pause\n• Long press to show volume slider',
            ),
            const SizedBox(height: 16),
            _buildSection(
              context,
              isKorean ? '프리셋 저장' : 'Saving Presets',
              isKorean
                  ? '• 여러 사운드를 조합하여 재생\n• "Save Mix" 버튼으로 현재 조합 저장\n• "Load Mix" 버튼으로 저장된 조합 불러오기'
                  : '• Combine multiple sounds\n• Use "Save Mix" to save current combination\n• Use "Load Mix" to load saved presets',
            ),
            const SizedBox(height: 16),
            _buildSection(
              context,
              isKorean ? '타이머' : 'Timer',
              isKorean
                  ? '• 타이머 버튼으로 자동 중지 시간 설정\n• 시간이 되면 자동으로 페이드아웃 후 중지'
                  : '• Set auto-stop timer\n• Sounds will fade out and stop when time is up',
            ),
            const SizedBox(height: 16),
            _buildSection(
              context,
              isKorean ? '언어 변경' : 'Language',
              isKorean
                  ? '• 상단의 언어 토글 버튼으로 한국어/영어 전환'
                  : '• Use language toggle button in app bar to switch between Korean/English',
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(isKorean ? '닫기' : 'Close'),
        ),
      ],
    );
  }

  Widget _buildSection(BuildContext context, String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          content,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}

