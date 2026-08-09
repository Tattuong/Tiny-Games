import 'package:flutter/material.dart';

import '../core/app_theme.dart';

class AppToast {
  static void show(BuildContext context, String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: TgTheme.label(size: 14, color: TgColors.textPrimary)),
        backgroundColor: TgColors.card,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: TgColors.border)),
      ),
    );
  }
}
