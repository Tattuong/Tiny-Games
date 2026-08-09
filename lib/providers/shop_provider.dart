import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../core/billing_service.dart';
import '../core/iap_config_service.dart';
import '../core/iap_constants.dart';
import '../core/storage_service.dart';
import '../models/hub_style.dart';
import '../models/shop_coin_event.dart';
import '../models/shop_item.dart';

class ShopProvider extends ChangeNotifier {
  static const _coinsKey = 'tg_coins';
  static const _ownedKey = 'tg_owned_items';
  static const _activeThemeKey = 'tg_active_theme';
  static const _activeBgKey = 'tg_active_background';
  static const _activeSkinKey = 'tg_active_skin';
  static const _lastDailyKey = 'tg_last_daily';
  static const _gameRewardDateKey = 'tg_game_reward_date';
  static const _gameRewardCountKey = 'tg_game_reward_count';
  static const _processedPurchasesKey = 'tg_processed_purchases';
  static const _lastSpinKey = 'tg_last_spin';
  static const _loginStreakKey = 'tg_login_streak';
  static const _lastStreakDateKey = 'tg_last_streak_date';
  static const _firstPurchaseBonusKey = 'tg_first_purchase_bonus';

  final IapConfigService _configService = IapConfigService();
  final BillingService _billing = BillingService();
  final _random = Random();

  int _coins = 0;
  int _loginStreak = 0;
  bool _firstPurchaseBonusAvailable = true;
  Set<String> _ownedItems = {};
  String _activeThemeId = ShopCatalog.defaultThemeId;
  String _activeBackgroundId = ShopCatalog.defaultBackgroundId;
  String _activeSkinId = ShopCatalog.defaultSkinId;
  bool _isPurchasing = false;
  bool _isLoading = true;
  String? _lastMessage;
  Set<String> _processedPurchaseIds = {};
  ShopCoinEvent? _lastCoinEvent;
  String _gameRewardDate = '';
  int _gameRewardCount = 0;

  int get coins => _coins;
  int get loginStreak => _loginStreak;
  bool get firstPurchaseBonusAvailable => _firstPurchaseBonusAvailable;
  int get weeklyHotDealPackIndex => IapConstants.weeklyHotDealPackIndex();
  Set<String> get ownedItems => _ownedItems;
  bool get isPurchasing => _isPurchasing;
  bool get isLoading => _isLoading;
  String? get lastMessage => _lastMessage;
  ShopCoinEvent? get lastCoinEvent => _lastCoinEvent;
  BillingService get billing => _billing;
  IapConfigStatus get configStatus => _configService.status;
  bool get isBillingDisabled => _configService.isBillingDisabled;
  bool get isBillingAvailable => !isBillingDisabled && _billing.isAvailable && _billing.products.isNotEmpty;

  bool get hasRemoveAds => _ownedItems.contains('remove_ads');
  bool get hasHints => _ownedItems.contains('feat_hints');
  bool get hasUndo => _ownedItems.contains('feat_undo');
  bool get hasSlowMo => _ownedItems.contains('feat_slow_mo');
  bool get hasDoubleCoins => _ownedItems.contains('feat_double_coins');
  bool get hasGoldenTiles => _ownedItems.contains('feat_golden_tiles');

  HubThemePreset get activeTheme => HubThemePreset.get(_activeThemeId);
  HubBackgroundPreset get activeBackground => HubBackgroundPreset.get(_activeBackgroundId);
  HubSkinPreset get activeSkin => HubSkinPreset.get(_activeSkinId);

  ShopItem? get nextUnlockItem {
    ShopItem? cheapest;
    for (final item in ShopCatalog.items) {
      if (_ownedItems.contains(item.id)) continue;
      if (cheapest == null || item.price < cheapest.price) cheapest = item;
    }
    return cheapest;
  }

  int get coinsToNextUnlock {
    final next = nextUnlockItem;
    if (next == null) return 0;
    return (priceForItem(next) - _coins).clamp(0, priceForItem(next));
  }

