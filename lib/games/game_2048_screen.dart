import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/game_visuals.dart';
import '../core/score_service.dart';
import '../providers/shop_provider.dart';
import '../widgets/game_shell.dart';

class Game2048Screen extends StatefulWidget {
  const Game2048Screen({super.key});

  @override
  State<Game2048Screen> createState() => _Game2048ScreenState();
}

class _Game2048ScreenState extends State<Game2048Screen> {
  static const size = 4;
  late List<List<int>> _grid;
  int _score = 0;
  int _best = 0;
  bool _gameOver = false;
  bool _undoUsed = false;
  bool _hasUndo = false;
  bool _hasGoldenTiles = false;
  List<List<int>>? _undoGrid;
  int? _undoScore;
  Offset? _panStart;
  Offset? _panDelta;
  final _rand = Random();

  @override
  void initState() {
    super.initState();
    _loadBest();
    _restart();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final shop = context.read<ShopProvider>();
      setState(() {
        _hasUndo = shop.hasUndo;
        _hasGoldenTiles = shop.hasGoldenTiles;
      });
    });
  }

  Future<void> _loadBest() async {
    final best = await ScoreService.instance.best('2048');
    if (mounted) setState(() => _best = best);
  }

  void _restart() {
    setState(() {
      _grid = List.generate(size, (_) => List.filled(size, 0));
      _score = 0;
      _gameOver = false;
      _undoUsed = false;
      _undoGrid = null;
      _undoScore = null;
      _spawn();
      _spawn();
    });
  }

  void _spawn() {
    final empty = <Point>[];
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        if (_grid[r][c] == 0) empty.add(Point(r, c));
      }
    }
    if (empty.isEmpty) return;
    final p = empty[_rand.nextInt(empty.length)];
    _grid[p.x][p.y] = _rand.nextDouble() < 0.9 ? 2 : 4;
  }

  void _syncBest() {
    if (_score > _best) _best = _score;
    ScoreService.instance.saveBest('2048', _score);
  }

  void _undo() {
    final shop = context.read<ShopProvider>();
    if (!shop.hasUndo || _undoUsed || _undoGrid == null || _undoScore == null) return;
    setState(() {
      _grid = _undoGrid!.map((r) => [...r]).toList();
      _score = _undoScore!;
      _undoUsed = true;
      _gameOver = false;
    });
  }

  Future<void> _endIfNeeded() async {
    if (!_canMove()) {
      setState(() => _gameOver = true);
      _syncBest();
      final best = await ScoreService.instance.best('2048');
      if (mounted) setState(() => _best = best);
    }
  }

  bool _canMove() {
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        final v = _grid[r][c];
        if (v == 0) return true;
        if (c + 1 < size && _grid[r][c + 1] == v) return true;
        if (r + 1 < size && _grid[r + 1][c] == v) return true;
      }
    }
    return false;
  }

  void _handlePanEnd(DragEndDetails details) {
    if (_gameOver) return;

    var dx = details.velocity.pixelsPerSecond.dx;
    var dy = details.velocity.pixelsPerSecond.dy;

    if (dx.abs() < 120 && dy.abs() < 120) {
      final delta = _panDelta ?? Offset.zero;
      dx = delta.dx;
      dy = delta.dy;
    }

    _panStart = null;
    _panDelta = null;

    if (dx.abs() < 24 && dy.abs() < 24) return;

    if (dx.abs() >= dy.abs()) {
      _move(0, dx > 0 ? 1 : -1);
    } else {
      _move(dy > 0 ? 1 : -1, 0);
    }
  }

  void _move(int dr, int dc) {
    if (_gameOver) return;
    var moved = false;
    final next = List.generate(size, (_) => List.filled(size, 0));

    if (dr == 0) {
      for (var r = 0; r < size; r++) {
        final line = dc > 0
            ? [_grid[r][3], _grid[r][2], _grid[r][1], _grid[r][0]]
            : [_grid[r][0], _grid[r][1], _grid[r][2], _grid[r][3]];
        final merged = _mergeLine(line);
        for (var c = 0; c < size; c++) {
          final val = dc > 0 ? merged[3 - c] : merged[c];
          if (_grid[r][c] != val) moved = true;
          next[r][c] = val;
        }
      }
    } else {
      for (var c = 0; c < size; c++) {
        final line = dr > 0
            ? [_grid[3][c], _grid[2][c], _grid[1][c], _grid[0][c]]
            : [_grid[0][c], _grid[1][c], _grid[2][c], _grid[3][c]];
        final merged = _mergeLine(line);
        for (var r = 0; r < size; r++) {
          final val = dr > 0 ? merged[3 - r] : merged[r];
          if (_grid[r][c] != val) moved = true;
          next[r][c] = val;
        }
      }
    }

    if (!moved) return;

    HapticFeedback.lightImpact();
    _undoGrid = _grid.map((r) => [...r]).toList();
    _undoScore = _score;
    _grid = next;
    _spawn();
    _syncBest();
    setState(() {});
    _endIfNeeded();
  }

  List<int> _mergeLine(List<int> line) {
    final nums = line.where((e) => e != 0).toList();
    final out = <int>[];
    for (var i = 0; i < nums.length; i++) {
      if (i + 1 < nums.length && nums[i] == nums[i + 1]) {
        final v = nums[i] * 2;
        out.add(v);
        _score += v;
        i++;
      } else {
        out.add(nums[i]);
      }
    }
    while (out.length < size) {
      out.add(0);
    }
    return out;
  }

  (Color, Color) _tileStyle(int v, bool golden) {
    if (v == 0) return (TgColors.board.withValues(alpha: 0.45), TgColors.board);
    if (golden && v >= 64) return (TgColors.accent, Colors.white);
    if (v <= 4) return (v == 2 ? TgColors.tile2 : TgColors.tile4, TgColors.brownDark);
    if (v <= 8) return (TgColors.tile8, Colors.white);
    if (v <= 16) return (TgColors.tile16, Colors.white);
    if (v <= 32) return (TgColors.tile32, Colors.white);
    if (v <= 64) return (TgColors.tile64, Colors.white);
    if (v <= 128) return (TgColors.tile128, TgColors.brownDark);
    if (v <= 256) return (TgColors.tile256, TgColors.brownDark);
    if (v <= 512) return (TgColors.tile512, TgColors.brownDark);
    if (v <= 1024) return (TgColors.tile1024, TgColors.brownDark);
    return (TgColors.tile2048, TgColors.brownDark);
  }

  Widget _buildGrid(bool golden) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: 16,
      itemBuilder: (_, i) {
        final r = i ~/ 4;
        final c = i % 4;
        final v = _grid[r][c];
        final (bg, fg) = _tileStyle(v, golden);
        if (v == 0) {
          return Container(
            decoration: BoxDecoration(
              color: TgColors.board.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 2, offset: const Offset(0, 1), spreadRadius: -1),
              ],
            ),
          );
        }
        return TgRaisedTile(
          color: bg,
          radius: 10,
          child: Text('$v', style: TgTheme.score(size: v >= 1024 ? 18 : 22, color: fg)),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return GameShell(
      title: '2048',
      score: _score,
      best: _best,
      onRestart: _restart,
      child: Column(
        children: [
          if (_hasUndo)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _undoUsed ? null : _undo,
                icon: const Icon(Icons.undo_rounded, size: 18),
                label: Text(_undoUsed ? 'Đã dùng undo' : 'Undo'),
              ),
            ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final side = min(constraints.maxWidth, constraints.maxHeight);
                return Center(
                  child: SizedBox(
                    width: side,
                    height: side,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onPanStart: (d) {
                        _panStart = d.localPosition;
                        _panDelta = Offset.zero;
                      },
                      onPanUpdate: (d) {
                        if (_panStart != null) {
                          _panDelta = d.localPosition - _panStart!;
                        }
                      },
                      onPanEnd: _handlePanEnd,
                      child: Stack(
                        children: [
                          Container(
                            decoration: GameVisuals.insetWell(radius: 14),
                            padding: const EdgeInsets.all(8),
                            child: _buildGrid(_hasGoldenTiles),
                          ),
                          if (_gameOver)
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.45),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              alignment: Alignment.center,
                              child: Text('Hết lượt', style: TgTheme.title(size: 18, color: TgColors.textPrimary)),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class Point {
  final int x;
  final int y;
  Point(this.x, this.y);
}
