import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_state.dart';
import '../core/brain_score.dart';
import '../services/iap_service.dart';
import '../services/tts_service.dart';
import 'screens/share_card_screen.dart';
import 'theme.dart';

const sisterAppUrl =
    'https://play.google.com/store/apps/details?id=com.jbmsoft.ddiunse';

class SeniorCard extends StatelessWidget {
  const SeniorCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.color,
    this.borderColor,
    this.radius = 22,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(
        color: borderColor ?? p.line,
        width: p.highContrast ? 2.2 : 1.3,
      ),
    );
    final content = Padding(padding: padding, child: child);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: p.highContrast
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF2B2118).withValues(alpha: 0.06),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: Material(
        color: color ?? p.surface,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: onTap == null ? content : InkWell(onTap: onTap, child: content),
      ),
    );
  }
}

class BigPrimaryButton extends StatelessWidget {
  const BigPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.backgroundColor,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final bg = backgroundColor ?? p.jade;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: onPressed == null
            ? null
            : [
                BoxShadow(
                  color: bg.withValues(alpha: 0.28),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: bg,
          minimumSize: const Size.fromHeight(62),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 24),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: Text(label, textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    );
  }
}

class DomainTag extends StatelessWidget {
  const DomainTag({
    super.key,
    required this.label,
    required this.color,
    required this.softColor,
  });

  final String label;
  final Color color;
  final Color softColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: softColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class GameArtworkThumb extends StatelessWidget {
  const GameArtworkThumb({
    super.key,
    required this.type,
    this.size = 62,
    this.radius = 16,
  });

  final BrainGameType type;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: type.softColor,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: type.color.withValues(alpha: 0.35),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: type.color.withValues(alpha: 0.14),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular((radius - 1.5).clamp(2, 32)),
        child: Image.asset(
          type.assetPath,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Container(
            color: type.softColor,
            alignment: Alignment.center,
            child: Icon(Icons.auto_awesome_rounded, color: type.color, size: size * 0.45),
          ),
        ),
      ),
    );
  }
}

class BrainAgeRingGauge extends StatelessWidget {
  const BrainAgeRingGauge({
    super.key,
    required this.brainAge,
    required this.score,
    this.size = 104,
    this.darkSurface = false,
  });

  final int brainAge;
  final int score;
  final double size;
  final bool darkSurface;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final isReadyOnly = brainAge <= 0;
    final progress = isReadyOnly ? 0.25 : (score / 100).clamp(0.15, 1.0);
    final trackColor = darkSurface
        ? Colors.white.withValues(alpha: 0.22)
        : p.soft;
    final arcColor = darkSurface ? p.gold : p.jade;
    final numColor = darkSurface ? Colors.white : p.jade;
    final capColor =
        darkSurface ? Colors.white.withValues(alpha: 0.85) : p.sub;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: arcColor.withValues(alpha: 0.14),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: progress),
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeOutCubic,
        builder: (context, t, _) => CustomPaint(
          painter: _RingGaugePainter(
            progress: t,
            trackColor: trackColor,
            arcColor: arcColor,
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: isReadyOnly
                  ? FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '오늘\n도전!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          color: numColor,
                          height: 1.15,
                        ),
                      ),
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '두뇌 나이',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: capColor,
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '$brainAge세',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: numColor,
                              height: 1.1,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingGaugePainter extends CustomPainter {
  const _RingGaugePainter({
    required this.progress,
    required this.trackColor,
    required this.arcColor,
  });

  final double progress;
  final Color trackColor;
  final Color arcColor;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.shortestSide * 0.10;
    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: size.shortestSide / 2 - stroke,
    );
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = trackColor,
    );
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = arcColor,
    );
  }

  @override
  bool shouldRepaint(covariant _RingGaugePainter old) =>
      old.progress != progress || old.arcColor != arcColor;
}

class BrainRadarChart extends StatelessWidget {
  const BrainRadarChart({super.key, required this.profile});

  final Map<BrainGameType, int> profile;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return AspectRatio(
      aspectRatio: 1.15,
      child: CustomPaint(
        painter: _BrainRadarPainter(
          profile: profile,
          gridColor: p.line,
          fillColor: p.jade.withValues(alpha: 0.22),
          strokeColor: p.jade,
          labelColor: p.ink,
          subColor: p.sub,
        ),
      ),
    );
  }
}

class _BrainRadarPainter extends CustomPainter {
  const _BrainRadarPainter({
    required this.profile,
    required this.gridColor,
    required this.fillColor,
    required this.strokeColor,
    required this.labelColor,
    required this.subColor,
  });

  final Map<BrainGameType, int> profile;
  final Color gridColor;
  final Color fillColor;
  final Color strokeColor;
  final Color labelColor;
  final Color subColor;

