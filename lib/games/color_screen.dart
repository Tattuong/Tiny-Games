import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_theme.dart';
import '../core/game_visuals.dart';
import '../core/score_service.dart';
import '../widgets/game_shell.dart';

class ColorGameScreen extends StatefulWidget {
  const ColorGameScreen({super.key});

  @override
  State<ColorGameScreen> createState() => _ColorGameScreenState();
}

class _ColorGameScreenState extends State<ColorGameScreen> {
  static const _colors = [
    Color(0xFFFCA5A5),
    Color(0xFF86EFAC),
    Color(0xFF93C5FD),
    Color(0xFFFDE68A),
  ];

  final _sequence = <int>[];
  final _rand = Random();
  var _inputIndex = 0;
  var _playing = false;
  int? _lit;
  int _score = 0;
  int _best = 0;
  var _gameOver = false;

  @override
  void initState() {
    super.initState();
    _loadBest();
    _restart();
  }

  Future<void> _loadBest() async {
    final best = await ScoreService.instance.best('color');
    if (mounted) setState(() => _best = best);
  }

  void _restart() {
    _sequence.clear();
    _inputIndex = 0;
    _score = 0;
    _gameOver = false;
    _addStep();
    setState(() {});
    _playSequence();
  }

  void _addStep() {
    _sequence.add(_rand.nextInt(4));
    _inputIndex = 0;
  }

  Future<void> _playSequence() async {
    _playing = true;
    await Future.delayed(const Duration(milliseconds: 400));
    for (final i in _sequence) {
      if (!mounted) return;
      setState(() => _lit = i);
      HapticFeedback.lightImpact();
      await Future.delayed(const Duration(milliseconds: 450));
      if (!mounted) return;
      setState(() => _lit = null);
      await Future.delayed(const Duration(milliseconds: 180));
    }
    _playing = false;
    if (mounted) setState(() {});
  }

  Future<void> _tap(int i) async {
    if (_gameOver) {
      _restart();
      return;
    }
    if (_playing) return;
    setState(() => _lit = i);
    HapticFeedback.selectionClick();
    await Future.delayed(const Duration(milliseconds: 200));
    if (!mounted) return;
    setState(() => _lit = null);

    if (_sequence[_inputIndex] != i) {
      setState(() => _gameOver = true);
      await ScoreService.instance.saveBest('color', _score);
      final best = await ScoreService.instance.best('color');
      if (mounted) setState(() => _best = best);
      return;
    }
    _inputIndex++;
    if (_inputIndex >= _sequence.length) {
      _score = _sequence.length;
      ScoreService.instance.saveBest('color', _score);
      _addStep();
      setState(() {});
      _playSequence();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GameShell(
      title: 'Color',
      score: _score,
      best: _best,
      onRestart: _restart,
      child: Column(
        children: [
          if (_gameOver)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text('Sai màu! Chạm ô màu để chơi lại', style: TgTheme.label(size: 13, color: TgColors.accentDeep, weight: FontWeight.w700)),
            ),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              physics: const NeverScrollableScrollPhysics(),
              children: List.generate(4, (i) {
                final active = _lit == i;
                return GestureDetector(
                  onTap: () => _tap(i),
                  child: TgRaisedTile(
                    color: _colors[i],
                    radius: 22,
                    pressed: active,
                    child: active ? Icon(Icons.circle, color: Colors.white.withValues(alpha: 0.5), size: 48) : null,
                  ),
                );
              }),
            ),
          ),
          Text('Nhớ và lặp lại thứ tự màu', style: TgTheme.label(size: 12, color: TgColors.textMuted)),
        ],
      ),
    );
  }
}
