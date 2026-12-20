import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/app_snackbar.dart';
import '../../core/utils/validators.dart';
import '../../models/promotion_model.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/app_page_header.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/product_thumbnail.dart';
import '../../widgets/state_views.dart';

class AdminPromosScreen extends StatefulWidget {
  const AdminPromosScreen({super.key});

  @override
  State<AdminPromosScreen> createState() => _AdminPromosScreenState();
}

class _AdminPromosScreenState extends State<AdminPromosScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().loadPromotions();
    });
  }

  String? _resolveMime(String filename) {
    final lower = filename.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
    return null;
  }

  Future<void> _openPromoForm({PromotionModel? existing}) async {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final subtitleCtrl = TextEditingController(text: existing?.subtitle ?? '');
    final imageUrlCtrl = TextEditingController(text: existing?.imageUrl ?? '');
    final actionValueCtrl =
        TextEditingController(text: existing?.actionValue ?? '');
    final sortCtrl =
        TextEditingController(text: (existing?.sortOrder ?? 0).toString());

    String actionType = existing?.actionType ?? 'CATALOG';
    bool isActive = existing?.isActive ?? true;
    bool sendPush = false;
    MultipartUploadFile? pickedFile;
    String? pickedFileName;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final isMutating = ctx.watch<AdminProvider>().isMutating;
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              18,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      existing == null ? 'Buat Promo Baru' : 'Edit Promo',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.darkText,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Judul Promo *',
                        hintText: 'Contoh: Diskon 30% Mecha Series!',
                      ),
                      validator: (v) {
                        if (v == null || v.trim().length < 3) {
                          return 'Judul promo minimal 3 karakter';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: subtitleCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Subtitle / Deskripsi Singkat',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: actionType,
                      decoration: const InputDecoration(
                        labelText: 'Aksi Saat Banner Ditekan',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'CATALOG',
                          child: Text('Buka Semua Katalog'),
                        ),
                        DropdownMenuItem(
                          value: 'CATEGORY',
                          child: Text('Buka Kategori (isi slug)'),
                        ),
                        DropdownMenuItem(
                          value: 'PRODUCT',
                          child: Text('Buka Detail Produk (isi ID)'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setSheetState(() => actionType = v);
                      },
                    ),
                    if (actionType != 'CATALOG') ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: actionValueCtrl,
                        decoration: InputDecoration(
                          labelText: actionType == 'CATEGORY'
                              ? 'Slug Kategori (mecha / anime / heroes / kaiju)'
                              : 'Product ID (angka)',
                        ),
                        validator: (v) =>
                            Validators.requiredField(v, 'Target aksi'),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: imageUrlCtrl,
                            decoration: const InputDecoration(
                              labelText: 'URL Gambar Banner (opsional)',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filledTonal(
                          onPressed: () async {
                            try {
                              final picked = await ImagePicker().pickImage(
                                source: ImageSource.gallery,
                                maxWidth: 1600,
                                imageQuality: 85,
                              );
                              if (picked == null) return;
                              final mime = _resolveMime(picked.name);
                              if (mime == null) {
                                if (mounted) {
                                  AppSnackBar.error(
                                    context,
                                    'Gunakan JPG, PNG, atau WEBP.',
                                  );
                                }
                                return;
                              }
                              final bytes = await picked.readAsBytes();
                              if (bytes.length > 1 * 1024 * 1024) {
                                if (mounted) {
                                  AppSnackBar.error(
                                    context,
                                    'Ukuran gambar maksimal 1 MB.',
                                  );
                                }
                                return;
                              }
                              setSheetState(() {
                                pickedFile = MultipartUploadFile(
                                  fieldName: 'image',
                                  bytes: bytes,
                                  filename: picked.name,
                                  mimeType: mime,
                                );
                                pickedFileName = picked.name;
                              });
                            } on PlatformException {
                              if (mounted) {
                                AppSnackBar.error(
                                  context,
                                  'Izin galeri ditolak.',
                                );
                              }
                            }
                          },
                          icon: const Icon(Icons.upload_file_rounded),
                          tooltip: 'Upload Gambar',
                        ),
                      ],
                    ),
                    if (pickedFileName != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          'File dipilih: $pickedFileName',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.pinkText,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: sortCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Urutan Tampil (Sort Order)',
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: AppTheme.pinkAccent,
                      title: const Text('Aktifkan Promo di Home'),
                      value: isActive,
                      onChanged: (v) => setSheetState(() => isActive = v),
                    ),
                    if (existing == null)
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        activeThumbColor: AppTheme.pinkAccent,
                        title: const Text('Kirim Push Notifikasi ke Pelanggan'),
                        subtitle: const Text(
                          'Broadcast ke seluruh perangkat via Firebase FCM',
                          style: TextStyle(fontSize: 12),
                        ),
                        value: sendPush,
                        onChanged: (v) => setSheetState(() => sendPush = v),
                      ),
                    const SizedBox(height: 16),
                    GradientButton(
                      label: existing == null ? 'Simpan Promo' : 'Perbarui Promo',
                      width: double.infinity,
                      height: 48,
                      isLoading: isMutating,
                      onPressed: isMutating
                          ? null
                          : () async {
                              if (!formKey.currentState!.validate()) return;
                              final admin = context.read<AdminProvider>();
                              final fields = <String, String>{
                                'title': titleCtrl.text.trim(),
                                'subtitle': subtitleCtrl.text.trim(),
                                'actionType': actionType,
                                'actionValue': actionType == 'CATALOG'
                                    ? ''
                                    : actionValueCtrl.text.trim(),
                                'isActive': isActive.toString(),
                                'sortOrder':
                                    (int.tryParse(sortCtrl.text.trim()) ?? 0)
                                        .toString(),
                                if (existing == null)
                                  'sendPush': sendPush.toString(),
                                if (pickedFile == null &&
                                    imageUrlCtrl.text.trim().isNotEmpty)
                                  'imageUrl': imageUrlCtrl.text.trim(),
                              };
                              final ok = await admin.savePromotion(
                                editId: existing?.id,
                                fields: fields,
                                imageFile: pickedFile,
                              );
                              if (!ctx.mounted) return;
                              if (ok) {
                                Navigator.pop(ctx);
                                AppSnackBar.success(
                                  context,
                                  existing == null
                                      ? 'Promo berhasil dibuat'
                                      : 'Promo berhasil diperbarui',
                                );
                              } else {
                                AppSnackBar.error(
                                  context,
                                  admin.errorMessage ?? 'Gagal menyimpan promo',
                                );
                              }
                            },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _confirmPush(PromotionModel promo) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kirim Push Notifikasi?'),
        content: Text(
          'Kirim notifikasi promo "${promo.title}" ke semua pelanggan sekarang?',
        ),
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
            child: const Text('Kirim Push'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final admin = context.read<AdminProvider>();
    final msg = await admin.pushPromotion(promo.id);
    if (!mounted) return;
    if (msg != null) {
      AppSnackBar.success(context, msg);
    } else {
      AppSnackBar.error(
        context,
        admin.errorMessage ?? 'Gagal mengirim push notifikasi',
      );
    }
  }

  Future<void> _confirmDelete(PromotionModel promo) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Promo?'),
        content: Text('Promo "${promo.title}" akan dihapus permanen.'),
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
    if (confirmed != true || !mounted) return;

    final admin = context.read<AdminProvider>();
    final ok = await admin.deletePromotion(promo.id);
    if (!mounted) return;
    if (ok) {
      AppSnackBar.success(context, 'Promo berhasil dihapus');
    } else {
      AppSnackBar.error(
        context,
        admin.errorMessage ?? 'Gagal menghapus promo',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.softBgGradient),
        child: SafeArea(
          child: Column(
            children: [
              AppPageHeader(
                title: 'Kelola Promo & Banner',
                trailing: IconButton(
                  onPressed: () => _openPromoForm(),
                  icon: const Icon(
                    Icons.add_circle_rounded,
                    color: AppTheme.pinkAccent,
                    size: 28,
                  ),
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  color: AppTheme.pinkAccent,
                  onRefresh: () => admin.loadPromotions(),
                  child: admin.isLoading && admin.promotions.isEmpty
                      ? const LoadingStateView(message: 'Memuat daftar promo...')
                      : admin.errorMessage != null && admin.promotions.isEmpty
                          ? ErrorStateView(
                              message: admin.errorMessage!,
                              onRetry: () => admin.loadPromotions(),
                            )
                          : admin.promotions.isEmpty
                              ? EmptyStateView(
                                  icon: Icons.campaign_outlined,
                                  title: 'Belum Ada Promo',
                                  subtitle:
                                      'Tambahkan banner promo dinamis yang tampil di halaman Home.',
                                  actionLabel: '+ Promo Baru',
                                  onAction: () => _openPromoForm(),
                                )
                              : ListView.separated(
                                  padding:
                                      const EdgeInsets.fromLTRB(18, 16, 18, 28),
                                  itemCount: admin.promotions.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 12),
                                  itemBuilder: (_, index) {
                                    final promo = admin.promotions[index];
                                    return Container(
                                      padding: const EdgeInsets.all(14),
                                      decoration:
                                          AppTheme.borderedCardDecoration(),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              ProductThumbnail(
                                                imageUrl: promo.imageUrl,
                                                width: 66,
                                                height: 66,
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      promo.title,
                                                      style: const TextStyle(
                                                        fontSize: 15.5,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color:
                                                            AppTheme.darkText,
                                                      ),
                                                    ),
                                                    if ((promo.subtitle ?? '')
                                                        .isNotEmpty) ...[
                                                      const SizedBox(height: 3),
                                                      Text(
                                                        promo.subtitle!,
                                                        maxLines: 2,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: const TextStyle(
                                                          fontSize: 12.5,
                                                          color: AppTheme
                                                              .mutedText,
                                                        ),
                                                      ),
                                                    ],
                                                    const SizedBox(height: 6),
                                                    Wrap(
                                                      spacing: 6,
                                                      runSpacing: 4,
                                                      children: [
                                                        _StatusPill(
                                                          label: promo.isActive
                                                              ? 'Aktif'
                                                              : 'Nonaktif',
                                                          color: promo.isActive
                                                              ? const Color(
                                                                  0xFF2E7D32)
                                                              : Colors.grey,
                                                        ),
                                                        _StatusPill(
                                                          label: promo.pushSent
                                                              ? 'Push Terkirim'
                                                              : 'Belum Push',
                                                          color: promo.pushSent
                                                              ? AppTheme
                                                                  .pinkAccent
                                                              : Colors.orange,
                                                        ),
                                                        _StatusPill(
                                                          label:
                                                              promo.actionType,
                                                          color: const Color(
                                                              0xFF7C3AED),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 10),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: OutlinedButton.icon(
                                                  onPressed: admin.isMutating
                                                      ? null
                                                      : () =>
                                                          _confirmPush(promo),
                                                  icon: const Icon(
                                                    Icons
                                                        .notifications_active_outlined,
                                                    size: 16,
                                                  ),
                                                  label: const Text(
                                                    'Push ke Pelanggan',
                                                    style: TextStyle(
                                                        fontSize: 12.5),
                                                  ),
                                                  style:
                                                      OutlinedButton.styleFrom(
                                                    foregroundColor:
                                                        AppTheme.pinkText,
                                                    side: const BorderSide(
                                                      color:
                                                          AppTheme.pinkBorder,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              IconButton(
                                                onPressed: () => _openPromoForm(
                                                    existing: promo),
                                                icon: const Icon(
                                                  Icons.edit_outlined,
                                                  color: AppTheme.darkText,
                                                ),
                                                tooltip: 'Edit',
                                              ),
                                              IconButton(
                                                onPressed: () =>
                                                    _confirmDelete(promo),
                                                icon: const Icon(
                                                  Icons.delete_outline_rounded,
                                                  color: Colors.redAccent,
                                                ),
                                                tooltip: 'Hapus',
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.pinkAccent,
        foregroundColor: Colors.white,
        onPressed: () => _openPromoForm(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Promo Baru'),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
