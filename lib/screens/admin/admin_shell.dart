import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/admin_provider.dart';
import 'admin_customers_screen.dart';
import 'admin_dashboard_screen.dart';
import 'admin_orders_screen.dart';
import 'admin_settings_screen.dart';
import 'admin_stocks_screen.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().loadDashboard();
    });
  }

  void _onTap(int index) {
    setState(() => _currentIndex = index);
    final admin = context.read<AdminProvider>();
    if (index == 0) {
      admin.loadDashboard();
    } else if (index == 1) {
      admin.loadProducts();
    } else if (index == 2) {
      admin.loadOrders();
    } else if (index == 3) {
      admin.loadCustomers();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          AdminDashboardScreen(),
          AdminStocksScreen(),
          AdminOrdersScreen(),
          AdminCustomersScreen(),
          AdminSettingsScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        height: 76,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.14),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _AdminNavItem(
              icon: Icons.dashboard_rounded,
              label: 'Dashboard',
              isActive: _currentIndex == 0,
              onTap: () => _onTap(0),
            ),
            _AdminNavItem(
              icon: Icons.inventory_2_rounded,
              label: 'Stocks',
              isActive: _currentIndex == 1,
              onTap: () => _onTap(1),
            ),
            _AdminNavItem(
              icon: Icons.receipt_long_rounded,
              label: 'Orders',
              isActive: _currentIndex == 2,
              onTap: () => _onTap(2),
            ),
            _AdminNavItem(
              icon: Icons.people_alt_rounded,
              label: 'Customers',
              isActive: _currentIndex == 3,
              onTap: () => _onTap(3),
            ),
            _AdminNavItem(
              icon: Icons.settings_rounded,
              label: 'Settings',
              isActive: _currentIndex == 4,
              onTap: () => _onTap(4),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _AdminNavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isActive
        ? const Color(0xFFE11D74)
        : Colors.black.withValues(alpha: 0.45);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 24, color: color),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                color: isActive ? const Color(0xFFE11D74) : AppTheme.mutedText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
