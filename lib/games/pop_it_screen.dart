import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_theme.dart';
import '../core/game_visuals.dart';
import '../core/score_service.dart';
import '../widgets/game_shell.dart';

class PopItScreen extends StatefulWidget {
  const PopItScreen({super.key});

  @override
  State<PopItScreen> createState() => _PopItScreenState();
}

class _PopItScreenState extends State<PopItScreen> {
  static const rows = 5;
  static const cols = 6;
  late List<bool> _popped;
  int _score = 0;
  int _best = 0;

  @override
  void initState() {
    super.initState();
    _loadBest();
    _restart();
  }

  Future<void> _loadBest() async {
    final best = await ScoreService.instance.best('pop_it');
    if (mounted) setState(() => _best = best);
  }

  void _restart() {
    _popped = List.filled(rows * cols, false);
    _score = 0;
    setState(() {});
  }

  void _pop(int i) {
    if (_popped[i]) return;
    HapticFeedback.lightImpact();
    setState(() {
      _popped[i] = true;
      _score++;
    });
    ScoreService.instance.saveBest('pop_it', _score).then((_) async {
      final best = await ScoreService.instance.best('pop_it');
      if (mounted) setState(() => _best = best);
    });
    if (_popped.every((p) => p)) {
      Future.delayed(const Duration(milliseconds: 400), () {
        if (!mounted) return;
        setState(() {
          _popped = List.filled(rows * cols, false);
          _score = 0;
        });
      });
    }
  }

  Color _bubbleColor(int i) {
    const colors = [
      Color(0xFFF0ABFC), Color(0xFF93C5FD), Color(0xFF86EFAC),
      Color(0xFFFDE68A), Color(0xFFC4B5FD), Color(0xFFFBCFE8),
    ];
    return colors[i % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    return GameShell(
      title: 'Pop It',
      score: _score,
      best: _best,
      onRestart: _restart,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: rows * cols,
        itemBuilder: (_, i) {
          final popped = _popped[i];
          final color = _bubbleColor(i);
          return GestureDetector(
            onTap: () => _pop(i),
            child: CustomPaint(
              painter: _BubblePainter(color: color, popped: popped),
              child: const SizedBox.expand(),
            ),
          );
        },
      ),
    );
  }
}

class _BubblePainter extends CustomPainter {
  final Color color;
  final bool popped;

  _BubblePainter({required this.color, required this.popped});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2 - 2;
    if (popped) {
      canvas.drawCircle(center, radius * 0.85, Paint()..color = TgColors.surfaceMuted);
    } else {
      GameVisuals.drawFastCircle(canvas, center, radius, Paint()..color = color, lift: 1);
    }
  }

  @override
  bool shouldRepaint(covariant _BubblePainter old) => old.popped != popped || old.color != color;
}
