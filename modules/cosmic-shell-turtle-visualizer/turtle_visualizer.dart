import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cosmic_shell/providers/game_state_provider.dart';
import 'package:cosmic_shell/models/part_type.dart';
import 'package:cosmic_shell/models/game_state.dart';

/// 거북이 시각화 위젯 (Stack 기반 레이어드 이미지)
class TurtleVisualizer extends ConsumerWidget {
  const TurtleVisualizer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameStateProvider);
    
    // 장착된 부품들 가져오기
    final bodyPart = gameState.getEquippedPart(PartType.body.name);
    final shellPart = gameState.getEquippedPart(PartType.shell.name);
    final weaponPart = gameState.getEquippedPart(PartType.weapon.name);
    final accessoryPart = gameState.getEquippedPart(PartType.accessory.name);

    return SizedBox(
      width: 200,
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 1. Body (베이스 스킨) - 가장 아래
          _PartLayer(
            imagePath: bodyPart?.imagePath,
            fallbackColor: Colors.green,
            fallbackIcon: Icons.pets,
          ),
          
          // 2. Shell (방어구) - Body 위
          if (shellPart != null)
            _PartLayer(
              imagePath: shellPart.imagePath,
              fallbackColor: Colors.brown,
              fallbackIcon: Icons.shield,
            ),
          
          // 3. Weapon (무기) - Shell 위
          if (weaponPart != null)
            _PartLayer(
              imagePath: weaponPart.imagePath,
              fallbackColor: Colors.red,
              fallbackIcon: Icons.rocket_launch,
            ),
          
          // 4. Accessory (액세서리) - 가장 위
          if (accessoryPart != null)
            _PartLayer(
              imagePath: accessoryPart.imagePath,
              fallbackColor: Colors.purple,
              fallbackIcon: Icons.star,
            ),
        ],
      ),
    );
  }
}

/// 부품 레이어 위젯
class _PartLayer extends StatelessWidget {
  final String? imagePath;
  final Color fallbackColor;
  final IconData fallbackIcon;

  const _PartLayer({
    required this.imagePath,
    required this.fallbackColor,
    required this.fallbackIcon,
  });

  @override
  Widget build(BuildContext context) {
    // 이미지가 있으면 이미지 사용, 없으면 플레이스홀더
    if (imagePath != null && imagePath!.isNotEmpty) {
      return Image.asset(
        imagePath!,
        width: 200,
        height: 200,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return _buildPlaceholder();
        },
      );
    }
    
    return _buildPlaceholder();
  }

  Widget _buildPlaceholder() {
    return Container(
      width: 200,
      height: 200,
      decoration: BoxDecoration(
        color: fallbackColor.withOpacity(0.3),
        shape: BoxShape.circle,
        border: Border.all(
          color: fallbackColor,
          width: 2,
        ),
      ),
      child: Icon(
        fallbackIcon,
        size: 80,
        color: fallbackColor,
      ),
    );
  }
}
