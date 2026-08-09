import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../providers/shop_provider.dart';
import 'hub_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.88, end: 1).animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutBack));
    _anim.forward();
    _boot();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  Future<void> _boot() async {
    final started = DateTime.now();
    final shop = context.read<ShopProvider>();

    while (shop.isLoading && mounted) {
      await Future.delayed(const Duration(milliseconds: 40));
    }

    final elapsed = DateTime.now().difference(started);
    if (elapsed.inMilliseconds < 1200) {
      await Future.delayed(Duration(milliseconds: 1200 - elapsed.inMilliseconds));
    }

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (_, __, ___) => const HubScreen(),
        transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF080A0E), Color(0xFF0C0E12), Color(0xFF141820)],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fade,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SizedBox(
                  width: constraints.maxWidth,
                  height: constraints.maxHeight,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Spacer(flex: 3),
                      Center(
                        child: ScaleTransition(
                          scale: _scale,
                          alignment: Alignment.center,
                          child: const _LogoMark(),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Text(
                        'Tiny Games',
                        textAlign: TextAlign.center,
                        style: TgTheme.title(size: 32, color: TgColors.textPrimary),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '9 mini games · offline',
                        textAlign: TextAlign.center,
                        style: TgTheme.label(size: 14, color: TgColors.textMuted),
                      ),
                      const Spacer(flex: 2),
                      Center(
                        child: SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: TgColors.accent.withValues(alpha: 0.85),
                          ),
                        ),
                      ),
                      const SizedBox(height: 48),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _LogoMark extends StatelessWidget {
  const _LogoMark();

  static const _tiles = [
    ('🐍', Color(0xFF6EE7B7)),
    ('🐦', Color(0xFF93C5FD)),
    ('🔢', Color(0xFFA5B4FC)),
    ('🫧', Color(0xFFF0ABFC)),
    ('🧠', Color(0xFFC4B5FD)),
    ('🎨', Color(0xFFFDBA74)),
    ('🦖', Color(0xFF94A3B8)),
    ('🧱', Color(0xFFFCA5A5)),
    ('⭕', Color(0xFF818CF8)),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 148,
      height: 148,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(36),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            TgColors.accent.withValues(alpha: 0.25),
            TgColors.card,
            TgColors.bgElevated,
          ],
        ),
        border: Border.all(color: TgColors.border),
        boxShadow: [
          BoxShadow(color: TgColors.accent.withValues(alpha: 0.2), blurRadius: 24, offset: const Offset(0, 8)),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(3, (row) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(3, (col) {
              final i = row * 3 + col;
              final (emoji, accent) = _tiles[i];
              return _MiniTile(emoji, accent);
            }),
          );
        }),
      ),
    );
  }
}

class _MiniTile extends StatelessWidget {
  final String emoji;
  final Color accent;

  const _MiniTile(this.emoji, this.accent);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 34,
      height: 34,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: TgColors.bgElevated,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: accent.withValues(alpha: 0.35)),
        ),
        child: Center(child: Text(emoji, style: const TextStyle(fontSize: 14, height: 1))),
      ),
    );
  }
}
