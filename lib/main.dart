import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'core/storage_service.dart';
import 'providers/shop_provider.dart';
import 'screens/splash_screen.dart';
import 'widgets/coin_reward_listener.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.instance.init();
  await GoogleFonts.pendingFonts([GoogleFonts.plusJakartaSans()]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const TinyGamesApp());
}

class TinyGamesApp extends StatelessWidget {
  const TinyGamesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ShopProvider()..init(),
      child: MaterialApp(
        title: 'Tiny Games',
        debugShowCheckedModeBanner: false,
        theme: TgTheme.material(),
        builder: (context, child) => CoinRewardListener(child: child ?? const SizedBox.shrink()),
        home: const SplashScreen(),
      ),
    );
  }
}
