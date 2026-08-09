import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_strings.dart';
import '../core/app_theme.dart';
import '../core/iap_constants.dart';
import '../models/shop_coin_event.dart';
import '../models/shop_item.dart';
import '../providers/shop_provider.dart';
import '../widgets/app_toast.dart';
import '../widgets/coin_purchase_sheet.dart';

enum ShopTab { all, premium, themes, backgrounds, skins, features }

class ShopScreen extends StatefulWidget {
  final ShopTab? initialTab;
  const ShopScreen({super.key, this.initialTab});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  late ShopTab _tab;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab ?? ShopTab.all;
  }

  List<ShopItem> get _items => switch (_tab) {
        ShopTab.premium => ShopCatalog.items.where((i) => i.category == ShopItemCategory.premium).toList(),
        ShopTab.themes => ShopCatalog.items.where((i) => i.category == ShopItemCategory.themes).toList(),
        ShopTab.backgrounds => ShopCatalog.items.where((i) => i.category == ShopItemCategory.backgrounds).toList(),
        ShopTab.skins => ShopCatalog.items.where((i) => i.category == ShopItemCategory.skins).toList(),
        ShopTab.features => ShopCatalog.items.where((i) => i.category == ShopItemCategory.features).toList(),
        ShopTab.all => ShopCatalog.items,
      };

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final theme = shop.activeTheme;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: shop.activeBackground.gradient),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 12, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: TgColors.textSecondary, size: 18),
                      visualDensity: VisualDensity.compact,
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(AppStrings.t(context, 'shop'), textAlign: TextAlign.center, style: TgTheme.title(size: 20, color: TgColors.textPrimary)),
                          Text(AppStrings.t(context, 'shopTagline'), style: TgTheme.label(size: 10, color: TgColors.textMuted)),
                        ],
                      ),
                    ),
                    _CoinChip(coins: shop.coins, accent: theme.accent, onTap: shop.isBillingDisabled ? null : () => CoinPurchaseSheet.show(context)),
                  ],
                ),
              ),
              if (shop.isBillingDisabled)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(color: TgColors.card, borderRadius: BorderRadius.circular(10), border: Border.all(color: TgColors.border)),
                    child: Row(children: [
                      Icon(Icons.info_outline_rounded, color: theme.accent, size: 16),
                      const SizedBox(width: 8),
                      Expanded(child: Text(AppStrings.t(context, 'billingDisabled'), style: TgTheme.label(size: 10, color: TgColors.textSecondary))),
                    ]),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
                child: SizedBox(
                  height: 32,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: ShopTab.values.map((t) {
                      final label = switch (t) {
                        ShopTab.all => AppStrings.t(context, 'shopMenuAll'),
                        ShopTab.premium => AppStrings.t(context, 'shopMenuPremium'),
                        ShopTab.themes => AppStrings.t(context, 'shopMenuThemes'),
                        ShopTab.backgrounds => AppStrings.t(context, 'shopMenuBackgrounds'),
                        ShopTab.skins => AppStrings.t(context, 'shopMenuSkins'),
                        ShopTab.features => AppStrings.t(context, 'shopMenuFeatures'),
                      };
                      final selected = _tab == t;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: FilterChip(
                          label: Text(label),
                          selected: selected,
                          onSelected: (_) => setState(() => _tab = t),
                          selectedColor: theme.accent.withValues(alpha: 0.18),
                          backgroundColor: TgColors.card,
                          checkmarkColor: theme.accent,
                          visualDensity: VisualDensity.compact,
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          labelStyle: TgTheme.label(size: 11, color: selected ? theme.accent : TgColors.textSecondary),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    const SliverToBoxAdapter(child: _CompactShopPromos()),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                      sliver: SliverList.separated(
                        itemCount: _items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, i) => _ShopItemTile(item: _items[i]),
                      ),
                    ),
                    if (!shop.isBillingDisabled)
                      SliverToBoxAdapter(
                        child: TextButton.icon(
                          onPressed: shop.restorePurchases,
                          icon: const Icon(Icons.restore_rounded, color: TgColors.textMuted, size: 16),
                          label: Text(AppStrings.t(context, 'restorePurchases'), style: TgTheme.label(size: 11, color: TgColors.textMuted)),
                        ),
                      ),
                  ],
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
  final int coins;
  final Color accent;
  final VoidCallback? onTap;
  const _CoinChip({required this.coins, required this.accent, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: TgColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: TgColors.border),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.monetization_on_rounded, color: accent, size: 18),
          const SizedBox(width: 4),
          Text('$coins', style: TgTheme.label(size: 14, color: TgColors.textPrimary, weight: FontWeight.w700)),
        ]),
      ),
    );
  }
}

