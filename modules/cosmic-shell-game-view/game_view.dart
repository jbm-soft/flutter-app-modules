import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cosmic_shell/widgets/turtle_visualizer.dart';

/// 게임 뷰 (거북이 이동 및 전투 영역)
class GameView extends ConsumerWidget {
  const GameView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.blue.shade300,
            Colors.blue.shade100,
          ],
        ),
      ),
      child: Stack(
        children: [
          // 배경 (스크롤 가능)
          // TODO: 스크롤 배경 구현
          
          // 거북이 시각화
          Center(
            child: TurtleVisualizer(),
          ),
          
          // 적 (향후 구현)
          // TODO: 적 생성 및 렌더링
          
          // 데미지 숫자 (향후 구현)
          // TODO: 데미지 숫자 애니메이션
        ],
      ),
    );
  }
}
