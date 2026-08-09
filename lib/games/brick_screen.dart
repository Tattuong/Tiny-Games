import 'dart:math';

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/game_visuals.dart';
import '../core/score_service.dart';
import '../widgets/game_shell.dart';

class BrickScreen extends StatefulWidget {
  const BrickScreen({super.key});

  @override
  State<BrickScreen> createState() => _BrickScreenState();
}

class _BrickScreenState extends State<BrickScreen> {
  late final BrickGame _game;
  int _best = 0;

  @override
  void initState() {
    super.initState();
    _game = BrickGame(
      onScore: (s) => ScoreService.instance.saveBest('brick', s),
      onGameOver: () async {
        await ScoreService.instance.saveBest('brick', _game.score);
        final best = await ScoreService.instance.best('brick');
        if (mounted) setState(() => _best = best);
      },
    );
    _loadBest();
  }

  Future<void> _loadBest() async {
    final best = await ScoreService.instance.best('brick');
    if (mounted) setState(() => _best = best);
  }

  void _restart() {
    _game.restart();
    _loadBest();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _game.scoreListenable,
      builder: (context, _) => GameShell(
        title: 'Brick',
        score: _game.score,
        best: _best,
        onRestart: _restart,
        child: GestureDetector(
          onPanUpdate: (d) => _game.movePaddle(d.delta.dx),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: GameWidget(game: _game),
          ),
        ),
      ),
    );
  }
}

class BrickGame extends FlameGame with PanDetector, TapCallbacks {
  BrickGame({required this.onScore, required this.onGameOver});

  final void Function(int score) onScore;
  final VoidCallback onGameOver;

  var _paddleX = 0.0;
  var _ballX = 0.0;
  var _ballY = 0.0;
  var _vx = 0.0;
  var _vy = 0.0;
  var _launched = false;
  var _alive = true;
  var _score = 0;
  final scoreListenable = ValueNotifier(0);
  final _bricks = <_Brick>[];
  final _rand = Random();

  int get score => _score;

  static const _gravity = 520.0;
  static const _maxSpeed = 780.0;
  static const _minUpSpeed = 480.0;
  static const _ballR = 8.0;
  static const _paddleW = 96.0;
  static const _paddleH = 14.0;
  static const _brickTopY = 36.0;

  static const _brickColors = [
    Color(0xFFFCA5A5), Color(0xFFFDBA74), Color(0xFFFDE68A),
    Color(0xFF86EFAC), Color(0xFF93C5FD), Color(0xFFC4B5FD),
  ];

  static final _brickFillPaints = List.generate(_brickColors.length, (i) => Paint()..color = _brickColors[i]);

  @override
  Color backgroundColor() => const Color(0xFF0F172A);

  void restart({bool resetScore = true}) {
    _paddleX = size.x > 0 ? size.x / 2 : 0;
    _ballX = _paddleX;
    _ballY = size.y > 0 ? _paddleRect.top - _ballR - 2 : 0;
    _vx = 0;
    _vy = 0;
    _launched = false;
    _alive = true;
    if (resetScore) {
      _score = 0;
      scoreListenable.value = 0;
      onScore(0);
    }
    if (size.x > 0) _buildBricks();
  }

  void _clampSpeed() {
    final speed = sqrt(_vx * _vx + _vy * _vy);
    if (speed <= _maxSpeed || speed == 0) return;
    final scale = _maxSpeed / speed;
    _vx *= scale;
    _vy *= scale;
  }

  double get _paddleCenterY => size.y - 50;

  Rect get _paddleRect => Rect.fromCenter(
        center: Offset(_paddleX, _paddleCenterY),
        width: _paddleW,
        height: _paddleH,
      );

  /// Ball must fall past the paddle before the round ends.
  double get _deathLineY => _paddleRect.bottom + _ballR + 6;

  bool _hitsCircleRect(double x, double y, Rect rect) {
    final nx = x.clamp(rect.left, rect.right);
    final ny = y.clamp(rect.top, rect.bottom);
    final dx = x - nx;
    final dy = y - ny;
    return dx * dx + dy * dy <= _ballR * _ballR;
  }

  void _clampBallInBounds() {
    if (size.x <= 0 || size.y <= 0) return;
    _ballX = _ballX.clamp(_ballR, size.x - _ballR);
    if (_ballY < _ballR) {
      _ballY = _ballR;
      if (_vy < 0) _vy = -_vy * 0.85;
    }
  }

  void _bounceWalls() {
    if (_ballX < _ballR) {
      _ballX = _ballR;
      _vx = _vx.abs();
    } else if (_ballX > size.x - _ballR) {
      _ballX = size.x - _ballR;
      _vx = -_vx.abs();
    }

    if (_ballY < _ballR) {
      _ballY = _ballR;
      if (_vy < 0) _vy = -_vy * 0.85;
    }
  }

  double _upSpeedToReachBricks() {
    if (size.y <= 0) return _minUpSpeed;
    final height = (_paddleRect.top - _brickTopY).clamp(80.0, size.y);
    return sqrt(2 * _gravity * height * 1.06).clamp(_minUpSpeed, 720.0);
  }

  void _bouncePaddle() {
    final paddle = _paddleRect;
    if (_vy <= 0 || !_hitsCircleRect(_ballX, _ballY, paddle)) return;

    final hit = ((_ballX - _paddleX) / (_paddleW * 0.5)).clamp(-1.0, 1.0);
    final up = _upSpeedToReachBricks();
    _vy = -up;
    _vx = hit * (up * 0.42).clamp(160.0, 300.0);
    _ballY = paddle.top - _ballR - 1;
    _clampSpeed();
    HapticFeedback.lightImpact();
  }

