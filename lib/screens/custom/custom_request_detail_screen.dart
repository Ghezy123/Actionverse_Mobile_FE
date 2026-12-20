import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/app_snackbar.dart';
import '../../core/utils/formatters.dart';
import '../../models/custom_request_model.dart';
import '../../providers/custom_request_provider.dart';
import '../../widgets/app_page_header.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/product_thumbnail.dart';
import '../../widgets/state_views.dart';

class CustomRequestDetailScreen extends StatefulWidget {
  final int requestId;
  final CustomRequestModel? initialData;

  const CustomRequestDetailScreen({
    super.key,
    required this.requestId,
    this.initialData,
  });

  @override
  State<CustomRequestDetailScreen> createState() =>
      _CustomRequestDetailScreenState();
}

class _CustomRequestDetailScreenState extends State<CustomRequestDetailScreen> {
  CustomRequestModel? _detail;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _detail = widget.initialData;
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = _detail == null);
    final fetched = await context
        .read<CustomRequestProvider>()
        .fetchDetail(widget.requestId);
    if (!mounted) return;
    setState(() {
      if (fetched != null) _detail = fetched;
      _loading = false;
    });
  }

  Future<void> _respond(String action) async {
    final isApprove = action == 'APPROVE';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isApprove ? 'Setujui Penawaran?' : 'Batalkan Request?'),
        content: Text(
          isApprove
              ? 'Dengan menyetujui harga ${Formatters.rupiah(_detail?.quotedPrice ?? 0)}, tim kami akan melanjutkan ke tahap produksi 3D printing.'
              : 'Request custom ini akan dibatalkan dan tidak dapat dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Tutup'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  isApprove ? AppTheme.pinkAccent : Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(isApprove ? 'Setujui' : 'Batalkan'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final provider = context.read<CustomRequestProvider>();
    final updated = await provider.respondRequest(widget.requestId, action);
    if (!mounted) return;
    if (updated != null) {
      setState(() => _detail = updated);
      AppSnackBar.success(
        context,
        isApprove
            ? 'Penawaran berhasil disetujui!'
            : 'Request custom berhasil dibatalkan.',
      );
    } else {
      AppSnackBar.error(
        context,
        provider.errorMessage ?? 'Gagal memproses aksi',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = context.watch<CustomRequestProvider>().isSubmitting;
    final item = _detail;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.softBgGradient),
        child: SafeArea(
          child: Column(
            children: [
              const AppPageHeader(title: 'Detail Custom Request'),
              Expanded(
                child: _loading
                    ? const LoadingStateView(message: 'Memuat detail request...')
                    : item == null
                        ? ErrorStateView(
                            message: 'Detail request tidak ditemukan.',
                            onRetry: _load,
                          )
                        : RefreshIndicator(
                            color: AppTheme.pinkAccent,
                            onRefresh: _load,
                            child: SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding:
                                  const EdgeInsets.fromLTRB(20, 16, 20, 28),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(16),
                                    decoration:
                                        AppTheme.borderedCardDecoration(),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              item.requestNumber,
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w700,
                                                color: AppTheme.pinkText,
                                              ),
                                            ),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppTheme.pinkAccent
                                                    .withValues(alpha: 0.14),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Text(
                                                item.statusLabel,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppTheme.pinkText,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          item.title,
                                          style: const TextStyle(
                                            fontSize: 19,
                                            fontWeight: FontWeight.w700,
                                            color: AppTheme.darkText,
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        _SpecRow('Kategori', item.categoryName),
                                        _SpecRow('Ukuran / Skala', item.scaleSize),
                                        _SpecRow('Finishing', item.finishLabel),
                                        if (item.budgetEstimate != null)
                                          _SpecRow(
                                            'Perkiraan Budget',
                                            Formatters.rupiah(
                                              item.budgetEstimate!,
                                            ),
                                          ),
                                        if (item.quotedPrice != null)
                                          _SpecRow(
                                            'Harga Penawaran Admin',
                                            Formatters.rupiah(
                                              item.quotedPrice!,
                                            ),
                                            highlight: true,
                                          ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(16),
                                    decoration:
                                        AppTheme.borderedCardDecoration(),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Deskripsi Desain',
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                            color: AppTheme.darkText,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          item.description,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            height: 1.45,
                                            color: AppTheme.darkText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if ((item.adminNote ?? '').isNotEmpty) ...[
                                    const SizedBox(height: 16),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFF3E0),
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(
                                          color: Colors.orange.shade200,
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Catatan dari Admin',
                                            style: TextStyle(
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFFE65100),
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            item.adminNote!,
                                            style: const TextStyle(
                                              fontSize: 13.5,
                                              color: AppTheme.darkText,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                  if (item.images.isNotEmpty) ...[
                                    const SizedBox(height: 16),
                                    const Text(
                                      'Gambar Referensi',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.darkText,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    SizedBox(
                                      height: 110,
                                      child: ListView.separated(
                                        scrollDirection: Axis.horizontal,
                                        itemCount: item.images.length,
                                        separatorBuilder: (_, _) =>
                                            const SizedBox(width: 10),
                                        itemBuilder: (_, idx) =>
                                            ProductThumbnail(
                                          imageUrl: item.images[idx].imageUrl,
                                          width: 110,
                                          height: 110,
                                          borderRadius: BorderRadius.circular(14),
                                        ),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 24),
                                  if (item.canApprove) ...[
                                    GradientButton(
                                      label: 'Setujui Penawaran',
                                      width: double.infinity,
                                      height: 48,
                                      isLoading: isSubmitting,
                                      onPressed: isSubmitting
                                          ? null
                                          : () => _respond('APPROVE'),
                                    ),
                                    const SizedBox(height: 12),
                                  ],
                                  if (item.canCancel)
                                    Center(
                                      child: OutlinedPinkButton(
                                        label: 'Batalkan Request',
                                        width: double.infinity,
                                        height: 46,
                                        onPressed: isSubmitting
                                            ? null
                                            : () => _respond('CANCEL'),
                                      ),
                                    ),
                                ],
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

class _SpecRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _SpecRow(this.label, this.value, {this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: AppTheme.mutedText),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: highlight ? 15 : 13.5,
              fontWeight: highlight ? FontWeight.w700 : FontWeight.w600,
              color: highlight ? AppTheme.pinkText : AppTheme.darkText,
            ),
          ),
        ],
      ),
    );
  }
}
