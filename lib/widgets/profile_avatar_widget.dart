import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../core/network/api_client.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/app_snackbar.dart';
import '../providers/auth_provider.dart';

class ProfileAvatarWidget extends StatelessWidget {
  final double size;

  const ProfileAvatarWidget({super.key, this.size = 68});

  static const int _maxAvatarBytes = 2 * 1024 * 1024; // 2 MB

  String? _resolveMime(String filename) {
    final lower = filename.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
    return null;
  }

  Future<void> _pickAndUpload(
    BuildContext context,
    ImageSource source,
  ) async {
    final picker = ImagePicker();
    try {
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (picked == null || !context.mounted) return;

      final mime = _resolveMime(picked.name);
      if (mime == null) {
        AppSnackBar.error(
          context,
          'Format tidak didukung. Gunakan gambar JPG, PNG, atau WEBP.',
        );
        return;
      }

      final bytes = await picked.readAsBytes();
      if (!context.mounted) return;
      if (bytes.length > _maxAvatarBytes) {
        AppSnackBar.error(
          context,
          'Ukuran foto maksimal 2 MB. Pilih gambar yang lebih kecil.',
        );
        return;
      }

      final auth = context.read<AuthProvider>();
      final ok = await auth.uploadAvatar(
        MultipartUploadFile(
          fieldName: 'avatar',
          bytes: bytes,
          filename: picked.name,
          mimeType: mime,
        ),
      );
      if (!context.mounted) return;
      if (ok) {
        AppSnackBar.success(context, 'Foto profil berhasil diperbarui');
      } else {
        AppSnackBar.error(
          context,
          auth.errorMessage ?? 'Gagal mengunggah foto profil',
        );
      }
    } on PlatformException {
      if (!context.mounted) return;
      AppSnackBar.error(
        context,
        'Izin akses kamera/galeri ditolak. Aktifkan izin di pengaturan perangkat.',
      );
    } catch (e) {
      if (!context.mounted) return;
      AppSnackBar.error(context, 'Gagal memilih foto: $e');
    }
  }

  Future<void> _confirmDeleteAvatar(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Foto Profil?'),
        content: const Text(
          'Foto profil Anda akan dihapus dan kembali menggunakan ikon default.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final auth = context.read<AuthProvider>();
    final ok = await auth.deleteAvatar();
    if (!context.mounted) return;
    if (ok) {
      AppSnackBar.success(context, 'Foto profil berhasil dihapus');
    } else {
      AppSnackBar.error(
        context,
        auth.errorMessage ?? 'Gagal menghapus foto profil',
      );
    }
  }

  void _openOptions(BuildContext context, bool hasAvatar) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Ubah Foto Profil',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.darkText,
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: AppTheme.pinkAccent,
                ),
                title: const Text('Pilih dari Galeri'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickAndUpload(context, ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_outlined,
                  color: AppTheme.pinkAccent,
                ),
                title: const Text('Ambil dari Kamera'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickAndUpload(context, ImageSource.camera);
                },
              ),
              if (hasAvatar)
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.redAccent,
                  ),
                  title: const Text(
                    'Hapus Foto',
                    style: TextStyle(color: Colors.redAccent),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    _confirmDeleteAvatar(context);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final avatarUrl = user?.avatarUrl;
    final hasAvatar = avatarUrl != null && avatarUrl.trim().isNotEmpty;
    final isLoggedIn = auth.isLoggedIn;

    return GestureDetector(
      onTap: isLoggedIn && !auth.isSubmitting
          ? () => _openOptions(context, hasAvatar)
          : null,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: AppTheme.categoryCircleBg,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppTheme.gradientEnd,
                width: 2.5,
              ),
            ),
            child: ClipOval(
              child: auth.isSubmitting
                  ? const Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: AppTheme.pinkAccent,
                        ),
                      ),
                    )
                  : hasAvatar
                      ? Image.network(
                          avatarUrl,
                          width: size,
                          height: size,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Icon(
                            Icons.person_rounded,
                            size: size * 0.52,
                            color: AppTheme.gradientEnd,
                          ),
                        )
                      : Icon(
                          Icons.person_rounded,
                          size: size * 0.52,
                          color: AppTheme.gradientEnd,
                        ),
            ),
          ),
          if (isLoggedIn)
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: AppTheme.pinkAccent,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(
                  Icons.camera_alt_rounded,
                  size: 13,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
