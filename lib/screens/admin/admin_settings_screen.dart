import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/app_snackbar.dart';
import '../../core/utils/validators.dart';
import '../../providers/admin_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/profile_avatar_widget.dart';
import '../main_shell.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _oldPassCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _nameCtrl.text = user?.name ?? '';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _oldPassCtrl.dispose();
    _newPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final profileOk = await auth.updateProfile(name: _nameCtrl.text);
    bool passOk = true;
    if (_oldPassCtrl.text.isNotEmpty && _newPassCtrl.text.isNotEmpty) {
      passOk = await auth.changePassword(
        oldPassword: _oldPassCtrl.text,
        newPassword: _newPassCtrl.text,
      );
    }
    if (!mounted) return;
    if (profileOk && passOk) {
      AppSnackBar.success(context, 'Pengaturan admin disimpan');
    } else {
      AppSnackBar.error(
        context,
        auth.errorMessage ?? 'Gagal menyimpan pengaturan',
      );
    }
  }

  Future<void> _logout() async {
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    context.read<AdminProvider>().clear();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MainShell(initialIndex: 0)),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Container(
      decoration: const BoxDecoration(gradient: AppTheme.softBgGradient),
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: AppTheme.stickyHeaderDecoration,
              child: const Text(
                'Admin Settings',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.darkText,
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
              const Center(child: ProfileAvatarWidget(size: 76)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: AppTheme.softShadow,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Nama Admin',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) =>
                            Validators.requiredField(v, 'Nama Admin'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        initialValue: auth.user?.email ?? '',
                        readOnly: true,
                        decoration: const InputDecoration(
                          labelText: 'Email Admin',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _oldPassCtrl,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Old Password (opsional)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _newPassCtrl,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'New Password (opsional)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 18),
                      GradientButton(
                        label: 'Save',
                        width: double.infinity,
                        height: 48,
                        isLoading: auth.isSubmitting,
                        onPressed: auth.isSubmitting ? null : _saveSettings,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Center(
                child: OutlinedPinkButton(
                  label: 'Log Out',
                  width: 160,
                  height: 46,
                  fontSize: 16,
                  onPressed: _logout,
                ),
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
