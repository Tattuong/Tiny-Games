# Google Play — Tiny Games IAP Products

**Package:** `com.tinygamesmng.tinygames`  
**Remote config:** https://api2.blwsmartware.net/N227.json

## Product IDs

| ID | Type | Notes |
|----|------|-------|
| `tg_pack_1` … `tg_pack_10` | Consumable | Coin packs (50 → 3000 coins) |
| `tg_remove_ads` | Non-consumable | Remove banner ads |

## Remote config JSON (N227)

```json
{
  "name": "Tiny Games",
  "id": "com.tinygamesmng.tinygames",
  "version": "1.0.0",
  "disable": 0,
  "code": "FULL_IAP",
  "status": "ONLINE",
  "msg": "OK"
}
```

When `"disable": 1` — Google Billing UI is hidden; coin shop still works (earn + spend coins).

## Setup checklist

1. Create app in Play Console with package `com.tinygamesmng.tinygames`
2. Enable **Monetize → Products → In-app products** — add all 11 products above
3. Upload signed AAB (`flutter build appbundle --release`)
4. Host privacy policy URL (see `docs/privacy_policy.html`)
5. Upload screenshots + 512×512 icon from `assets/logo.png`
