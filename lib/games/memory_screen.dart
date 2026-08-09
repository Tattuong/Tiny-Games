import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/game_visuals.dart';
import '../core/score_service.dart';
import '../providers/shop_provider.dart';
import '../widgets/game_shell.dart';

class MemoryScreen extends StatefulWidget {
  const MemoryScreen({super.key});

  @override
  State<MemoryScreen> createState() => _MemoryScreenState();
}

class _MemoryScreenState extends State<MemoryScreen> {
  static const _icons = [
    Icons.star_rounded, Icons.favorite_rounded, Icons.bolt_rounded, Icons.eco_rounded,
    Icons.wb_sunny_rounded, Icons.music_note_rounded, Icons.pets_rounded, Icons.diamond_rounded,
  ];

  late List<int> _cards;
  final _revealed = <int>{};
  int? _first;
  int _score = 0;
  int _best = 0;
  int _moves = 0;
  var _lock = false;
  var _hasHints = false;

  @override
  void initState() {
    super.initState();
    _loadBest();
    _restart();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _hasHints = context.read<ShopProvider>().hasHints);
    });
  }

  Future<void> _loadBest() async {
    final best = await ScoreService.instance.best('memory');
    if (mounted) setState(() => _best = best);
  }

  void _restart() {
    _cards = [...List.generate(8, (i) => i), ...List.generate(8, (i) => i)]..shuffle(Random());
    _revealed.clear();
    _first = null;
    _score = 0;
    _moves = 0;
    _lock = false;
    setState(() {});
  }

  Future<void> _tap(int i) async {
    if (_lock || _revealed.contains(i)) return;
    HapticFeedback.selectionClick();
    setState(() => _revealed.add(i));
    if (_first == null) {
      _first = i;
      return;
    }
    _lock = true;
    _moves++;
    final a = _first!;
    _first = null;
    if (_cards[a] != _cards[i]) {
      await Future.delayed(const Duration(milliseconds: 600));
      if (mounted) setState(() {
        _revealed.remove(a);
        _revealed.remove(i);
      });
    } else {
      _score = _revealed.length ~/ 2;
      final bonus = max(0, 20 - _moves);
      final total = _score * 10 + bonus;
      await ScoreService.instance.saveBest('memory', total);
      final best = await ScoreService.instance.best('memory');
      if (mounted) setState(() => _best = best);
      if (_revealed.length == _cards.length) {
        HapticFeedback.mediumImpact();
      }
    }
    _lock = false;
    if (mounted) setState(() {});
  }

  Future<void> _hint() async {
    final shop = context.read<ShopProvider>();
    if (!shop.hasHints || _lock) return;
    final hidden = <int>[];
    for (var i = 0; i < _cards.length; i++) {
      if (!_revealed.contains(i)) hidden.add(i);
    }
    if (hidden.length < 2) return;
    hidden.shuffle(Random());
    final a = hidden[0];
    final match = hidden.firstWhere((i) => _cards[i] == _cards[a] && i != a, orElse: () => hidden[1]);
    setState(() {
      _revealed.add(a);
      _revealed.add(match);
    });
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() {
      if (_first == null) {
        _revealed.remove(a);
        _revealed.remove(match);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final displayScore = (_score * 10 + max(0, 20 - _moves)).toInt();
    return GameShell(
      title: 'Memory',
      score: displayScore,
      best: _best,
      onRestart: _restart,
      child: Column(
        children: [
          if (_hasHints)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(onPressed: _hint, icon: const Icon(Icons.lightbulb_rounded), label: const Text('Gợi ý')),
            ),
          Expanded(
            child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemCount: 16,
        itemBuilder: (_, i) {
          final show = _revealed.contains(i);
          final icon = _icons[_cards[i]];
          return TgFlipCard(
            showFront: show,
            backColor: TgColors.accentDeep,
            frontColor: TgColors.surfaceMuted,
            onTap: () => _tap(i),
            front: Icon(icon, color: TgColors.accentDeep, size: 30),
            back: Icon(Icons.question_mark_rounded, color: Colors.white.withValues(alpha: 0.9), size: 28),
          );
        },
      ),
          ),
        ],
      ),
    );
  }
}
