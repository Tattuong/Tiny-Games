import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/game_visuals.dart';
import '../core/score_service.dart';
import '../widgets/game_shell.dart';

class TicTacToeScreen extends StatefulWidget {
  const TicTacToeScreen({super.key});

  @override
  State<TicTacToeScreen> createState() => _TicTacToeScreenState();
}

class _TicTacToeScreenState extends State<TicTacToeScreen> {
  late List<String> _board;
  var _player = 'X';
  var _winner = '';
  var _aiBusy = false;
  int _score = 0;
  int _best = 0;

  @override
  void initState() {
    super.initState();
    _loadBest();
    _restart();
  }

  Future<void> _loadBest() async {
    final best = await ScoreService.instance.best('tic_tac_toe');
    if (mounted) setState(() => _best = best);
  }

  void _restart() {
    setState(() {
      _board = List.filled(9, '');
      _player = 'X';
      _winner = '';
      _aiBusy = false;
    });
  }

  bool get _canPlay => _winner.isEmpty && _player == 'X' && !_aiBusy;

  Future<void> _tap(int i) async {
    if (!_canPlay || _board[i].isNotEmpty) return;

    setState(() {
      _board[i] = 'X';
      _winner = _checkWinner();
    });

    if (_winner.isNotEmpty) {
      await _onPlayerWin();
      return;
    }

    if (!_board.any((cell) => cell.isEmpty)) {
      setState(() => _winner = 'draw');
      return;
    }

    setState(() {
      _player = 'O';
      _aiBusy = true;
    });

    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted || _winner.isNotEmpty) return;

    _aiMove();

    if (!mounted) return;
    setState(() {
      _aiBusy = false;
      if (_winner.isEmpty && _board.any((cell) => cell.isEmpty)) {
        _player = 'X';
      }
    });
  }

  Future<void> _onPlayerWin() async {
    _score++;
    await ScoreService.instance.saveBest('tic_tac_toe', _score);
    final best = await ScoreService.instance.best('tic_tac_toe');
    if (mounted) setState(() => _best = best);
  }

  void _aiMove() {
    final empty = <int>[];
    for (var i = 0; i < 9; i++) {
      if (_board[i].isEmpty) empty.add(i);
    }
    if (empty.isEmpty) return;

    int? pick;

    for (final i in empty) {
      _board[i] = 'O';
      if (_checkWinner() == 'O') {
        pick = i;
        break;
      }
      _board[i] = '';
    }

    if (pick == null) {
      for (final i in empty) {
        _board[i] = 'X';
        if (_checkWinner() == 'X') {
          pick = i;
          break;
        }
        _board[i] = '';
      }
    }

    pick ??= empty.contains(4) ? 4 : empty.first;

    setState(() {
      _board[pick!] = 'O';
      _winner = _checkWinner();
      if (_winner.isEmpty && !_board.any((cell) => cell.isEmpty)) {
        _winner = 'draw';
      }
    });
  }

  String _checkWinner() {
    const wins = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8],
      [0, 3, 6], [1, 4, 7], [2, 5, 8],
      [0, 4, 8], [2, 4, 6],
    ];
    for (final w in wins) {
      final a = _board[w[0]];
      if (a.isNotEmpty && a == _board[w[1]] && a == _board[w[2]]) return a;
    }
    return '';
  }

  String get _status {
    if (_winner == 'draw') return 'Hòa!';
    if (_winner == 'X') return 'Bạn thắng!';
    if (_winner == 'O') return 'Máy thắng!';
    if (_aiBusy) return 'Máy đang chơi…';
    return 'Lượt bạn (X)';
  }

  @override
  Widget build(BuildContext context) {
    return GameShell(
      title: 'Tic Tac Toe',
      score: _score,
      best: _best,
      onRestart: _restart,
      child: Column(
        children: [
          Text(_status, style: TgTheme.label(size: 15, color: TgColors.textDark, weight: FontWeight.w700)),
          const SizedBox(height: 12),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final side = constraints.maxWidth < constraints.maxHeight ? constraints.maxWidth : constraints.maxHeight;
                return Center(
                  child: SizedBox(
                    width: side,
                    height: side,
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemCount: 9,
                      itemBuilder: (_, i) {
                        final v = _board[i];
                        return TgRaisedTile(
                          color: v.isEmpty ? TgColors.surfaceMuted : (v == 'X' ? TgColors.accent.withValues(alpha: 0.2) : const Color(0xFFFBCFE8)),
                          radius: 16,
                          onTap: _canPlay && v.isEmpty ? () => _tap(i) : null,
                          child: Text(
                            v,
                            style: TgTheme.score(
                              size: 36,
                              color: v == 'X' ? TgColors.accentDeep : const Color(0xFFDB2777),
                            ),
                          ),
                        );
                      },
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
