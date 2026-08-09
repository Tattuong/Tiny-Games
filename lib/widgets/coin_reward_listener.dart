import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_strings.dart';
import '../core/app_theme.dart';
import '../providers/shop_provider.dart';

class CoinRewardListener extends StatefulWidget {
  final Widget child;
  const CoinRewardListener({super.key, required this.child});

  @override
  State<CoinRewardListener> createState() => _CoinRewardListenerState();
}

class _CoinRewardListenerState extends State<CoinRewardListener> {
  ShopProvider? _shop;
  int? _lastShownEventId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final shop = context.read<ShopProvider>();
    if (_shop != shop) {
      _shop?.removeListener(_onShopChanged);
      _shop = shop..addListener(_onShopChanged);
    }
  }

  @override
  void dispose() {
    _shop?.removeListener(_onShopChanged);
    super.dispose();
  }

  void _onShopChanged() {
    final event = _shop?.lastCoinEvent;
    if (event == null) return;
    if (event.id == _lastShownEventId) return;

    _lastShownEventId = event.id;
    _shop!.clearCoinEvent();

    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.monetization_on_rounded, color: TgColors.accent, size: 18),
              const SizedBox(width: 8),
              Text('+${event.amount} ${AppStrings.t(context, 'coins')}', style: TgTheme.label(size: 14, color: TgColors.textPrimary, weight: FontWeight.w600)),
            ],
          ),
          backgroundColor: TgColors.card,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: TgColors.border)),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