  @override
  void paint(Canvas canvas, Size size) {
    const types = BrainGameType.values;
    final n = types.length;
    final cx = size.width / 2;
    final cy = size.height / 2;
    final maxR = size.shortestSide * 0.34;

    // 동심 육각형 격자 (33%, 66%, 100%)
    for (final level in [0.34, 0.67, 1.0]) {
      final path = Path();
      for (var i = 0; i < n; i++) {
        final a = -math.pi / 2 + i * (2 * math.pi / n);
        final pt = Offset(cx + math.cos(a) * maxR * level, cy + math.sin(a) * maxR * level);
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      path.close();
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = gridColor,
      );
    }

    // 축 선 + 꼭짓점 라벨
    for (var i = 0; i < n; i++) {
      final type = types[i];
      final a = -math.pi / 2 + i * (2 * math.pi / n);
      final end = Offset(cx + math.cos(a) * maxR, cy + math.sin(a) * maxR);
      canvas.drawLine(
        Offset(cx, cy),
        end,
        Paint()
          ..strokeWidth = 1.0
          ..color = gridColor,
      );

      final labelR = maxR + 24;
      final lx = cx + math.cos(a) * labelR;
      final ly = cy + math.sin(a) * labelR;
      final val = profile[type] ?? 0;
      final tp = TextPainter(
        text: TextSpan(
          text: val > 0 ? '${type.domainLabel}\n$val' : type.domainLabel,
          style: TextStyle(
            fontFamily: 'Pretendard',
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: val > 0 ? labelColor : subColor,
            height: 1.15,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(lx - tp.width / 2, ly - tp.height / 2));
    }

    // 데이터 다각형
    final dataPath = Path();
    final pts = <Offset>[];
    for (var i = 0; i < n; i++) {
      final score = (profile[types[i]] ?? 0).clamp(0, 100);
      final ratio = score == 0 ? 0.14 : (score / 100.0);
      final a = -math.pi / 2 + i * (2 * math.pi / n);
      final pt = Offset(cx + math.cos(a) * maxR * ratio, cy + math.sin(a) * maxR * ratio);
      pts.add(pt);
      if (i == 0) {
        dataPath.moveTo(pt.dx, pt.dy);
      } else {
        dataPath.lineTo(pt.dx, pt.dy);
      }
    }
    dataPath.close();
    canvas.drawPath(dataPath, Paint()..color = fillColor);
    canvas.drawPath(
      dataPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = strokeColor,
    );
    for (var i = 0; i < n; i++) {
      final active = (profile[types[i]] ?? 0) > 0;
      canvas.drawCircle(
        pts[i],
        active ? 4.8 : 3.0,
        Paint()..color = active ? types[i].color : subColor.withValues(alpha: 0.45),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BrainRadarPainter old) => old.profile != profile;
}

/// 모든 게임에서 재사용하는 세련된 완료 결과 화면
class GameResultView extends StatelessWidget {
  const GameResultView({
    super.key,
    required this.headline,
    required this.detailLine,
    required this.roundScore,
    required this.onReplay,
    required this.replayLabel,
    this.extraAction,
  });

  final String headline;
  final String detailLine;
  final int roundScore;
  final VoidCallback onReplay;
  final String replayLabel;
  final Widget? extraAction;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final summary = AppState.instance.todaySummary;
    final displayAge = summary.brainAge > 0 ? summary.brainAge : 32;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SeniorCard(
            borderColor: p.gold,
            radius: 26,
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 124,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/images/result_celebration.webp',
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(color: p.goldSoft),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.08),
                              const Color(0xFF1A3A2E).withValues(alpha: 0.62),
                            ],
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: p.gold,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.2),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.workspace_premium_rounded,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    summary.badgeTitle,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
                  child: Column(
                    children: [
                      BrainAgeRingGauge(
                        brainAge: displayAge,
                        score: summary.score > 0 ? summary.score : roundScore,
                        size: 110,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        headline,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontFamily: 'GowunBatang',
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        detailLine,
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(color: p.sub),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: p.goldSoft,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: p.gold.withValues(alpha: 0.55),
                          ),
                        ),
                        child: Text(
                          summary.praise,
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                color: p.ink,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 14,
                                horizontal: 8,
                              ),
                              decoration: BoxDecoration(
                                color: p.jadeSoft,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                children: [
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      '이번 판 점수',
                                      style: TextStyle(fontSize: 14, color: p.sub),
                                    ),
                                  ),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      '$roundScore점',
                                      style: TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.w700,
                                        color: p.jade,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 14,
                                horizontal: 8,
                              ),
                              decoration: BoxDecoration(
                                color: p.crimsonSoft,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                children: [
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      '오늘 체조 달성',
                                      style: TextStyle(fontSize: 14, color: p.sub),
                                    ),
                                  ),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      '${summary.completedCount} / 6종',
                                      style: TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.w700,
                                        color: p.crimson,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (extraAction != null) ...[
            extraAction!,
            const SizedBox(height: 12),
          ],
          BigPrimaryButton(
            label: '가족 단톡방에 결과 카드 공유하기',
            icon: Icons.share_rounded,
            backgroundColor: p.crimson,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ShareCardScreen()),
              );
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onReplay,
                  icon: const Icon(Icons.refresh_rounded),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(replayLabel),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.home_rounded),
                  label: const Text('돌아가기'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const AdFreeBannerCard(compact: true),
        ],
      ),
    );
  }
}

