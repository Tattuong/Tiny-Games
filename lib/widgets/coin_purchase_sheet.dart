import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_strings.dart';
import '../core/app_theme.dart';
import '../core/iap_config_service.dart';
import '../core/iap_constants.dart';
import '../providers/shop_provider.dart';

class CoinPurchaseSheet {
  static Future<void> show(BuildContext context) async {
    final shop = context.read<ShopProvider>();
    if (shop.isBillingDisabled) return;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _CoinPurchaseSheet(),
    );
  }
}

class _CoinPurchaseSheet extends StatefulWidget {
  const _CoinPurchaseSheet();

  @override
  State<_CoinPurchaseSheet> createState() => _CoinPurchaseSheetState();
}

class _CoinPurchaseSheetState extends State<_CoinPurchaseSheet> {
  ShopProvider? _shop;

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
    if (!mounted) return;
    final shop = _shop;
    if (shop != null && !shop.isPurchasing && shop.lastMessage == 'coinsAdded') {
      shop.clearLastMessage();
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final products = shop.billing.products;

    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.88),
      decoration: const BoxDecoration(
        color: TgColors.bgElevated,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: TgColors.border, borderRadius: BorderRadius.circular(99))),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
              child: Row(
                children: [
                  Expanded(child: Text(AppStrings.t(context, 'buyCoins'), style: TgTheme.title(size: 22, color: TgColors.textPrimary))),
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded, color: TgColors.textSecondary)),
                ],
              ),
            ),
            if (shop.configStatus == IapConfigStatus.networkError || shop.configStatus == IapConfigStatus.timeout)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                child: Text(
                  shop.configStatus == IapConfigStatus.timeout ? AppStrings.t(context, 'configTimeout') : AppStrings.t(context, 'configNetworkError'),
                  style: TgTheme.label(size: 12, color: TgColors.textSecondary),
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: TgColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: TgColors.border),
                ),
                child: Row(
                  children: [
                    Icon(Icons.monetization_on_rounded, color: TgColors.accent, size: 32),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(AppStrings.t(context, 'yourCoins', {'count': shop.coins}), style: TgTheme.label(size: 16, color: TgColors.textPrimary, weight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                itemCount: products.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final p = products[i];
                  final packIndex = IapConstants.coinPackIds.indexOf(p.id);
                  final total = shop.effectiveCoinsForPackIndex(packIndex);
                  final base = IapConstants.coinPackAmounts[packIndex];
                  final bonus = total - base;
                  final isHot = packIndex == shop.weeklyHotDealPackIndex;
                  final isBest = packIndex == IapConstants.bestValuePackIndex;
                  return Material(
                    color: TgColors.card,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: shop.isPurchasing ? null : () => shop.buyCoinPack(p),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(AppStrings.t(context, 'coinPack', {'num': '${packIndex + 1}'}), style: TgTheme.label(size: 15, color: TgColors.textPrimary, weight: FontWeight.w700)),
                                      if (isHot) ...[const SizedBox(width: 6), _Badge(AppStrings.t(context, 'hotDealBadge'), TgColors.accent)],
                                      if (isBest) ...[const SizedBox(width: 6), _Badge(AppStrings.t(context, 'bestValueBadge'), TgColors.accentDeep)],
                                      if (shop.firstPurchaseBonusAvailable) ...[const SizedBox(width: 6), _Badge(AppStrings.t(context, 'firstPurchaseBadge'), const Color(0xFF34D399))],
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(AppStrings.t(context, 'coinAmountTotal', {'count': total}), style: TgTheme.label(size: 13, color: TgColors.textSecondary)),
                                  if (bonus > 0) Text(AppStrings.t(context, 'coinBonusExtra', {'bonus': bonus}), style: TgTheme.label(size: 11, color: TgColors.accent)),
                                ],
                              ),
                            ),
                            Text(p.price, style: TgTheme.score(size: 18, color: TgColors.textPrimary)),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            if (shop.isPurchasing)
              const Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator(color: TgColors.accent)),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  final Color color;
  const _Badge(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(6)),
      child: Text(text, style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w900)),
    );
  }
}
