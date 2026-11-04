import 'package:flutter/material.dart';

/// Index of every tab of the bottom navigation bar.
class AppTab {
  AppTab._();

  static const int home = 0;
  static const int categories = 1;
  static const int wishlist = 2;
  static const int cart = 3;
  static const int profile = 4;
}

/// The tab that is currently selected. Any screen can change it
/// (for example "View cart" in a snack bar) and the main screen reacts.
final ValueNotifier<int> currentTab = ValueNotifier<int>(AppTab.home);

/// Closes every pushed screen and shows the given tab.
void goToTab(BuildContext context, int tab) {
  currentTab.value = tab;
  Navigator.of(context).popUntil((route) => route.isFirst);
}
