import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../widgets/actionverse_bottom_nav.dart';
import 'cart/cart_screen.dart';
import 'home/home_screen.dart';
import 'profile/profile_screen.dart';
import 'wishlist/wishlist_screen.dart';

class MainShell extends StatefulWidget {
  final int initialIndex;

  const MainShell({super.key, this.initialIndex = 0});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  Future<void> _onTabTap(int index) async {
    if (index == _currentIndex) return;

    final isLoggedIn = context.read<AuthProvider>().isLoggedIn;
    if (isLoggedIn) {
      if (index == 1) {
        context.read<WishlistProvider>().loadWishlists();
      } else if (index == 2) {
        context.read<CartProvider>().loadCart();
      } else if (index == 3) {
        context.read<OrderProvider>().loadAddresses();
      }
    }

    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AuthProvider>().isLoggedIn;
    final cartCount = isLoggedIn
        ? context.watch<CartProvider>().cart.totalQuantity
        : 0;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomeScreen(onNavigateTab: _onTabTap),
          WishlistScreen(onBackToHome: () => setState(() => _currentIndex = 0)),
          CartScreen(onBackToHome: () => setState(() => _currentIndex = 0)),
          ProfileScreen(
            onBackToHome: () => setState(() => _currentIndex = 0),
          ),
        ],
      ),
      bottomNavigationBar: ActionVerseBottomNav(
        currentIndex: _currentIndex,
        cartBadgeCount: cartCount,
        onTap: _onTabTap,
      ),
    );
  }
}
