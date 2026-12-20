import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/custom_request_model.dart';
import '../../providers/custom_request_provider.dart';
import '../../widgets/app_page_header.dart';
import '../../widgets/product_thumbnail.dart';
import '../../widgets/state_views.dart';
import 'custom_request_detail_screen.dart';
import 'custom_request_form_screen.dart';

class CustomRequestListScreen extends StatefulWidget {
  const CustomRequestListScreen({super.key});

  @override
  State<CustomRequestListScreen> createState() =>
      _CustomRequestListScreenState();
}

class _CustomRequestListScreenState extends State<CustomRequestListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CustomRequestProvider>().loadMyRequests();
    });
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'COMPLETED':
      case 'APPROVED':
        return const Color(0xFF2E7D32);
      case 'QUOTED':
        return const Color(0xFF7C3AED);
      case 'IN_PRODUCTION':
      case 'REVIEWING':
        return const Color(0xFF1565C0);
      case 'REJECTED':
      case 'CANCELLED':
        return const Color(0xFFC62828);
      default:
        return AppTheme.pinkAccent;
    }
  }

  Future<void> _openCreateForm() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const CustomRequestFormScreen()),
    );
    if (created == true && mounted) {
      context.read<CustomRequestProvider>().loadMyRequests();
    }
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
              const AppPageHeader(title: 'Request Custom Figure'),
              Expanded(
                child: RefreshIndicator(
                  color: AppTheme.pinkAccent,
                  onRefresh: () => provider.loadMyRequests(),
                  child: provider.isLoading && provider.myRequests.isEmpty
                      ? const LoadingStateView(
                          message: 'Memuat riwayat request custom...',
                        )
                      : provider.errorMessage != null &&
                              provider.myRequests.isEmpty
                          ? ErrorStateView(
                              message: provider.errorMessage!,
                              onRetry: () => provider.loadMyRequests(),
                            )
                          : provider.myRequests.isEmpty
                              ? EmptyStateView(
                                  icon: Icons.auto_awesome_outlined,
                                  title: 'Belum Ada Request Custom',
                                  subtitle:
                                      'Wujudkan action figure 3D printing impianmu dengan mengirim referensi desain ke tim kami.',
                                  actionLabel: '+ Buat Request Baru',
                                  onAction: _openCreateForm,
                                )
                              : ListView.separated(
                                  padding: const EdgeInsets.fromLTRB(
                                      18, 16, 18, 90),
                                  itemCount: provider.myRequests.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 12),
                                  itemBuilder: (_, index) {
                                    final item = provider.myRequests[index];
                                    return _CustomRequestCard(
                                      item: item,
                                      statusColor: _statusColor(item.status),
                                      onTap: () async {
                                        await Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                CustomRequestDetailScreen(
                                              requestId: item.id,
                                              initialData: item,
                                            ),
                                          ),
                                        );
                                        if (mounted) {
                                          provider.loadMyRequests();
                                        }
                                      },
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
        onPressed: _openCreateForm,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Buat Request Baru'),
      ),
    );
  }
}

class _CustomRequestCard extends StatelessWidget {
  final CustomRequestModel item;
  final Color statusColor;
  final VoidCallback onTap;

  const _CustomRequestCard({
    required this.item,
    required this.statusColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: AppTheme.borderedCardDecoration(),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProductThumbnail(
              imageUrl: item.firstImageUrl,
              width: 72,
              height: 72,
              borderRadius: BorderRadius.circular(14),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.requestNumber,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.mutedText,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          item.statusLabel,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.darkText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${item.categoryName} • ${item.scaleSize} • ${item.finishLabel}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppTheme.mutedText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (item.quotedPrice != null)
                    Text(
                      'Penawaran: ${Formatters.rupiah(item.quotedPrice!)}',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.pinkText,
                      ),
                    )
                  else if (item.budgetEstimate != null)
                    Text(
                      'Est. Budget: ${Formatters.rupiah(item.budgetEstimate!)}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.darkText,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
