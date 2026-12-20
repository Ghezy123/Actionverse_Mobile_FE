import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../widgets/app_page_header.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/state_views.dart';
import '../auth/login_screen.dart';
import 'address_screen.dart';
import 'help_support_screen.dart';
import 'notifications_screen.dart';
import 'order_history_screen.dart';
import 'security_screen.dart';

class ProfileScreen extends StatelessWidget {
  final VoidCallback? onBackToHome;

  const ProfileScreen({super.key, this.onBackToHome});

  Future<void> _showEditProfileDialog(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final user = auth.user;
    if (user == null) return;

    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: user.name);
    final phoneCtrl = TextEditingController(text: user.phone ?? '');

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          22,
          20,
          22,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Edit Profil',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => Validators.requiredField(v, 'Nama'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Nomor Telepon',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => Validators.phone(v, required: false),
              ),
              const SizedBox(height: 18),
              GradientButton(
                label: 'Simpan Perubahan',
                width: double.infinity,
                height: 48,
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  final ok = await auth.updateProfile(
                    name: nameCtrl.text,
                    phone: phoneCtrl.text,
                  );
                  if (!ctx.mounted) return;
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        ok
                            ? 'Profil berhasil diperbarui'
                            : (auth.errorMessage ?? 'Gagal memperbarui profil'),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari Akun?'),
        content: const Text('Apakah Anda yakin ingin keluar dari ActionVerse?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.pinkAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    await context.read<AuthProvider>().logout();
    if (!context.mounted) return;
    context.read<CartProvider>().clear();
    context.read<WishlistProvider>().clear();
    context.read<OrderProvider>().clear();
    onBackToHome?.call();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isLoggedIn = auth.isLoggedIn;
    final user = auth.user;

    if (!isLoggedIn) {
      return Container(
        decoration: const BoxDecoration(gradient: AppTheme.softBgGradient),
        child: SafeArea(
          child: Column(
            children: [
              AppPageHeader(
                title: 'Profile',
                onBack: onBackToHome,
              ),
              Expanded(
                child: EmptyStateView(
                  icon: Icons.person_outline_rounded,
                  title: 'Masuk untuk Melihat Profil',
                  subtitle:
                      'Login terlebih dahulu untuk mengelola profil, alamat pengiriman, dan riwayat pesanan Anda.',
                  actionLabel: 'Login Sekarang',
                  onAction: () async {
                    final ok = await LoginScreen.requireLogin(context);
                    if (ok && context.mounted) {
                      context.read<OrderProvider>().loadAddresses();
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: const BoxDecoration(gradient: AppTheme.softBgGradient),
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(
                    color: AppTheme.pinkBorder.withValues(alpha: 0.25),
                    width: 1,
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Text(
                'Profile',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.darkText,
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 20, 22, 28),
                child: Column(
                  children: [

              // User header matching Figma
              Row(
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: AppTheme.categoryCircleBg,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppTheme.gradientEnd,
                        width: 2.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      size: 36,
                      color: AppTheme.gradientEnd,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isLoggedIn ? (user?.name ?? '-') : 'Guest User',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.darkText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isLoggedIn
                              ? (user?.email ?? '-')
                              : 'Masuk untuk transaksi & riwayat order',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            color: Colors.black.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isLoggedIn)
                    GradientButton(
                      label: 'Edit',
                      width: 64,
                      height: 36,
                      fontSize: 13.5,
                      borderRadius: 16,
                      onPressed: () => _showEditProfileDialog(context),
                    ),
                ],
              ),
              const SizedBox(height: 28),

              // Menu aktif sesuai PRD 2.3 (tanpa My Vouchers & My Points)
              _ProfileMenuCard(
                icon: Icons.location_on_outlined,
                title: 'Alamat Pengiriman',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AddressScreen()),
                  );
                },
              ),
              const SizedBox(height: 14),
              _ProfileMenuCard(
                icon: Icons.history_rounded,
                title: 'Order History',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const OrderHistoryScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),
              _ProfileMenuCard(
                icon: Icons.notifications_outlined,
                title: 'Notifications',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const NotificationsScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),
              _ProfileMenuCard(
                icon: Icons.shield_outlined,
                title: 'Keamanan (Ganti Sandi)',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SecurityScreen()),
                  );
                },
              ),
              const SizedBox(height: 14),
              _ProfileMenuCard(
                icon: Icons.help_outline_rounded,
                title: 'Help & Support (FAQ)',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const HelpSupportScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 30),

              GradientButton(
                label: isLoggedIn ? 'Logout' : 'Login',
                width: 148,
                height: 46,
                fontSize: 17,
                onPressed: isLoggedIn
                    ? () => _confirmLogout(context)
                    : () => LoginScreen.requireLogin(context),
              ),
            ],
          ),
        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileMenuCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _ProfileMenuCard({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 76,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppTheme.pinkBorder.withValues(alpha: 0.45),
            width: 1.5,
          ),
          boxShadow: AppTheme.softShadow,
        ),
        child: Row(
          children: [
            Icon(icon, size: 32, color: AppTheme.gradientEnd),
            const SizedBox(width: 20),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.darkText,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppTheme.mutedText,
            ),
          ],
        ),
      ),
    );
  }
}
