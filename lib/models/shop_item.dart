import 'package:flutter/material.dart';

enum ShopItemType { theme, background, skin, feature, removeAds }

enum ShopItemCategory { themes, backgrounds, skins, features, premium }

class ShopItem {
  final String id;
  final String nameKey;
  final String descKey;
  final int price;
  final ShopItemType type;
  final ShopItemCategory category;
  final IconData icon;
  final bool oneTime;

  const ShopItem({
    required this.id,
    required this.nameKey,
    required this.descKey,
    required this.price,
    required this.type,
    required this.category,
    required this.icon,
    this.oneTime = true,
  });
}

class ShopCatalog {
  ShopCatalog._();

  static const defaultThemeId = 'theme_default';
  static const defaultBackgroundId = 'bg_default';
  static const defaultSkinId = 'skin_default';

  static const items = [
    ShopItem(
      id: 'remove_ads',
      nameKey: 'shopRemoveAds',
      descKey: 'shopRemoveAdsDesc',
      price: 500,
      type: ShopItemType.removeAds,
      category: ShopItemCategory.premium,
      icon: Icons.block_rounded,
    ),
    ShopItem(
      id: 'theme_ocean',
      nameKey: 'shopThemeOcean',
      descKey: 'shopThemeOceanDesc',
      price: 180,
      type: ShopItemType.theme,
      category: ShopItemCategory.themes,
      icon: Icons.water_rounded,
    ),
    ShopItem(
      id: 'theme_rose',
      nameKey: 'shopThemeRose',
      descKey: 'shopThemeRoseDesc',
      price: 180,
      type: ShopItemType.theme,
      category: ShopItemCategory.themes,
      icon: Icons.local_florist_rounded,
    ),
    ShopItem(
      id: 'theme_neon',
      nameKey: 'shopThemeNeon',
      descKey: 'shopThemeNeonDesc',
      price: 220,
      type: ShopItemType.theme,
      category: ShopItemCategory.themes,
      icon: Icons.bolt_rounded,
    ),
    ShopItem(
      id: 'bg_sky',
      nameKey: 'shopBgSky',
      descKey: 'shopBgSkyDesc',
      price: 150,
      type: ShopItemType.background,
      category: ShopItemCategory.backgrounds,
      icon: Icons.cloud_rounded,
    ),
    ShopItem(
      id: 'bg_galaxy',
      nameKey: 'shopBgGalaxy',
      descKey: 'shopBgGalaxyDesc',
      price: 200,
      type: ShopItemType.background,
      category: ShopItemCategory.backgrounds,
      icon: Icons.auto_awesome_rounded,
    ),
    ShopItem(
      id: 'bg_sunset',
      nameKey: 'shopBgSunset',
      descKey: 'shopBgSunsetDesc',
      price: 180,
      type: ShopItemType.background,
      category: ShopItemCategory.backgrounds,
      icon: Icons.wb_twilight_rounded,
    ),
    ShopItem(
      id: 'skin_soft',
      nameKey: 'shopSkinSoft',
      descKey: 'shopSkinSoftDesc',
      price: 120,
      type: ShopItemType.skin,
      category: ShopItemCategory.skins,
      icon: Icons.rounded_corner_rounded,
    ),
    ShopItem(
      id: 'skin_bold',
      nameKey: 'shopSkinBold',
      descKey: 'shopSkinBoldDesc',
      price: 150,
      type: ShopItemType.skin,
      category: ShopItemCategory.skins,
      icon: Icons.crop_square_rounded,
    ),
    ShopItem(
      id: 'skin_neon',
      nameKey: 'shopSkinNeon',
      descKey: 'shopSkinNeonDesc',
      price: 200,
      type: ShopItemType.skin,
      category: ShopItemCategory.skins,
      icon: Icons.highlight_rounded,
    ),
    ShopItem(
      id: 'feat_hints',
      nameKey: 'shopFeatHints',
      descKey: 'shopFeatHintsDesc',
      price: 150,
      type: ShopItemType.feature,
      category: ShopItemCategory.features,
      icon: Icons.lightbulb_rounded,
    ),
    ShopItem(
      id: 'feat_undo',
      nameKey: 'shopFeatUndo',
      descKey: 'shopFeatUndoDesc',
      price: 200,
      type: ShopItemType.feature,
      category: ShopItemCategory.features,
      icon: Icons.undo_rounded,
    ),
    ShopItem(
      id: 'feat_slow_mo',
      nameKey: 'shopFeatSlowMo',
      descKey: 'shopFeatSlowMoDesc',
      price: 180,
      type: ShopItemType.feature,
      category: ShopItemCategory.features,
      icon: Icons.slow_motion_video_rounded,
    ),
    ShopItem(
      id: 'feat_double_coins',
      nameKey: 'shopFeatDoubleCoins',
      descKey: 'shopFeatDoubleCoinsDesc',
      price: 250,
      type: ShopItemType.feature,
      category: ShopItemCategory.features,
      icon: Icons.monetization_on_rounded,
    ),
    ShopItem(
      id: 'feat_golden_tiles',
      nameKey: 'shopFeatGoldenTiles',
      descKey: 'shopFeatGoldenTilesDesc',
      price: 160,
      type: ShopItemType.feature,
      category: ShopItemCategory.features,
      icon: Icons.grid_goldenratio_rounded,
    ),
  ];

  static ShopItem? find(String id) {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }
}
