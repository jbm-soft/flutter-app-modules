import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../domain/battle/battle_controller.dart';
import '../domain/battle/battle_state.dart';

class IdleBattleGame extends FlameGame {
  IdleBattleGame({
    required this.battleController,
  });

  final BattleController battleController;

  late final RectangleComponent _playerBox;
  late final RectangleComponent _enemyBox;

  double _playerAttackTimer = 0;
  double _enemyAttackTimer = 0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    _playerBox = RectangleComponent(
      position: Vector2(80, 360),
      size: Vector2(60, 60),
      paint: Paint()..color = const Color(0xFF42A5F5),
      anchor: Anchor.center,
    );

    _enemyBox = RectangleComponent(
      position: Vector2(280, 260),
      size: Vector2(60, 60),
      paint: Paint()..color = const Color(0xFFEF5350),
      anchor: Anchor.center,
    );

    add(_playerBox);
    add(_enemyBox);
  }

  @override
  void update(double dt) {
    super.update(dt);

    _playerAttackTimer -= dt;
    _enemyAttackTimer -= dt;

    final BattleState current = battleController.debugState;

    if (_playerAttackTimer <= 0 && current.enemy.hp > 0) {
      _playerAttackTimer = current.player.attackInterval;
      _performPlayerAttack(current.player.attack);
    }

    if (_enemyAttackTimer <= 0 && current.enemy.hp > 0) {
      _enemyAttackTimer = current.enemy.attackInterval;
      _performEnemyAttack(current.enemy.attack);
    }
  }

  void _performPlayerAttack(int damage) {
    battleController.damageEnemy(damage);

    final DamageText text = DamageText(
      '-$damage',
      _enemyBox.position.clone(),
      color: const Color(0xFFFFCDD2),
    );
    add(text);
  }

  void _performEnemyAttack(int damage) {
    battleController.damagePlayer(damage);

    final DamageText text = DamageText(
      '-$damage',
      _playerBox.position.clone(),
      color: const Color(0xFFBBDEFB),
    );
    add(text);
  }
}

class DamageText extends TextComponent {
  DamageText(
    String text,
    Vector2 position, {
    required Color color,
    double lifetimeSeconds = 0.6,
  })  : _remainingLife = lifetimeSeconds,
        super(
          text: text,
          position: position,
          anchor: Anchor.center,
          priority: 10,
        ) {
    textRenderer = TextPaint(
      style: TextStyle(
        color: color,
        fontSize: 20,
        fontWeight: FontWeight.bold,
        shadows: <Shadow>[
          Shadow(
            color: Colors.black.withOpacity(0.8),
            blurRadius: 4,
            offset: const Offset(1, 1),
          ),
        ],
      ),
    );
  }

  double _remainingLife;

  @override
  void update(double dt) {
    super.update(dt);

    _remainingLife -= dt;
    position.add(Vector2(0, -40 * dt));

    if (_remainingLife <= 0) {
      removeFromParent();
    }
  }
}

