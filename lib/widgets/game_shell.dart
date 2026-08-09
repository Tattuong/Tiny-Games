import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/game_visuals.dart';
import '../models/hub_style.dart';
import '../providers/shop_provider.dart';

class GameShell extends StatelessWidget {
  final String title;
  final int score;
  final int best;
  final Widget child;
  final VoidCallback onRestart;
  final bool showScores;

  const GameShell({
    super.key,
    required this.title,
    required this.score,
    required this.best,
    required this.child,
    required this.onRestart,
    this.showScores = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.select<ShopProvider, HubThemePreset>((s) => s.activeTheme);
    final skin = context.select<ShopProvider, HubSkinPreset>((s) => s.activeSkin);

    return Scaffold(
      backgroundColor: TgColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: TgColors.textSecondary, size: 18),
                    style: IconButton.styleFrom(
                      backgroundColor: TgColors.card,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: TgTheme.title(size: 18, color: TgColors.textPrimary),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: TgColors.surface,
                    borderRadius: BorderRadius.circular(skin.cardRadius + 2),
                    border: Border.all(
                      color: skin.borderWidth > 0 ? (skin.borderColor ?? theme.accent) : TgColors.borderLight,
                      width: skin.borderWidth > 0 ? skin.borderWidth : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      if (showScores) ...[
                        const SizedBox(height: 14),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(
                            children: [
                              _ScoreBox(label: 'BEST', value: best, highlight: false),
                              const Spacer(),
                              _ScoreBox(label: 'SCORE', value: score, highlight: true, accent: theme.accent),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                      ] else
                        const SizedBox(height: 10),
                      Expanded(
                        child: RepaintBoundary(
                          child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: child),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
                        child: _RestartButton(accent: theme.accent, onRestart: onRestart),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScoreBox extends StatelessWidget {
  final String label;
  final int value;
  final bool highlight;
  final Color accent;

  const _ScoreBox({
    required this.label,
    required this.value,
    this.highlight = false,
    this.accent = TgColors.accent,
  });

  @override
  Widget build(BuildContext context) {
    final base = highlight ? Color.alphaBlend(accent.withValues(alpha: 0.12), TgColors.surfaceMuted) : TgColors.surfaceMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: GameVisuals.raisedBox(color: base, radius: 12, lite: true, border: highlight ? Border.all(color: accent.withValues(alpha: 0.3)) : null),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TgTheme.label(size: 10, color: TgColors.textDarkMuted, weight: FontWeight.w700)),
          Text('$value', style: TgTheme.score(size: 22, color: highlight ? accent : TgColors.textDark)),
        ],
      ),
    );
  }
}

class _RestartButton extends StatefulWidget {
  final Color accent;
  final VoidCallback onRestart;

  const _RestartButton({required this.accent, required this.onRestart});

  @override
  State<_RestartButton> createState() => _RestartButtonState();
}

class _RestartButtonState extends State<_RestartButton> {
  var _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onRestart();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: Container(
        width: double.infinity,
        height: 48,
        decoration: GameVisuals.raisedBox(color: widget.accent, radius: 14, pressed: _pressed, lite: true),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.refresh_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text('CHƠI LẠI', style: TgTheme.label(size: 14, color: Colors.white, weight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}
