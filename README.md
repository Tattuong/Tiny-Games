# Tiny Games

Offline mini-game collection — Flutter + Flame, Google Play ready.

## Package
- Android/iOS: `com.tinygamesmng.tinygames`
- IAP prefix: `tg_pack_1` … `tg_pack_10`, `tg_remove_ads`
- Remote config: `https://api2.blwsmartware.net/N227.json`

## Features
- 9 mini-games (Snake, Flappy, 2048, Pop It, Memory, Color, Dino, Brick, Tic Tac Toe)
- Shop: themes, backgrounds, skins, power-ups (coins)
- Google Play Billing for coin packs + remove ads
- Earn coins: daily login, lucky spin, playing games
- Remote `disable=1` hides billing UI; shop still works with earned coins

## Build
```bash
flutter pub get
python3 tool/generate_logo.py
dart run flutter_launcher_icons
flutter build appbundle --release
```

## Google Play
See `iap_config/GOOGLE_PLAY_PRODUCTS.md` and `docs/iap_products.json`.

Privacy policy: `docs/privacy_policy.html`
