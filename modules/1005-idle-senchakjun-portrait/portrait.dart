import 'package:flutter/material.dart';

import '../../data/asset_paths.dart';
import '../theme.dart';

Color? parseHexColor(String? hex) {
  if (hex == null || hex.isEmpty) return null;
  final cleaned = hex.replaceAll('#', '');
  if (cleaned.length != 6) return null;
  final val = int.tryParse('FF$cleaned', radix: 16);
  return val != null ? Color(val) : null;
}

/// 100% 알파 누끼 스프라이트 액터 (사각 배경/테두리 완전 제거 + 바닥 타원 그림자 + 스킨 아우라/착용 장식 + 피격 플래시)
class SpriteActor extends StatelessWidget {
  const SpriteActor({
    super.key,
    required this.assetPath,
    this.size = 90,
    this.showShadow = true,
    this.hitFlash = false,
    this.silhouette = false,
    this.flipX = false,
    this.auraHex,
    this.costumeBadge,
  });

  final String assetPath;
  final double size;
  final bool showShadow;
  final bool hitFlash;
  final bool silhouette;
  final bool flipX;
  final String? auraHex;
  final String? costumeBadge;

  @override
  Widget build(BuildContext context) {
    Widget img = Image.asset(
      assetPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
    );

    if (assetPath == AssetPaths.usappi) {
      img = Transform.scale(
        scale: 1.07,
        alignment: Alignment.bottomCenter,
        child: img,
      );
    }

    if (silhouette) {
      img = ColorFiltered(
        colorFilter: const ColorFilter.mode(
          Color(0xCC2D221E),
          BlendMode.srcATop,
        ),
        child: img,
      );
    } else if (hitFlash) {
      img = ColorFiltered(
        colorFilter: const ColorFilter.mode(
          Color(0xAAFFFFFF),
          BlendMode.srcATop,
        ),
        child: img,
      );
    }

    if (flipX) {
      img = Transform.flip(flipX: true, child: img);
    }

    final auraColor = silhouette ? null : parseHexColor(auraHex);
    final showWearable =
        !silhouette && costumeBadge != null && costumeBadge!.isNotEmpty && size >= 36;

    if (!showShadow && auraColor == null && !showWearable) return img;

    return SizedBox(
      width: size,
      height: size + (showShadow ? size * 0.10 : 0),
      child: Stack(
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.none,
        children: [
          if (auraColor != null)
            Positioned(
              bottom: showShadow ? size * 0.10 : size * 0.06,
              child: Container(
                width: size * 0.88,
                height: size * 0.88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      auraColor.withValues(alpha: 0.48),
                      auraColor.withValues(alpha: 0.14),
                      auraColor.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          if (showShadow)
            Container(
              width: size * 0.62,
              height: size * 0.16,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                color: Colors.black.withValues(alpha: 0.20),
              ),
            ),
          Positioned(
            bottom: showShadow ? size * 0.04 : 0,
            child: img,
          ),
          if (showWearable)
            Positioned(
              top: -size * 0.06,
              right: size * 0.14,
              child: Transform.rotate(
                angle: 0.18,
                child: Text(
                  costumeBadge!,
                  style: TextStyle(
                    fontSize: (size * 0.28).clamp(11.0, 28.0),
                    shadows: const [
                      Shadow(
                        color: Colors.black45,
                        blurRadius: 4,
                        offset: Offset(0, 1.5),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 동료 슬롯·카드·일기용 투명 누끼 초상화 (파스텔 쿠션 받침 + 스킨 아우라 + 성급/배지)
class Portrait extends StatelessWidget {
  const Portrait({
    super.key,
    required this.characterId,
    this.size = 76,
    this.label,
    this.selected = false,
    this.badgeEmoji,
    this.auraHex,
    this.locked = false,
    this.rarity,
    this.stars = 0,
    this.isLimited = false,
  });

  final String characterId;
  final double size;
  final String? label;
  final bool selected;
  final String? badgeEmoji;
  final String? auraHex;
  final bool locked;
  final String? rarity;
  final int stars;
  final bool isLimited;

  @override
  Widget build(BuildContext context) {
    final auraCol = locked ? null : parseHexColor(auraHex);
    final accent = auraCol ??
        (rarity != null
            ? AppTheme.rarityColor(rarity!)
            : (selected ? AppTheme.pink : AppTheme.amber));

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: size,
              height: size,
              padding: EdgeInsets.all(size * 0.06),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(size * 0.30),
                gradient: RadialGradient(
                  colors: [
                    Colors.white,
                    accent.withValues(alpha: locked ? 0.08 : 0.26),
                  ],
                ),
                border: Border.all(
                  color: selected
                      ? AppTheme.pink
                      : accent.withValues(alpha: locked ? 0.28 : 0.72),
                  width: selected ? 2.6 : 1.8,
                ),
                boxShadow: selected || auraCol != null
                    ? [
                        BoxShadow(
                          color: (selected ? AppTheme.pink : accent)
                              .withValues(alpha: 0.28),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : null,
              ),
              child: SpriteActor(
                assetPath: AssetPaths.character(characterId),
                size: size * 0.84,
                showShadow: false,
                silhouette: locked,
                auraHex: auraHex,
              ),
            ),
            if (isLimited)
              Positioned(
                top: -5,
                left: -4,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF4D9D), Color(0xFFFF9F1C)],
                    ),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: Colors.white, width: 1.2),
                  ),
                  child: Text(
                    '극장판',
                    style: AppFonts.nunito(
                      fontSize: 8.5,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            if (badgeEmoji != null && badgeEmoji!.isNotEmpty)
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: accent, width: 1.4),
                  ),
                  child: Text(
                    badgeEmoji!,
                    style: TextStyle(fontSize: (size * 0.19).clamp(10, 15)),
                  ),
                ),
              ),
            if (stars > 0 && !locked)
              Positioned(
                bottom: -5,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: AppTheme.ink.withValues(alpha: 0.84),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '★' * stars,
                    style: const TextStyle(
                      fontSize: 8.5,
                      color: Color(0xFFFFD447),
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
              ),
            if (locked)
              Icon(
                Icons.lock_rounded,
                color: Colors.white.withValues(alpha: 0.92),
                size: size * 0.34,
              ),
          ],
        ),
        if (label != null) ...[
          const SizedBox(height: 6),
          SizedBox(
            width: size + 12,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label!,
                maxLines: 1,
                style: AppFonts.nunito(
                  fontWeight: FontWeight.w900,
                  fontSize: 11.5,
                  color: selected ? AppTheme.pink : AppTheme.ink,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