class TtsSpeakChip extends StatelessWidget {
  const TtsSpeakChip({
    super.key,
    required this.text,
    this.label = '소리 내어 듣기',
  });

  final String text;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return ListenableBuilder(
      listenable: TtsService.instance,
      builder: (context, _) {
        final speaking = TtsService.instance.speaking;
        return OutlinedButton.icon(
          onPressed: () => TtsService.instance.toggle(text),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 48),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            backgroundColor: speaking ? p.jadeSoft : p.surface,
            side: BorderSide(color: p.jade, width: 1.5),
            foregroundColor: p.jade,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          icon: Icon(
            speaking ? Icons.stop_circle_rounded : Icons.volume_up_rounded,
            size: 22,
          ),
          label: Text(
            speaking ? '읽기 멈추기' : label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        );
      },
    );
  }
}

class AdFreeBannerCard extends StatelessWidget {
  const AdFreeBannerCard({super.key, this.compact = false});

  final bool compact;

  Future<void> _onBuyPressed(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final err = await IapService.instance.buyAdFree();
    if (err != null) {
      messenger.showSnackBar(
        SnackBar(content: Text(err, style: const TextStyle(fontSize: 16))),
      );
    }
  }

  Future<void> _onRestorePressed(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final msg = await IapService.instance.restorePurchases();
    messenger.showSnackBar(
      SnackBar(content: Text(msg, style: const TextStyle(fontSize: 16))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([AppState.instance, IapService.instance]),
      builder: (context, _) {
        final owned = AppState.instance.adsRemoved;
        final iap = IapService.instance;
        return SeniorCard(
          color: owned ? p.jadeSoft : p.goldSoft,
          borderColor: owned ? p.jade : p.gold,
          padding: EdgeInsets.all(compact ? 16 : 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: owned ? p.jade : p.gold,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      owned
                          ? Icons.verified_rounded
                          : Icons.workspace_premium_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          owned ? '광고 제거 영구 패스 적용 중' : '광고 제거 영구 패스',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          owned
                              ? '배너 광고가 사라지고 모든 힌트·고급 카드가 평생 열렸어요.'
                              : '한 번 구매로 평생 사용 · ${iap.adFreePriceLabel}',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: p.ink),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (!owned) ...[
                const SizedBox(height: 12),
                Text(
                  '• 하단 배너 광고 평생 제거\n'
                  '• 6종 게임 힌트·엿보기·이어하기 광고 없이 바로 사용\n'
                  '• 금박·꽃길 고급 결과 카드 평생 개방',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: FilledButton(
                        onPressed:
                            iap.busy ? null : () => _onBuyPressed(context),
                        style: FilledButton.styleFrom(
                          backgroundColor: p.crimson,
                          minimumSize: const Size(0, 54),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            iap.busy
                                ? '처리 중…'
                                : '${iap.adFreePriceLabel} 영구 구매',
                            style: const TextStyle(fontSize: 18),
                          ),
                        ),
                      ),
                    ),
                    if (!compact) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: OutlinedButton(
                          onPressed: iap.busy
                              ? null
                              : () => _onRestorePressed(context),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 54),
                          ),
                          child: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '구매 복원',
                              style: TextStyle(fontSize: 16),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class SisterAppCard extends StatelessWidget {
  const SisterAppCard({super.key});

  Future<void> _openStore() async {
    final uri = Uri.parse(sisterAppUrl);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return SeniorCard(
      onTap: _openStore,
      color: p.surface,
      borderColor: p.line,
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFC24335), Color(0xFF9E2C21)],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.gold, width: 1.5),
            ),
            alignment: Alignment.center,
            child: const Text(
              '運',
              style: TextStyle(
                fontFamily: 'SajuHanja',
                fontSize: 30,
                fontWeight: FontWeight.w600,
                color: Color(0xFFFBF6EC),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '자매 앱 · 오늘 띠운세',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 3),
                Text(
                  '두뇌 체조 후 우리 가족 오늘 운세도 큰글씨로 보세요',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.open_in_new_rounded, color: p.crimson, size: 24),
        ],
      ),
    );
  }
}

void showWarmSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontFamily: 'Pretendard', fontSize: 17),
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
}
