import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_page_header.dart';
import '../../widgets/gradient_button.dart';
import '../auth/login_screen.dart';

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _oldCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  @override
  void dispose() {
    _oldCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final loggedIn = await LoginScreen.requireLogin(context);
    if (!loggedIn || !mounted) return;
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final ok = await auth.changePassword(
      oldPassword: _oldCtrl.text,
      newPassword: _newCtrl.text,
    );

    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kata sandi berhasil diperbarui')),
      );
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage ?? 'Gagal mengubah kata sandi'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isSubmitting = auth.isSubmitting;
    final isGoogleUser = auth.isLoggedIn && auth.isGoogleSignIn;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.softBgGradient),
        child: SafeArea(
          child: Column(
            children: [
              const AppPageHeader(title: 'Keamanan Akun'),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(22),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: AppTheme.borderedCardDecoration(isSelected: false),
                    child: isGoogleUser
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: AppTheme.categoryCircleBg,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.verified_user_outlined,
                                      color: AppTheme.pinkAccent,
                                      size: 26,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  const Expanded(
                                    child: Text(
                                      'Masuk dengan Google',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.darkText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'Akun Anda (${auth.user?.email ?? '-'}) terhubung melalui Google Sign-In. Kata sandi dan keamanan login dikelola langsung oleh akun Google Anda, sehingga tidak perlu mengganti kata sandi di aplikasi ini.',
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  color: AppTheme.mutedText,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          )
                        : Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Ganti Kata Sandi',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _oldCtrl,
                            obscureText: true,
                            decoration: const InputDecoration(
                              labelText: 'Kata Sandi Lama',
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) =>
                                Validators.requiredField(v, 'Kata sandi lama'),
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _newCtrl,
                            obscureText: true,
                            decoration: const InputDecoration(
                              labelText: 'Kata Sandi Baru (min. 8 karakter)',
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) =>
                                Validators.password(v, minLength: 8),
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _confirmCtrl,
                            obscureText: true,
                            decoration: const InputDecoration(
                              labelText: 'Konfirmasi Kata Sandi Baru',
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) =>
                                Validators.confirmPassword(v, _newCtrl.text),
                          ),
                          const SizedBox(height: 22),
                          GradientButton(
                            label: 'Simpan Kata Sandi',
                            width: double.infinity,
                            height: 50,
                            fontSize: 16,
                            isLoading: isSubmitting,
                            onPressed: isSubmitting ? null : _submit,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
