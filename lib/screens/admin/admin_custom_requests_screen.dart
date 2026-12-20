import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/app_snackbar.dart';
import '../../core/utils/formatters.dart';
import '../../models/custom_request_model.dart';
import '../../providers/custom_request_provider.dart';
import '../../widgets/app_page_header.dart';
import '../../widgets/app_search_bar.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/product_thumbnail.dart';
import '../../widgets/state_views.dart';

class AdminCustomRequestsScreen extends StatefulWidget {
  const AdminCustomRequestsScreen({super.key});

  @override
  State<AdminCustomRequestsScreen> createState() =>
      _AdminCustomRequestsScreenState();
}

class _AdminCustomRequestsScreenState extends State<AdminCustomRequestsScreen> {
  final _searchCtrl = TextEditingController();
  String _selectedStatus = 'ALL';

  static const List<String> _filterStatuses = [
    'ALL',
    'SUBMITTED',
    'REVIEWING',
    'QUOTED',
    'APPROVED',
    'IN_PRODUCTION',
    'COMPLETED',
    'REJECTED',
  ];

  static const List<String> _adminSettableStatuses = [
    'REVIEWING',
    'QUOTED',
    'IN_PRODUCTION',
    'COMPLETED',
    'REJECTED',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _reload();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _reload() {
    return context.read<CustomRequestProvider>().loadAdminRequests(
          status: _selectedStatus,
          search: _searchCtrl.text,
        );
  }

  Future<void> _openReviewSheet(CustomRequestModel item) async {
    final formKey = GlobalKey<FormState>();
    final priceCtrl = TextEditingController(
      text: item.quotedPrice?.toString() ?? '',
    );
    final noteCtrl = TextEditingController(text: item.adminNote ?? '');
    String nextStatus = _adminSettableStatuses.contains(item.status)
        ? item.status
        : 'REVIEWING';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final isSubmitting =
              ctx.watch<CustomRequestProvider>().isSubmitting;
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
                      item.requestNumber,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.pinkText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.darkText,
                      ),
                    ),
                    if (item.user != null)
                      Text(
                        '${item.user!.name} (${item.user!.email})',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppTheme.mutedText,
                        ),
                      ),
                    const SizedBox(height: 10),
                    Text(
                      '${item.categoryName} • ${item.scaleSize} • ${item.finishLabel}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.description,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: AppTheme.darkText,
                      ),
                    ),
                    if (item.images.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 82,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: item.images.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (_, i) => ProductThumbnail(
                            imageUrl: item.images[i].imageUrl,
                            width: 82,
                            height: 82,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: nextStatus,
                      decoration: const InputDecoration(
                        labelText: 'Ubah Status Request',
                      ),
                      items: _adminSettableStatuses
                          .map(
                            (s) => DropdownMenuItem(value: s, child: Text(s)),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setSheetState(() => nextStatus = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: priceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Harga Penawaran (IDR)',
                        hintText: 'Wajib diisi jika status QUOTED',
                      ),
                      validator: (v) {
                        if (nextStatus == 'QUOTED') {
                          final parsed = int.tryParse(
                            (v ?? '').replaceAll(RegExp(r'[^0-9]'), ''),
                          );
                          if (parsed == null || parsed <= 0) {
                            return 'Harga penawaran wajib > 0 untuk status QUOTED';
                          }
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: noteCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Catatan Admin',
                        hintText:
                            'Estimasi pengerjaan / alasan penolakan (wajib jika REJECTED)',
                      ),
                      validator: (v) {
                        if (nextStatus == 'REJECTED' &&
                            (v == null || v.trim().isEmpty)) {
                          return 'Catatan wajib diisi saat menolak request';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 18),
                    GradientButton(
                      label: 'Simpan & Kirim Notifikasi',
                      width: double.infinity,
                      height: 48,
                      isLoading: isSubmitting,
                      onPressed: isSubmitting
                          ? null
                          : () async {
                              if (!formKey.currentState!.validate()) return;
                              final parsedPrice = int.tryParse(
                                priceCtrl.text
                                    .replaceAll(RegExp(r'[^0-9]'), ''),
                              );
                              final provider =
                                  context.read<CustomRequestProvider>();
                              final updated = await provider.adminUpdateRequest(
                                item.id,
                                status: nextStatus,
                                quotedPrice: parsedPrice,
                                adminNote: noteCtrl.text,
                              );
                              if (!ctx.mounted) return;
                              if (updated != null) {
                                Navigator.pop(ctx);
                                AppSnackBar.success(
                                  context,
                                  'Status ${item.requestNumber} diperbarui ke $nextStatus',
                                );
                              } else {
                                AppSnackBar.error(
                                  context,
                                  provider.errorMessage ??
                                      'Gagal memperbarui status',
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

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CustomRequestProvider>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.softBgGradient),
        child: SafeArea(
          child: Column(
            children: [
              const AppPageHeader(title: 'Admin Custom Requests'),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
                child: AppSearchBar(
                  controller: _searchCtrl,
                  hintText: 'Cari nomor request / judul / customer...',
                  onSubmitted: (_) => _reload(),
                  onClear: () {
                    _searchCtrl.clear();
                    _reload();
                  },
                ),
              ),
              SizedBox(
                height: 42,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  scrollDirection: Axis.horizontal,
                  itemCount: _filterStatuses.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, idx) {
                    final st = _filterStatuses[idx];
                    final selected = _selectedStatus == st;
                    return ChoiceChip(
                      label: Text(st),
                      selected: selected,
                      selectedColor: AppTheme.pinkAccent,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        color: selected ? Colors.white : AppTheme.darkText,
                      ),
                      onSelected: (_) {
                        setState(() => _selectedStatus = st);
                        _reload();
                      },
                    );
                  },
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  color: AppTheme.pinkAccent,
                  onRefresh: _reload,
                  child: provider.isLoading && provider.adminRequests.isEmpty
                      ? const LoadingStateView(
                          message: 'Memuat daftar custom request...',
                        )
                      : provider.errorMessage != null &&
                              provider.adminRequests.isEmpty
                          ? ErrorStateView(
                              message: provider.errorMessage!,
                              onRetry: _reload,
                            )
                          : provider.adminRequests.isEmpty
                              ? const EmptyStateView(
                                  icon: Icons.auto_awesome_outlined,
                                  title: 'Tidak Ada Custom Request',
                                  subtitle:
                                      'Belum ada request custom figure yang sesuai filter.',
                                )
                              : ListView.separated(
                                  padding:
                                      const EdgeInsets.fromLTRB(18, 12, 18, 24),
                                  itemCount: provider.adminRequests.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 12),
                                  itemBuilder: (_, index) {
                                    final item = provider.adminRequests[index];
                                    return GestureDetector(
                                      onTap: () => _openReviewSheet(item),
                                      child: Container(
                                        padding: const EdgeInsets.all(14),
                                        decoration:
                                            AppTheme.borderedCardDecoration(),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            ProductThumbnail(
                                              imageUrl: item.firstImageUrl,
                                              width: 64,
                                              height: 64,
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: Text(
                                                          item.requestNumber,
                                                          style:
                                                              const TextStyle(
                                                            fontSize: 12,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            color: AppTheme
                                                                .pinkText,
                                                          ),
                                                        ),
                                                      ),
                                                      Text(
                                                        item.status,
                                                        style: const TextStyle(
                                                          fontSize: 11.5,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color:
                                                              AppTheme.darkText,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 3),
                                                  Text(
                                                    item.title,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 15,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: AppTheme.darkText,
                                                    ),
                                                  ),
                                                  Text(
                                                    '${item.user?.name ?? "-"} • ${item.categoryName} (${item.scaleSize})',
                                                    style: const TextStyle(
                                                      fontSize: 12.5,
                                                      color: AppTheme.mutedText,
                                                    ),
                                                  ),
                                                  if (item.quotedPrice != null)
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              top: 4),
                                                      child: Text(
                                                        'Penawaran: ${Formatters.rupiah(item.quotedPrice!)}',
                                                        style: const TextStyle(
                                                          fontSize: 13,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color:
                                                              AppTheme.pinkText,
                                                        ),
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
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
    );
  }
}
