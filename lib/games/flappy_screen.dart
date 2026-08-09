import 'dart:math';

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/game_visuals.dart';
import '../core/safe_set_state.dart';
import '../core/score_service.dart';
import '../widgets/game_shell.dart';

class FlappyScreen extends StatefulWidget {
  const FlappyScreen({super.key});

  @override
  State<FlappyScreen> createState() => _FlappyScreenState();
}

class _FlappyScreenState extends State<FlappyScreen> {
  late FlappyGame _game;
  int _score = 0;
  int _best = 0;

  @override
  void initState() {
    super.initState();
    _game = FlappyGame(
      onScore: (s) {
        ScoreService.instance.saveBest('flappy', s);
        safeSetState(this, () => _score = s);
      },
      onGameOver: () async {
        await ScoreService.instance.saveBest('flappy', _score);
        final best = await ScoreService.instance.best('flappy');
        safeSetState(this, () => _best = best);
      },
    );
    _loadBest();
  }

  Future<void> _loadBest() async {
    final best = await ScoreService.instance.best('flappy');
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
      title: 'Flappy',
      score: _score,
      best: _best,
      onRestart: _restart,
      child: GestureDetector(
        onTap: _game.flap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: GameWidget(game: _game),
        ),
      ),
    );
  }
}

class FlappyGame extends FlameGame with TapCallbacks {
  FlappyGame({required this.onScore, required this.onGameOver});

  final void Function(int score) onScore;
  final VoidCallback onGameOver;

  var _birdY = 0.0;
  var _velocity = 0.0;
  final _pipes = <_Pipe>[];
  var _score = 0;
  var _alive = true;
  var _spawnTimer = 0.0;
  final _rand = Random();

  @override
  Color backgroundColor() => const Color(0xFFDBEAFE);

  void restart() {
    _birdY = size.y * 0.4;
    _velocity = 0;
    _pipes.clear();
    _score = 0;
    _alive = true;
    _spawnTimer = 0;
  }

  void flap() {
    if (!_alive) {
      restart();
      return;
    }
    _velocity = -280;
    HapticFeedback.selectionClick();
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!_alive || size.y == 0) return;

    _velocity += 900 * dt;
    _birdY += _velocity * dt;

    _spawnTimer += dt;
    if (_spawnTimer > 1.8) {
      _spawnTimer = 0;
      final gap = 120.0;
      final topH = 80 + _rand.nextDouble() * (size.y - gap - 160);
      _pipes.add(_Pipe(x: size.x + 20, topHeight: topH, gap: gap, width: 52, passed: false));
    }

    for (final p in _pipes) {
      p.x -= 160 * dt;
    }
    _pipes.removeWhere((p) => p.x + p.width < -10);

    final birdX = size.x * 0.28;
    final birdR = 16.0;
    if (_birdY < birdR || _birdY > size.y - birdR) {
      _die();
      return;
    }

    for (final p in _pipes) {
      final hitX = birdX + birdR > p.x && birdX - birdR < p.x + p.width;
      final inGap = _birdY > p.topHeight && _birdY < p.topHeight + p.gap;
      if (hitX && !inGap) {
        _die();
        return;
      }
      if (!p.passed && p.x + p.width < birdX - birdR) {
        p.passed = true;
        _score++;
        onScore(_score);
      }
    }
  }

  void _die() {
    _alive = false;
    onGameOver();
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (size.y == 0) return;

    final groundY = size.y - 40;
    canvas.drawRect(Rect.fromLTWH(0, groundY, size.x, 40), GameVisuals.groundPaint);
    canvas.drawLine(Offset(0, groundY), Offset(size.x, groundY), GameVisuals.groundLinePaint);

    for (final p in _pipes) {
      GameVisuals.drawFastRRect(
        canvas,
        RRect.fromRectAndRadius(Rect.fromLTWH(p.x, 0, p.width, p.topHeight), const Radius.circular(8)),
        GameVisuals.pipePaint,
      );
      final bottomY = p.topHeight + p.gap;
      GameVisuals.drawFastRRect(
        canvas,
        RRect.fromRectAndRadius(Rect.fromLTWH(p.x, bottomY, p.width, size.y - bottomY - 40), const Radius.circular(8)),
        GameVisuals.pipePaint,
      );
    }

    final birdX = size.x * 0.28;
    GameVisuals.drawFastCircle(canvas, Offset(birdX, _birdY), 16, GameVisuals.birdPaint);
    canvas.drawCircle(Offset(birdX + 8, _birdY - 4), 3, Paint()..color = const Color(0xFF1E293B));

    if (!_alive) {
      final tp = TextPainter(
        text: const TextSpan(text: 'Tap to retry', style: TextStyle(color: Color(0xFF334155), fontSize: 16, fontWeight: FontWeight.w700)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset((size.x - tp.width) / 2, size.y * 0.5));
    }
  }
}

class _Pipe {
  double x;
  final double topHeight;
  final double gap;
  final double width;
  bool passed;

  _Pipe({required this.x, required this.topHeight, required this.gap, required this.width, required this.passed});
}
