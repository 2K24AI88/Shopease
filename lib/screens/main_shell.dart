import 'package:flutter/material.dart';

import '../utils/app_navigation.dart';
import '../widgets/bottom_navigation.dart';
import 'cart_screen.dart';
import 'categories_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'wishlist_screen.dart';

/// The main screen. It shows one of the five tabs and the bottom bar.
/// IndexedStack keeps every tab alive, so each tab keeps its own state
/// (scroll position, etc.) when you switch between them.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  static const List<Widget> _tabs = [
    HomeScreen(),
    CategoriesScreen(),
    WishlistScreen(),
    CartScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: currentTab,
      builder: (context, index, _) {
        return Scaffold(
          body: IndexedStack(index: index, children: _tabs),
          bottomNavigationBar: AppBottomNav(
            currentIndex: index,
            onChanged: (newIndex) => currentTab.value = newIndex,
          ),
        );
      },
    );
  }
}
