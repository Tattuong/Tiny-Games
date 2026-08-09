import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_strings.dart';
import '../core/app_theme.dart';
import '../core/score_service.dart';
import '../models/hub_style.dart';
import '../models/game_def.dart';
import '../providers/shop_provider.dart';
import '../screens/shop_screen.dart';
import '../games/game_2048_screen.dart';
import '../games/snake_screen.dart';
import '../games/flappy_screen.dart';
import '../games/pop_it_screen.dart';
import '../games/memory_screen.dart';
import '../games/color_screen.dart';
import '../games/dino_screen.dart';
import '../games/brick_screen.dart';
import '../games/tic_tac_toe_screen.dart';
import '../widgets/coin_purchase_sheet.dart';

class HubScreen extends StatefulWidget {
  const HubScreen({super.key});

  @override
  State<HubScreen> createState() => _HubScreenState();
}

class _HubScreenState extends State<HubScreen> {
  int _totalScore = 0;
  bool _openingGame = false;

  @override
  void initState() {
    super.initState();
    _loadTotal();
  }

  Future<void> _loadTotal() async {
    final total = await ScoreService.instance.totalBest();
    if (mounted) setState(() => _totalScore = total);
  }

  Future<void> _openGame(GameDef game) async {
    if (_openingGame) return;
    _openingGame = true;
    final shop = context.read<ShopProvider>();
    final startBest = await ScoreService.instance.best(game.storageKey);
    final sessionStart = DateTime.now();
    final screen = switch (game.id) {
      GameId.snake => const SnakeScreen(),
      GameId.flappy => const FlappyScreen(),
      GameId.game2048 => const Game2048Screen(),
      GameId.popIt => const PopItScreen(),
      GameId.memory => const MemoryScreen(),
      GameId.color => const ColorGameScreen(),
      GameId.dino => const DinoScreen(),
      GameId.brick => const BrickScreen(),
      GameId.ticTacToe => const TicTacToeScreen(),
    };
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    if (!mounted) {
      _openingGame = false;
      return;
    }
    final played = DateTime.now().difference(sessionStart);
    final newBest = await ScoreService.instance.best(game.storageKey);
    await shop.rewardForGameSession(
      scoreBonus: newBest > startBest ? 1 : 0,
      playDuration: played,
    );
    _openingGame = false;
    _loadTotal();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.select<ShopProvider, HubThemePreset>((s) => s.activeTheme);
    final skin = context.select<ShopProvider, HubSkinPreset>((s) => s.activeSkin);
    final background = context.select<ShopProvider, HubBackgroundPreset>((s) => s.activeBackground);
    final billingDisabled = context.select<ShopProvider, bool>((s) => s.isBillingDisabled);

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: background.gradient),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 12, 0),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [theme.accentLight, theme.accent]),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Center(child: Text('🎮', style: TextStyle(fontSize: 18, height: 1))),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Tiny Games', style: TgTheme.title(size: 18, color: TgColors.textPrimary)),
                          Text('9 mini games offline', style: TgTheme.label(size: 10, color: TgColors.textMuted)),
                        ],
                      ),
                    ),
                    _CoinChip(
                      accent: theme.accent,
                      billingDisabled: billingDisabled,
                    ),
                    const SizedBox(width: 4),
                    _StatChip(
                      icon: Icons.emoji_events_rounded,
                      value: '$_totalScore',
                      accent: TgColors.textSecondary,
                    ),
                    const SizedBox(width: 2),
                    _HeaderIconBtn(
                      icon: Icons.storefront_rounded,
                      accent: theme.accent,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ShopScreen())),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: _CompactUnlockBar(
                  accent: theme.accent,
                  billingDisabled: billingDisabled,
                  onShop: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ShopScreen())),
                  onBuyCoins: billingDisabled ? null : () => CoinPurchaseSheet.show(context),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                child: Row(
                  children: [
                    Text('Chọn game', style: TgTheme.label(size: 12, color: TgColors.textPrimary, weight: FontWeight.w700)),
                    const SizedBox(width: 8),
                    Expanded(child: Container(height: 1, color: TgColors.border.withValues(alpha: 0.6))),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: theme.accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text('${GameDef.catalog.length}', style: TgTheme.label(size: 10, color: theme.accent, weight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, skin.borderWidth > 0 ? 8 : 10),
                  child: GridView.builder(
                    physics: const BouncingScrollPhysics(),
                    addRepaintBoundaries: true,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.88,
                    ),
                    itemCount: GameDef.catalog.length,
                    itemBuilder: (context, i) {
                      final game = GameDef.catalog[i];
                      return _GameTile(
                        key: ValueKey(game.id),
                        game: game,
                        radius: skin.tileRadius,
                        onTap: () => _openGame(game),
                      );
                    },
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

class _CoinChip extends StatelessWidget {
  final Color accent;
  final bool billingDisabled;

  const _CoinChip({required this.accent, required this.billingDisabled});

  @override
  Widget build(BuildContext context) {
    final coins = context.select<ShopProvider, int>((s) => s.coins);
    return _StatChip(
      icon: Icons.monetization_on_rounded,
      value: '$coins',
      accent: accent,
      onTap: billingDisabled ? null : () => CoinPurchaseSheet.show(context),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String value;
  final Color accent;
  final VoidCallback? onTap;

  const _StatChip({required this.icon, required this.value, required this.accent, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: TgColors.card.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: accent.withValues(alpha: 0.25)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: accent, size: 16),
              const SizedBox(width: 4),
              Text(value, style: TgTheme.label(size: 13, color: TgColors.textPrimary, weight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderIconBtn extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;

  const _HeaderIconBtn({required this.icon, required this.accent, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: TgColors.card.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: accent.withValues(alpha: 0.25)),
          ),
          child: Icon(icon, color: accent, size: 16),
        ),
      ),
    );
  }
}

class _CompactUnlockBar extends StatelessWidget {
  final Color accent;
  final bool billingDisabled;
  final VoidCallback onShop;
  final VoidCallback? onBuyCoins;

  const _CompactUnlockBar({
    required this.accent,
    required this.billingDisabled,
    required this.onShop,
    this.onBuyCoins,
  });

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final next = shop.nextUnlockItem;
    if (next == null) return const SizedBox.shrink();

    final price = shop.priceForItem(next);
    final progress = (shop.coins / price).clamp(0.0, 1.0);
    final remaining = shop.coinsToNextUnlock;
    final name = AppStrings.t(context, next.nameKey);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onShop,
        borderRadius: BorderRadius.circular(10),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: TgColors.card.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: accent.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              Icon(next.icon, color: accent, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      remaining == 0 ? '$name · ${AppStrings.t(context, 'viewShop')}' : '$name · $remaining 🪙',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TgTheme.label(size: 10, color: TgColors.textSecondary, weight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 4,
                        backgroundColor: TgColors.bgElevated,
                        color: accent,
                      ),
                    ),
                  ],
                ),
              ),
              if (!billingDisabled && onBuyCoins != null) ...[
                const SizedBox(width: 6),
                Material(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    onTap: onBuyCoins,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Icon(Icons.add_rounded, color: accent, size: 16),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _GameTile extends StatefulWidget {
  final GameDef game;
  final double radius;
  final VoidCallback onTap;

  const _GameTile({super.key, required this.game, required this.radius, required this.onTap});

  @override
  State<_GameTile> createState() => _GameTileState();
}

class _GameTileState extends State<_GameTile> {
  var _pressed = false;

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    final top = Color.alphaBlend(game.accent.withValues(alpha: 0.32), TgColors.card);
    final bottom = TgColors.card;

    return RepaintBoundary(
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) {
          setState(() => _pressed = false);
          widget.onTap();
        },
        onTapCancel: () => setState(() => _pressed = false),
        child: Transform.scale(
          scale: _pressed ? 0.96 : 1,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [top, bottom],
              ),
              borderRadius: BorderRadius.circular(widget.radius),
              border: Border.all(color: game.accent.withValues(alpha: _pressed ? 0.45 : 0.25)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(game.emoji, style: const TextStyle(fontSize: 34, height: 1)),
                  const SizedBox(height: 6),
                  Text(
                    game.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TgTheme.label(size: 11, color: TgColors.textPrimary, weight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
