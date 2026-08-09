import 'dart:math';

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:provider/provider.dart';

import '../core/game_visuals.dart';
import '../core/safe_set_state.dart';
import '../core/score_service.dart';
import '../providers/shop_provider.dart';
import '../widgets/game_shell.dart';

class SnakeScreen extends StatefulWidget {
  const SnakeScreen({super.key});

  @override
  State<SnakeScreen> createState() => _SnakeScreenState();
}

class _SnakeScreenState extends State<SnakeScreen> {
  late SnakeGame _game;
  int _score = 0;
  int _best = 0;

  @override
  void initState() {
    super.initState();
    _game = SnakeGame(onScore: _onScore, onGameOver: _onGameOver);
    _loadBest();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _game.slowMoFactor = context.read<ShopProvider>().hasSlowMo ? 1.35 : 1.0;
  }

  Future<void> _loadBest() async {
    final best = await ScoreService.instance.best('snake');
    if (mounted) setState(() => _best = best);
  }

  void _onScore(int s) {
    ScoreService.instance.saveBest('snake', s);
    safeSetState(this, () => _score = s);
  }

  Future<void> _onGameOver() async {
    await ScoreService.instance.saveBest('snake', _score);
    final best = await ScoreService.instance.best('snake');
    safeSetState(this, () => _best = best);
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
      title: 'Snake',
      score: _score,
      best: _best,
      onRestart: _restart,
      child: Column(
        children: [
          Expanded(
            child: Container(
              decoration: GameVisuals.insetWell(radius: 14),
              child: ClipRRect(borderRadius: BorderRadius.circular(14), child: GameWidget(game: _game)),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Tg3dButton(icon: Icons.keyboard_arrow_up_rounded, onTap: () => _game.setDir(0, -1)),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Tg3dButton(icon: Icons.keyboard_arrow_left_rounded, onTap: () => _game.setDir(-1, 0)),
              const SizedBox(width: 56),
              Tg3dButton(icon: Icons.keyboard_arrow_right_rounded, onTap: () => _game.setDir(1, 0)),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Tg3dButton(icon: Icons.keyboard_arrow_down_rounded, onTap: () => _game.setDir(0, 1)),
            ],
          ),
        ],
      ),
    );
  }
}

class SnakeGame extends FlameGame with TapCallbacks, KeyboardEvents {
  SnakeGame({required this.onScore, required this.onGameOver}) : slowMoFactor = 1.0;

  final void Function(int score) onScore;
  final VoidCallback onGameOver;
  double slowMoFactor;

  static const cols = 16;
  static const rows = 20;
  final _rand = Random();
  final _snake = <Point>[Point(8, 10), Point(7, 10), Point(6, 10)];
  var _dir = Point(1, 0);
  var _nextDir = Point(1, 0);
  Point? _food;
  var _score = 0;
  var _tick = 0.0;
  var _speed = 0.12;
  var _alive = true;

  @override
  Color backgroundColor() => const Color(0xFFEEF2FF);

  void restart() {
    _snake
      ..clear()
      ..addAll([Point(8, 10), Point(7, 10), Point(6, 10)]);
    _dir = Point(1, 0);
    _nextDir = Point(1, 0);
    _score = 0;
    _alive = true;
    _speed = 0.12;
    _spawnFood();
  }

  void setDir(int dx, int dy) {
    if (!_alive) return;
    if (_dir.x + dx == 0 && _dir.y + dy == 0) return;
    _nextDir = Point(dx, dy);
  }

  @override
  Future<void> onLoad() async {
    restart();
  }

  void _spawnFood() {
    while (true) {
      final p = Point(_rand.nextInt(cols), _rand.nextInt(rows));
      if (!_snake.any((s) => s.x == p.x && s.y == p.y)) {
        _food = p;
        return;
      }
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!_alive) return;
    _tick += dt;
    if (_tick < _speed * slowMoFactor) return;
    _tick = 0;
    _dir = _nextDir;
    final head = _snake.first;
    final next = Point(head.x + _dir.x, head.y + _dir.y);
    if (next.x < 0 || next.x >= cols || next.y < 0 || next.y >= rows || _snake.any((s) => s.x == next.x && s.y == next.y)) {
      _alive = false;
      onGameOver();
      return;
    }
    _snake.insert(0, next);
    if (_food != null && next.x == _food!.x && next.y == _food!.y) {
      _score++;
      onScore(_score);
      _speed = max(0.06, _speed - 0.004);
      HapticFeedback.lightImpact();
      _spawnFood();
    } else {
      _snake.removeLast();
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final cellW = size.x / cols;
    final cellH = size.y / rows;

    if (_food != null) {
      final f = _food!;
      GameVisuals.drawFastCircle(
        canvas,
        Offset(f.x * cellW + cellW / 2, f.y * cellH + cellH / 2),
        min(cellW, cellH) * 0.3,
        GameVisuals.foodPaint,
      );
    }

    for (var i = 0; i < _snake.length; i++) {
      final s = _snake[i];
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(s.x * cellW + 2, s.y * cellH + 2, cellW - 4, cellH - 4),
        Radius.circular(min(cellW, cellH) * 0.25),
      );
      GameVisuals.drawFastRRect(canvas, rect, i == 0 ? GameVisuals.snakeHeadPaint : GameVisuals.snakeBodyPaint);
    }

    if (!_alive) {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, size.x, size.y),
        Paint()..color = Colors.black.withValues(alpha: 0.35),
      );
      final tp = TextPainter(
        text: const TextSpan(text: 'GAME OVER', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset((size.x - tp.width) / 2, (size.y - tp.height) / 2));
    }
  }

  @override
  KeyEventResult onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (keysPressed.contains(LogicalKeyboardKey.arrowUp)) setDir(0, -1);
    if (keysPressed.contains(LogicalKeyboardKey.arrowDown)) setDir(0, 1);
    if (keysPressed.contains(LogicalKeyboardKey.arrowLeft)) setDir(-1, 0);
    if (keysPressed.contains(LogicalKeyboardKey.arrowRight)) setDir(1, 0);
    return KeyEventResult.handled;
  }
}

class Point {
  final int x;
  final int y;
  Point(this.x, this.y);
}