  ShopItem? get dailyDealItem {
    final candidates = ShopCatalog.items.where((item) {
      if (_ownedItems.contains(item.id)) return false;
      if (item.id == 'remove_ads' && isBillingAvailable) return false;
      return true;
    }).toList();
    if (candidates.isEmpty) return null;
    final day = DateTime.now().difference(DateTime(DateTime.now().year)).inDays;
    return candidates[day % candidates.length];
  }

  int priceForItem(ShopItem item) {
    final deal = dailyDealItem;
    if (deal != null && deal.id == item.id) {
      return (item.price * (100 - IapConstants.dailyDealDiscountPercent) / 100).round();
    }
    return item.price;
  }

  bool isDailyDeal(String itemId) => dailyDealItem?.id == itemId;

  bool spendCoins(int amount) {
    if (amount <= 0 || _coins < amount) return false;
    _coins -= amount;
    _saveLocal();
    notifyListeners();
    return true;
  }

  bool spendForExtraSpin() {
    if (!spendCoins(IapConstants.extraSpinCost)) return false;
    _lastMessage = 'extraSpinSpent';
    notifyListeners();
    return true;
  }

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    await _loadLocal();
    await _syncGameRewardCount();
    await _tryAutoDailyReward();
    await _configService.fetch();
    if (!isBillingDisabled && (Platform.isAndroid || Platform.isIOS)) {
      await _billing.init(onPurchase: _handlePurchase, onError: () => notifyListeners());
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> refreshConfig() async {
    await _configService.fetch(forceRefresh: true);
    notifyListeners();
  }

  Future<void> _loadLocal() async {
    _coins = await StorageService.instance.getInt(_coinsKey) ?? 0;
    _ownedItems = (await StorageService.instance.getStringList(_ownedKey))?.toSet() ?? {};
    _activeThemeId = await StorageService.instance.getString(_activeThemeKey) ?? ShopCatalog.defaultThemeId;
    _activeBackgroundId = await StorageService.instance.getString(_activeBgKey) ?? ShopCatalog.defaultBackgroundId;
    _activeSkinId = await StorageService.instance.getString(_activeSkinKey) ?? ShopCatalog.defaultSkinId;
    _processedPurchaseIds = (await StorageService.instance.getStringList(_processedPurchasesKey))?.toSet() ?? {};
    _loginStreak = await StorageService.instance.getInt(_loginStreakKey) ?? 0;
    _firstPurchaseBonusAvailable = !(await StorageService.instance.getBool(_firstPurchaseBonusKey) ?? false);
  }

  Future<void> _saveLocal() async {
    await StorageService.instance.saveInt(_coinsKey, _coins);
    await StorageService.instance.saveStringList(_ownedKey, _ownedItems.toList());
    await StorageService.instance.saveString(_activeThemeKey, _activeThemeId);
    await StorageService.instance.saveString(_activeBgKey, _activeBackgroundId);
    await StorageService.instance.saveString(_activeSkinKey, _activeSkinId);
    await StorageService.instance.saveStringList(_processedPurchasesKey, _processedPurchaseIds.toList());
  }

  bool ownsItem(String id) => _ownedItems.contains(id);

  ShopPurchaseResult buyWithCoins(String itemId) {
    final item = ShopCatalog.find(itemId);
    if (item == null) return ShopPurchaseResult.notFound;
    if (item.oneTime && _ownedItems.contains(itemId)) return ShopPurchaseResult.alreadyOwned;
    final price = priceForItem(item);
    if (_coins < price) return ShopPurchaseResult.insufficientCoins;

    _coins -= price;
    _ownedItems.add(itemId);
    _applyItem(item);
    _lastMessage = 'purchaseSuccess';
    _saveLocal();
    notifyListeners();
    return ShopPurchaseResult.success;
  }

  void _applyItem(ShopItem item) {
    switch (item.type) {
      case ShopItemType.theme:
        _activeThemeId = item.id;
      case ShopItemType.background:
        _activeBackgroundId = item.id;
      case ShopItemType.skin:
        _activeSkinId = item.id;
      case ShopItemType.removeAds:
      case ShopItemType.feature:
        break;
    }
  }

  Future<bool> buyCoinPack(ProductDetails product) async {
    if (isBillingDisabled || !_billing.isAvailable) return false;
    _isPurchasing = true;
    _lastMessage = null;
    notifyListeners();
    final ok = await _billing.buyCoinPack(product);
    if (!ok) {
      _isPurchasing = false;
      _lastMessage = 'purchaseFailed';
      notifyListeners();
    }
    return ok;
  }

  Future<bool> buyRemoveAdsViaBilling() async {
    if (isBillingDisabled || !_billing.isAvailable || _billing.removeAdsProduct == null || hasRemoveAds) return false;
    _isPurchasing = true;
    notifyListeners();
    final ok = await _billing.buyRemoveAds();
    if (!ok) {
      _isPurchasing = false;
      _lastMessage = 'purchaseFailed';
      notifyListeners();
    }
    return ok;
  }

  Future<void> restorePurchases() async {
    if (isBillingDisabled || !_billing.isAvailable) return;
    await _billing.restorePurchases();
  }

  Future<void> _handlePurchase(PurchaseDetails purchase) async {
    final purchaseId = purchase.purchaseID ?? '${purchase.productID}_${purchase.transactionDate}';
    if (_processedPurchaseIds.contains(purchaseId)) {
      _isPurchasing = false;
      notifyListeners();
      return;
    }

    if (IapConstants.isRemoveAdsProduct(purchase.productID)) {
      _ownedItems.add('remove_ads');
      _processedPurchaseIds.add(purchaseId);
      _lastMessage = 'removeAdsUnlocked';
    } else {
      final base = IapConstants.coinsForProduct(purchase.productID);
      if (base > 0) {
        final packIndex = IapConstants.coinPackIds.indexOf(purchase.productID);
        var bonus = 0;
        if (_firstPurchaseBonusAvailable) {
          bonus += IapConstants.bonusCoinsForPack(packIndex, isFirstPurchase: true, isHotDeal: false);
          _firstPurchaseBonusAvailable = false;
          await StorageService.instance.saveBool(_firstPurchaseBonusKey, true);
        }
        if (packIndex == weeklyHotDealPackIndex) {
          bonus += IapConstants.bonusCoinsForPack(packIndex, isFirstPurchase: false, isHotDeal: true);
        }
        final total = base + bonus;
        _coins += total;
        _processedPurchaseIds.add(purchaseId);
        _lastMessage = 'coinsAdded';
        _emitCoinEarned(total, 'coinsAdded');
      }
    }

    _isPurchasing = false;
    await _saveLocal();
    notifyListeners();
  }

  Future<bool> claimDailyReward() => _tryAutoDailyReward();

  Future<bool> _tryAutoDailyReward() async {
    final today = _dateKey(DateTime.now());
    final last = await StorageService.instance.getString(_lastDailyKey);
    if (last == today) return false;
    await _updateLoginStreak(today);
    final amount = IapConstants.dailyLoginReward + (_loginStreak.clamp(1, 7) - 1) * 3;
    _addCoins(amount, 'dailyRewardClaimed');
    await StorageService.instance.saveString(_lastDailyKey, today);
    return true;
  }

  Future<bool> hasClaimedDailyToday() async {
    return (await StorageService.instance.getString(_lastDailyKey)) == _dateKey(DateTime.now());
  }

  Future<bool> hasSpunToday() async {
    return (await StorageService.instance.getString(_lastSpinKey)) == _dateKey(DateTime.now());
  }

  Future<int> spinDailyWheel({bool useCoins = false}) async {
    if (!useCoins && await hasSpunToday()) return 0;
    if (useCoins && !spendForExtraSpin()) return -1;

    final prize = _pickSpinPrize();
    _addCoins(prize, useCoins ? 'extraSpinReward' : 'spinRewardEarned');
    if (!useCoins) {
      await StorageService.instance.saveString(_lastSpinKey, _dateKey(DateTime.now()));
    }
    return prize;
  }

  int _pickSpinPrize() {
    final total = IapConstants.spinPrizes.fold<int>(0, (s, e) => s + e.$2);
    var roll = _random.nextInt(total);
    for (final (coins, weight) in IapConstants.spinPrizes) {
      roll -= weight;
      if (roll < 0) return coins;
    }
    return IapConstants.spinPrizes.first.$1;
  }

  Future<bool> rewardForGameSession({int scoreBonus = 0, Duration playDuration = Duration.zero}) async {
    if (playDuration.inSeconds < IapConstants.minPlaySecondsForReward) return false;

    final today = _dateKey(DateTime.now());
    await _syncGameRewardCount();
    if (_gameRewardDate != today) {
      _gameRewardDate = today;
      _gameRewardCount = 0;
      await StorageService.instance.saveString(_gameRewardDateKey, today);
      await StorageService.instance.saveInt(_gameRewardCountKey, 0);
    }
    if (_gameRewardCount >= IapConstants.maxGameRewardsPerDay) return false;

    var amount = IapConstants.gamePlayReward;
    if (scoreBonus > 0) amount += IapConstants.highScoreBonus;
    if (hasDoubleCoins) amount *= 2;

    _gameRewardCount++;
    _addCoins(amount, 'gameRewardEarned');
    await StorageService.instance.saveInt(_gameRewardCountKey, _gameRewardCount);
    return true;
  }

  Future<void> _syncGameRewardCount() async {
    final today = _dateKey(DateTime.now());
    if (_gameRewardDate == today) return;
    _gameRewardDate = today;
    final saved = await StorageService.instance.getString(_gameRewardDateKey);
    if (saved == today) {
      _gameRewardCount = await StorageService.instance.getInt(_gameRewardCountKey) ?? 0;
    } else {
      _gameRewardCount = 0;
    }
  }

  void _addCoins(int amount, String messageKey) {
    if (amount <= 0) return;
    _coins += amount;
    _lastMessage = messageKey;
    _emitCoinEarned(amount, messageKey);
    _saveLocal();
    notifyListeners();
  }

  int effectiveCoinsForPackIndex(int packIndex) {
    final base = packIndex >= 0 && packIndex < IapConstants.coinPackAmounts.length ? IapConstants.coinPackAmounts[packIndex] : 0;
    return base + IapConstants.bonusCoinsForPack(packIndex, isFirstPurchase: _firstPurchaseBonusAvailable, isHotDeal: packIndex == weeklyHotDealPackIndex);
  }

  Future<void> selectTheme(String id) async {
    if (id != ShopCatalog.defaultThemeId && !_ownedItems.contains(id)) return;
    _activeThemeId = id;
    await _saveLocal();
    notifyListeners();
  }

  Future<void> selectBackground(String id) async {
    if (id != ShopCatalog.defaultBackgroundId && !_ownedItems.contains(id)) return;
    _activeBackgroundId = id;
    await _saveLocal();
    notifyListeners();
  }

  Future<void> selectSkin(String id) async {
    if (id != ShopCatalog.defaultSkinId && !_ownedItems.contains(id)) return;
    _activeSkinId = id;
    await _saveLocal();
    notifyListeners();
  }

  Future<void> resetThemeToDefault() => selectTheme(ShopCatalog.defaultThemeId);
  Future<void> resetBackgroundToDefault() => selectBackground(ShopCatalog.defaultBackgroundId);
  Future<void> resetSkinToDefault() => selectSkin(ShopCatalog.defaultSkinId);

  void clearLastMessage() => _lastMessage = null;
  void clearCoinEvent() {
    _lastCoinEvent = null;
  }

  void _emitCoinEarned(int amount, String messageKey) {
    _lastCoinEvent = ShopCoinEvent(amount: amount, messageKey: messageKey);
  }

  Future<void> _updateLoginStreak(String today) async {
    final last = await StorageService.instance.getString(_lastStreakDateKey);
    if (last == today) return;
    if (last != null) {
      final parts = last.split('-');
      if (parts.length == 3) {
        final lastDate = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
        final diff = DateTime.now().difference(lastDate).inDays;
        _loginStreak = diff == 1 ? _loginStreak + 1 : 1;
      } else {
        _loginStreak = 1;
      }
    } else {
      _loginStreak = 1;
    }
    await StorageService.instance.saveString(_lastStreakDateKey, today);
    await StorageService.instance.saveInt(_loginStreakKey, _loginStreak);
  }

  String _dateKey(DateTime dt) => '${dt.year}-${dt.month}-${dt.day}';

  @override
  void dispose() {
    _billing.dispose();
    super.dispose();
  }
}
