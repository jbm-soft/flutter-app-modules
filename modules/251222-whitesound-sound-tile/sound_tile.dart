import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/sound_item.dart';
import '../providers/sound_provider.dart';
import '../providers/locale_provider.dart';
import '../theme/app_theme.dart';

/// 개별 사운드 타일 위젯 (Glassmorphism 스타일)
class SoundTile extends ConsumerStatefulWidget {
  final SoundItem sound;

  const SoundTile({
    super.key,
    required this.sound,
  });

  @override
  ConsumerState<SoundTile> createState() => _SoundTileState();
}

class _SoundTileState extends ConsumerState<SoundTile> {
  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final sounds = ref.watch(soundNotifierProvider);
    final sound = sounds.firstWhere((s) => s.id == widget.sound.id);
    final isPlaying = sound.isPlaying;

    return GestureDetector(
      onTap: () {
        ref.read(soundNotifierProvider.notifier).toggleSound(sound.id);
      },
      onLongPress: () {
        _showVolumeDialog(context, sound, locale);
      },
      child: Container(
        decoration: AppTheme.glassmorphismContainer(isActive: isPlaying),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              sound.icon,
              size: 40,
              color: isPlaying
                  ? AppTheme.skyBlue
                  : AppTheme.white.withOpacity(0.8),
            ),
            const SizedBox(height: 8),
            Text(
              sound.getName(locale),
              style: AppTheme.bodyTextStyle.copyWith(
                fontSize: 12,
                fontWeight: isPlaying ? FontWeight.bold : FontWeight.normal,
                color: isPlaying
                    ? AppTheme.skyBlue
                    : AppTheme.white.withOpacity(0.9),
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  void _showVolumeDialog(BuildContext context, SoundItem sound, Locale locale) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Consumer(
        builder: (context, ref, child) {
          final sounds = ref.watch(soundNotifierProvider);
          final currentSound = sounds.firstWhere((s) => s.id == sound.id);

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
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  currentSound.getName(locale),
                  style: AppTheme.titleTextStyle.copyWith(fontSize: 20),
                ),
                const SizedBox(height: 24),
                Text(
                  locale.languageCode == 'ko' ? '볼륨 조절' : 'Volume',
                  style: AppTheme.bodyTextStyle,
                ),
                const SizedBox(height: 16),
                Slider(
                  value: currentSound.volume,
                  onChanged: (value) {
                    ref
                        .read(soundNotifierProvider.notifier)
                        .updateSoundVolume(currentSound.id, value);
                  },
                  min: 0.0,
                  max: 1.0,
                ),
                const SizedBox(height: 8),
                Text(
                  '${(currentSound.volume * 100).toInt()}%',
                  style: AppTheme.secondaryTextStyle,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
