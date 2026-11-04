import 'package:flutter/material.dart';

import '../services/cart_service.dart';
import '../services/wishlist_service.dart';
import '../utils/app_theme.dart';

/// The bottom navigation bar: Home, Categories, Wishlist, Cart and Profile.
/// The Wishlist and Cart icons show a badge with their item count.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onChanged,
  });

  final int currentIndex;
  final ValueChanged<int> onChanged;

  Widget _badge(int count, Widget icon) {
    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      backgroundColor: AppColors.orange,
      textColor: Colors.white,
      child: icon,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        CartService.instance,
        WishlistService.instance,
      ]),
      builder: (context, _) {
        final int cartCount = CartService.instance.totalQuantity;
        final int wishCount = WishlistService.instance.count;

        return NavigationBar(
          selectedIndex: currentIndex,
          onDestinationSelected: onChanged,
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          indicatorColor: AppColors.orangeSoft,
          elevation: 8,
          height: 68,
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded, color: AppColors.orange),
              label: 'Home',
            ),
            const NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon:
                  Icon(Icons.grid_view_rounded, color: AppColors.orange),
              label: 'Categories',
            ),
            NavigationDestination(
              icon: _badge(wishCount, const Icon(Icons.favorite_border_rounded)),
              selectedIcon: _badge(
                wishCount,
                const Icon(Icons.favorite_rounded, color: AppColors.orange),
              ),
              label: 'Wishlist',
            ),
            NavigationDestination(
              icon: _badge(cartCount, const Icon(Icons.shopping_bag_outlined)),
              selectedIcon: _badge(
                cartCount,
                const Icon(Icons.shopping_bag_rounded, color: AppColors.orange),
              ),
              label: 'Cart',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon:
                  Icon(Icons.person_rounded, color: AppColors.orange),
              label: 'Profile',
            ),
          ],
        );
      },
    );
  }
}
