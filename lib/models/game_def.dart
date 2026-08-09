import 'package:flutter/material.dart';

enum GameId {
  snake,
  flappy,
  game2048,
  popIt,
  memory,
  color,
  dino,
  brick,
  ticTacToe,
}

class GameDef {
  final GameId id;
  final String label;
  final String emoji;
  final IconData icon;
  final Color accent;

  const GameDef({
    required this.id,
    required this.label,
    required this.emoji,
    required this.icon,
    required this.accent,
  });

  String get storageKey => switch (id) {
        GameId.snake => 'snake',
        GameId.flappy => 'flappy',
        GameId.game2048 => '2048',
        GameId.popIt => 'pop_it',
        GameId.memory => 'memory',
        GameId.color => 'color',
        GameId.dino => 'dino',
        GameId.brick => 'brick',
        GameId.ticTacToe => 'tic_tac_toe',
      };

  static const catalog = [
    GameDef(id: GameId.snake, label: 'Snake', emoji: '🐍', icon: Icons.settings_ethernet_rounded, accent: Color(0xFF6EE7B7)),
    GameDef(id: GameId.flappy, label: 'Flappy', emoji: '🐦', icon: Icons.flight_rounded, accent: Color(0xFF93C5FD)),
    GameDef(id: GameId.game2048, label: '2048', emoji: '🔢', icon: Icons.grid_4x4_rounded, accent: Color(0xFFA5B4FC)),
    GameDef(id: GameId.popIt, label: 'Pop It', emoji: '🫧', icon: Icons.bubble_chart_rounded, accent: Color(0xFFF0ABFC)),
    GameDef(id: GameId.memory, label: 'Memory', emoji: '🧠', icon: Icons.grid_view_rounded, accent: Color(0xFFC4B5FD)),
    GameDef(id: GameId.color, label: 'Color', emoji: '🎨', icon: Icons.palette_rounded, accent: Color(0xFFFDBA74)),
    GameDef(id: GameId.dino, label: 'Dino', emoji: '🦖', icon: Icons.pets_rounded, accent: Color(0xFF94A3B8)),
    GameDef(id: GameId.brick, label: 'Brick', emoji: '🧱', icon: Icons.view_module_rounded, accent: Color(0xFFFCA5A5)),
    GameDef(id: GameId.ticTacToe, label: 'Tic Tac Toe', emoji: '⭕', icon: Icons.close_rounded, accent: Color(0xFF818CF8)),
  ];
}
