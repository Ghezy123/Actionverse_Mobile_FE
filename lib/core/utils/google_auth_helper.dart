import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../screens/admin/admin_shell.dart';
import '../constants/api_constants.dart';

class GoogleAuthHelper {
  GoogleAuthHelper._();

  static bool _initialized = false;

  static Future<void> _ensureInitialized() async {
    if (_initialized) return;
    final configuredClientId = ApiConstants.googleClientId.trim();
    await GoogleSignIn.instance.initialize(
      clientId: kIsWeb && configuredClientId.isNotEmpty
          ? configuredClientId
          : null,
      serverClientId: !kIsWeb && configuredClientId.isNotEmpty
          ? configuredClientId
          : null,
    );
    _initialized = true;
  }

  /// Memicu alur Google Sign-In dan mengirim `idToken` ke `POST /api/v1/auth/google`.
  static Future<void> signIn(
    BuildContext context, {
    bool isRegisterScreen = false,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (ApiConstants.googleClientId.trim().isEmpty) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              'Konfigurasi GOOGLE_CLIENT_ID kosong pada build ini. Periksa GitHub Secrets.',
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
        return;
      }

      await _ensureInitialized();

      if (!GoogleSignIn.instance.supportsAuthenticate()) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              'Layanan login Google belum aktif. Silakan masuk menggunakan Email & Password.',
            ),
          ),
        );
        return;
      }

      final account = await GoogleSignIn.instance.authenticate(
        scopeHint: const ['email', 'profile'],
      );
      final idToken = account.authentication.idToken;

      if (idToken == null || idToken.isEmpty) {
        if (!context.mounted) return;
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              'Token Google (idToken) kosong. Pastikan Web Client ID & SHA-1 Android sudah cocok.',
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
        return;
      }

      if (!context.mounted) return;
      final auth = context.read<AuthProvider>();
      final ok = await auth.loginWithGoogle(idToken: idToken);

      if (!context.mounted) return;
      if (ok) {
        if (auth.isAdmin) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const AdminShell()),
            (route) => false,
          );
        } else {
          context.read<CartProvider>().loadCart();
          context.read<WishlistProvider>().loadWishlists();
          Navigator.of(context).pop(true);
        }
      } else {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              auth.errorMessage ??
                  (isRegisterScreen
                      ? 'Gagal daftar dengan Google'
                      : 'Gagal login dengan Google'),
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } on GoogleSignInException catch (e) {
      final desc = (e.description ?? '').trim();
      final lowerDesc = desc.toLowerCase();
      final isPureUserCancel =
          e.code == GoogleSignInExceptionCode.canceled &&
          (desc.isEmpty ||
              lowerDesc.contains('cancelled by the user') ||
              lowerDesc.contains('canceled by the user') ||
              lowerDesc.contains('user canceled') ||
              lowerDesc.contains('user cancelled'));
      if (isPureUserCancel) return;
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 6),
          content: Text(
            'Google Sign-In gagal (${e.code.name}): ${desc.isNotEmpty ? desc : "Periksa SHA-1 keystore & Google OAuth"}',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 6),
          content: Text('Gagal memproses Google Sign-In: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }
}