class _CompactShopPromos extends StatelessWidget {
  const _CompactShopPromos();

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final deal = shop.dailyDealItem;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      child: Column(
        children: [
          if (deal != null)
            Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [TgColors.accentDeep.withValues(alpha: 0.28), TgColors.card]),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: TgColors.accent.withValues(alpha: 0.25)),
              ),
              child: Row(
                children: [
                  Icon(deal.icon, color: TgColors.accent, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${AppStrings.t(context, 'dailyDealTitle')} · ${AppStrings.t(context, deal.nameKey)} · ${shop.priceForItem(deal)} 🪙',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TgTheme.label(size: 11, color: TgColors.textPrimary, weight: FontWeight.w700),
                    ),
                  ),
                  Text(
                    '-${IapConstants.dailyDealDiscountPercent}%',
                    style: TgTheme.label(size: 10, color: TgColors.accent, weight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          SizedBox(
            height: 54,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _CompactEarnChip(
                  icon: Icons.calendar_today_rounded,
                  label: AppStrings.t(context, 'dailyReward'),
                  doneFuture: shop.hasClaimedDailyToday(),
                  onTap: () async {
                    final ok = await shop.claimDailyReward();
                    if (context.mounted && ok) AppToast.show(context, AppStrings.t(context, 'dailyRewardClaimed'));
                  },
                ),
                _CompactEarnChip(
                  icon: Icons.casino_rounded,
                  label: AppStrings.t(context, 'spinWheel'),
                  doneFuture: shop.hasSpunToday(),
                  onTap: () async {
                    final prize = await shop.spinDailyWheel();
                    if (context.mounted && prize > 0) AppToast.show(context, '+$prize ${AppStrings.t(context, 'coins')}');
                  },
                ),
                if (!shop.isBillingDisabled)
                  _CompactEarnChip(
                    icon: Icons.shopping_cart_rounded,
                    label: AppStrings.t(context, 'buyCoins'),
                    onTap: () => CoinPurchaseSheet.show(context),
                  ),
                if (!shop.isBillingDisabled)
                  FutureBuilder<bool>(
                    future: shop.hasSpunToday(),
                    builder: (context, snap) {
                      if (snap.data != true) return const SizedBox.shrink();
                      return _CompactEarnChip(
                        icon: Icons.refresh_rounded,
                        label: '${IapConstants.extraSpinCost}🪙',
                        onTap: () async {
                          final prize = await shop.spinDailyWheel(useCoins: true);
                          if (!context.mounted) return;
                          if (prize == -1) {
                            AppToast.show(context, AppStrings.t(context, 'insufficientCoins'));
                            CoinPurchaseSheet.show(context);
                          } else if (prize > 0) {
                            AppToast.show(context, '+$prize ${AppStrings.t(context, 'coins')}');
                          }
                        },
                      );
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactEarnChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Future<bool>? doneFuture;

  const _CompactEarnChip({
    required this.icon,
    required this.label,
    required this.onTap,
    this.doneFuture,
  });

  @override
  Widget build(BuildContext context) {
    if (doneFuture == null) {
      return _chip(context, false);
    }
    return FutureBuilder<bool>(
      future: doneFuture,
      builder: (context, snap) => _chip(context, snap.data == true),
    );
  }

  Widget _chip(BuildContext context, bool done) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Material(
        color: TgColors.card,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: done ? null : onTap,
          child: Opacity(
            opacity: done ? 0.45 : 1,
            child: Container(
              width: 72,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: TgColors.border),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: TgColors.accent, size: 16),
                  const SizedBox(height: 2),
                  Text(
                    done ? AppStrings.t(context, 'claimed') : label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TgTheme.label(size: 9, color: TgColors.textSecondary, weight: FontWeight.w600),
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

class _ShopItemTile extends StatelessWidget {
  final ShopItem item;
  const _ShopItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final owned = shop.ownsItem(item.id);
    final price = shop.priceForItem(item);
    final onDeal = shop.isDailyDeal(item.id);
    final activeEquipped = owned &&
        (item.type == ShopItemType.theme || item.type == ShopItemType.background || item.type == ShopItemType.skin) &&
        ((item.type == ShopItemType.theme && shop.activeTheme.id == item.id) ||
            (item.type == ShopItemType.background && shop.activeBackground.id == item.id) ||
            (item.type == ShopItemType.skin && shop.activeSkin.id == item.id));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: TgColors.card,
        borderRadius: BorderRadius.circular(16),
        border: activeEquipped ? Border.all(color: shop.activeTheme.accent, width: 2) : Border.all(color: TgColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: shop.activeTheme.accent.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
            child: Icon(item.icon, color: shop.activeTheme.accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(AppStrings.t(context, item.nameKey), style: TgTheme.label(size: 14, color: TgColors.textPrimary, weight: FontWeight.w700)),
              Text(AppStrings.t(context, item.descKey), style: TgTheme.label(size: 11, color: TgColors.textMuted)),
              if (onDeal && !owned)
                Text(AppStrings.t(context, 'dailyDealTitle'), style: TgTheme.label(size: 10, color: TgColors.accent, weight: FontWeight.w800)),
            ]),
          ),
          if (owned && item.type == ShopItemType.removeAds)
            Text(AppStrings.t(context, 'owned'), style: TgTheme.label(size: 12, color: TgColors.accent, weight: FontWeight.w700))
          else if (owned && (item.type == ShopItemType.theme || item.type == ShopItemType.background || item.type == ShopItemType.skin))
            _ActionBtn(
              label: activeEquipped ? AppStrings.t(context, 'equipped') : AppStrings.t(context, 'equip'),
              onTap: activeEquipped
                  ? null
                  : () {
                      if (item.type == ShopItemType.theme) shop.selectTheme(item.id);
                      if (item.type == ShopItemType.background) shop.selectBackground(item.id);
                      if (item.type == ShopItemType.skin) shop.selectSkin(item.id);
                    },
              secondary: activeEquipped
                  ? _ActionBtn(label: AppStrings.t(context, 'useDefault'), onTap: () {
                      if (item.type == ShopItemType.theme) shop.resetThemeToDefault();
                      if (item.type == ShopItemType.background) shop.resetBackgroundToDefault();
                      if (item.type == ShopItemType.skin) shop.resetSkinToDefault();
                    })
                  : null,
            )
          else if (owned)
            Text(AppStrings.t(context, 'owned'), style: TgTheme.label(size: 12, color: const Color(0xFF34D399), weight: FontWeight.w700))
          else
            _ActionBtn(
              label: item.id == 'remove_ads' && shop.isBillingAvailable
                  ? shop.billing.removeAdsProduct?.price ?? '$price 🪙'
                  : onDeal
                      ? '$price 🪙 (${item.price})'
                      : '$price 🪙',
              onTap: () => _buy(context, shop, item),
            ),
        ],
      ),
    );
  }

  void _buy(BuildContext context, ShopProvider shop, ShopItem item) {
    if (item.id == 'remove_ads' && shop.isBillingAvailable) {
      shop.buyRemoveAdsViaBilling();
      return;
    }
    final result = shop.buyWithCoins(item.id);
    switch (result) {
      case ShopPurchaseResult.success:
        AppToast.show(context, AppStrings.t(context, 'purchaseSuccess'));
      case ShopPurchaseResult.insufficientCoins:
        AppToast.show(context, AppStrings.t(context, 'insufficientCoins'));
        if (!shop.isBillingDisabled) CoinPurchaseSheet.show(context);
      case ShopPurchaseResult.alreadyOwned:
        AppToast.show(context, AppStrings.t(context, 'alreadyOwned'));
      default:
        AppToast.show(context, AppStrings.t(context, 'purchaseFailed'));
    }
  }
}

class _ActionBtn extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final _ActionBtn? secondary;
  const _ActionBtn({required this.label, this.onTap, this.secondary});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (onTap != null)
          TextButton(onPressed: onTap, child: Text(label, style: TgTheme.label(size: 12, weight: FontWeight.w700, color: TgColors.accent)))
        else
          Text(label, style: TgTheme.label(size: 12, weight: FontWeight.w700, color: TgColors.textSecondary)),
        if (secondary != null) secondary!,
      ],
    );
  }
}