  void _bounceBrick(_Brick b) {
    final rect = b.rect;
    final overlapLeft = (_ballX + _ballR) - rect.left;
    final overlapRight = rect.right - (_ballX - _ballR);
    final overlapTop = (_ballY + _ballR) - rect.top;
    final overlapBottom = rect.bottom - (_ballY - _ballR);

    if (overlapLeft < overlapRight && overlapLeft < overlapTop && overlapLeft < overlapBottom) {
      _ballX = rect.left - _ballR - 1;
      _vx = -max(180.0, _vx.abs());
    } else if (overlapRight <= overlapLeft && overlapRight < overlapTop && overlapRight < overlapBottom) {
      _ballX = rect.right + _ballR + 1;
      _vx = max(180.0, _vx.abs());
    } else if (overlapTop <= overlapBottom) {
      _ballY = rect.top - _ballR - 1;
      _vy = -max(220.0, _vy.abs());
    } else {
      _ballY = rect.bottom + _ballR + 1;
      _vy = max(220.0, _vy.abs());
    }

    b.alive = false;
    _score += 10;
    scoreListenable.value = _score;
    onScore(_score);
    _clampSpeed();
    _clampBallInBounds();
    HapticFeedback.selectionClick();
  }

  void _stepPhysics(double dt) {
    _vy += _gravity * dt;
    _ballX += _vx * dt;
    _ballY += _vy * dt;

    _bounceWalls();

    for (final b in _bricks) {
      if (!b.alive) continue;
      if (_hitsCircleRect(_ballX, _ballY, b.rect)) {
        _bounceBrick(b);
        break;
      }
    }

    _bouncePaddle();
    _clampBallInBounds();
  }

  void _buildBricks() {
    _bricks.clear();
    const cols = 7;
    const rows = 5;
    final bw = (size.x - 32) / cols;
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        _bricks.add(_Brick(
          rect: Rect.fromLTWH(16 + c * bw, 40 + r * 22, bw - 4, 18),
          color: _brickColors[r % _brickColors.length],
          alive: true,
        ));
      }
    }
  }

  void movePaddle(double dx) {
    if (size.x == 0) return;
    _paddleX = (_paddleX + dx).clamp(40.0, size.x - 40);
  }

  void _triggerGameOver() {
    if (!_alive) return;
    _alive = false;
    _launched = false;
    _vx = 0;
    _vy = 0;
    _ballX = _paddleX;
    _ballY = _paddleRect.top - _ballR - 2;
    onGameOver();
  }

  void launch() {
    if (!_alive) {
      restart();
      return;
    }
    if (_launched) return;
    _launched = true;
    final up = _upSpeedToReachBricks();
    _vx = 150 * (_rand.nextBool() ? 1 : -1);
    _vy = -up;
    _clampSpeed();
  }

  @override
  void onTapDown(TapDownEvent event) => launch();

  @override
  Future<void> onLoad() async {
    await super.onLoad();
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (size.x <= 0) return;
    if (_bricks.isEmpty) _buildBricks();
    _paddleX = _paddleX.clamp(40.0, size.x - 40);
    if (!_launched && _alive) {
      _ballX = _paddleX;
      _ballY = _paddleRect.top - _ballR - 2;
    } else if (_launched && _alive) {
      _ballX = _ballX.clamp(_ballR, size.x - _ballR);
      // Layout shrink must not instantly end a live round.
      if (_ballY > _deathLineY) {
        _ballY = _paddleRect.top - _ballR - 2;
        _vy = -_upSpeedToReachBricks();
      }
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!_alive || size.x == 0) return;

    if (!_launched) {
      _ballX = _paddleX;
      _ballY = _paddleRect.top - _ballR - 2;
      return;
    }

    final stepCount = max(1, (_vy.abs() * dt / (_ballR * 0.75)).ceil().clamp(1, 6));
    final subDt = dt / stepCount;
    for (var i = 0; i < stepCount; i++) {
      _stepPhysics(subDt);
      if (!_alive) return;
    }

    if (_ballY > _deathLineY) {
      _triggerGameOver();
      return;
    }

    if (_bricks.every((b) => !b.alive)) {
      _buildBricks();
      _launched = false;
      _vx = 0;
      _vy = 0;
      _ballX = _paddleX;
      _ballY = _paddleRect.top - _ballR - 2;
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (size.x == 0) return;

    for (final b in _bricks) {
      if (!b.alive) continue;
      final paint = _brickFillPaints[_brickColors.indexOf(b.color).clamp(0, _brickColors.length - 1)];
      GameVisuals.drawFastRRect(canvas, RRect.fromRectAndRadius(b.rect, const Radius.circular(4)), paint, lift: 1);
    }

    final paddleRect = RRect.fromRectAndRadius(_paddleRect, const Radius.circular(7));
    GameVisuals.drawFastRRect(canvas, paddleRect, GameVisuals.paddlePaint);

    GameVisuals.drawFastCircle(canvas, Offset(_ballX, _ballY), _ballR, GameVisuals.ballPaint, lift: 1);

    if (!_launched && _alive) {
      final tp = TextPainter(
        text: const TextSpan(text: 'Tap to launch', style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset((size.x - tp.width) / 2, size.y * 0.55));
    }
    if (!_alive) {
      final tp = TextPainter(
        text: const TextSpan(text: 'Tap to retry', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset((size.x - tp.width) / 2, size.y * 0.45));
    }
  }
}

class _Brick {
  Rect rect;
  Color color;
  bool alive;

  _Brick({required this.rect, required this.color, required this.alive});
}
