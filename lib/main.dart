import 'package:flutter/material.dart';

import 'screens/splash_screen.dart';
import 'services/auth_service.dart';
import 'services/storage_service.dart';
import 'utils/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Open the phone storage, then restore the logged-in user and that user's
  // cart, wishlist and orders.
  await StorageService.instance.init();
  AuthService.instance.load();

  runApp(const ShopEaseApp());
}

class ShopEaseApp extends StatelessWidget {
  const ShopEaseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ShopEase',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const SplashScreen(),
      // On a wide window (a browser or a desktop) the app is shown in a
      // phone-sized column in the middle, so it always looks like a mobile app.
      builder: (context, child) {
        return ColoredBox(
          color: const Color(0xFF06142A),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double width =
                  constraints.maxWidth > 480 ? 480 : constraints.maxWidth;
              return Center(
                child: SizedBox(
                  width: width,
                  height: constraints.maxHeight,
                  child: child ?? const SizedBox.shrink(),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
