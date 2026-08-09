import 'dart:math';

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/game_visuals.dart';
import '../core/safe_set_state.dart';
import '../core/score_service.dart';
import '../widgets/game_shell.dart';

class DinoScreen extends StatefulWidget {
  const DinoScreen({super.key});

  @override
  State<DinoScreen> createState() => _DinoScreenState();
}

class _DinoScreenState extends State<DinoScreen> {
  late DinoGame _game;
  int _score = 0;
  int _best = 0;

  @override
  void initState() {
    super.initState();
    _game = DinoGame(
      onScore: (s) {
        ScoreService.instance.saveBest('dino', s);
        safeSetState(this, () => _score = s);
      },
      onGameOver: () async {
        await ScoreService.instance.saveBest('dino', _score);
        final best = await ScoreService.instance.best('dino');
        safeSetState(this, () => _best = best);
      },
    );
    _loadBest();
  }

  Future<void> _loadBest() async {
    final best = await ScoreService.instance.best('dino');
    if (mounted) setState(() => _best = best);
  }

  void _restart() {
    setState(() {
      _score = 0;
      _game.restart();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GameShell(
      title: 'Dino',
      score: _score,
      best: _best,
      onRestart: _restart,
      child: GestureDetector(
        onTap: _game.jump,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: GameWidget(game: _game),
        ),
      ),
    );
  }
}

class DinoGame extends FlameGame with TapCallbacks {
  DinoGame({required this.onScore, required this.onGameOver});

  final void Function(int score) onScore;
  final VoidCallback onGameOver;

  var _dinoY = 0.0;
  var _vy = 0.0;
  var _groundY = 0.0;
  var _alive = true;
  var _score = 0;
  var _speed = 220.0;
  final _obstacles = <_Obstacle>[];
  var _spawn = 0.0;
  final _rand = Random();

  @override
  Color backgroundColor() => const Color(0xFFF1F5F9);

  void restart() {
    _dinoY = 0;
    _vy = 0;
    _alive = true;
    _score = 0;
    _speed = 220;
    _obstacles.clear();
    _spawn = 0;
  }

  void jump() {
    if (!_alive) {
      restart();
      return;
    }
    if (_dinoY <= 1) {
      _vy = -420;
      HapticFeedback.selectionClick();
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (size.y == 0) return;
    _groundY = size.y - 48;

    if (_alive) {
      _vy += 980 * dt;
      _dinoY += _vy * dt;
      if (_dinoY > 0) {
        _dinoY = 0;
        _vy = 0;
      }

      _spawn += dt;
      if (_spawn > 1.4 + _rand.nextDouble()) {
        _spawn = 0;
        _obstacles.add(_Obstacle(x: size.x + 10, w: 18 + _rand.nextInt(12).toDouble(), h: 28 + _rand.nextInt(18).toDouble()));
      }

      for (final o in _obstacles) {
        o.x -= _speed * dt;
      }
      _obstacles.removeWhere((o) => o.x < -40);

      final dinoX = 56.0;
      final dinoBottom = _groundY + _dinoY;
      for (final o in _obstacles) {
        if (o.x < dinoX + 28 && o.x + o.w > dinoX + 8 && _dinoY > -8) {
          _alive = false;
          onGameOver();
          break;
        }
        if (!o.scored && o.x + o.w < dinoX) {
          o.scored = true;
          _score++;
          _speed += 4;
          onScore(_score);
        }
      }
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (size.y == 0) return;

    canvas.drawLine(Offset(0, _groundY), Offset(size.x, _groundY), GameVisuals.groundLinePaint);

    for (final o in _obstacles) {
      GameVisuals.drawFastRRect(
        canvas,
        RRect.fromRectAndRadius(Rect.fromLTWH(o.x, _groundY - o.h, o.w, o.h), const Radius.circular(4)),
        GameVisuals.obstaclePaint,
      );
    }

    final dinoX = 56.0;
    final dinoBottom = _groundY + _dinoY;
    GameVisuals.drawFastRRect(
      canvas,
      RRect.fromRectAndRadius(Rect.fromLTWH(dinoX, dinoBottom - 34, 32, 34), const Radius.circular(6)),
      GameVisuals.dinoPaint,
    );
    canvas.drawCircle(Offset(dinoX + 26, dinoBottom - 28), 4, Paint()..color = Colors.white);

    if (!_alive) {
      final tp = TextPainter(
        text: const TextSpan(text: 'Tap to retry', style: TextStyle(color: Color(0xFF44403C), fontSize: 16, fontWeight: FontWeight.w800)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset((size.x - tp.width) / 2, size.y * 0.35));
    }
  }

  @override
  void onTapDown(TapDownEvent event) => jump();
}

class _Obstacle {
  double x;
  final double w;
  final double h;
  bool scored;

  _Obstacle({required this.x, required this.w, required this.h, this.scored = false});
}
