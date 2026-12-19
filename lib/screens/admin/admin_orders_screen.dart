import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/order_model.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/state_views.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  final _searchCtrl = TextEditingController();

  static const List<String> _statuses = [
    'PENDING',
    'PROCESSING',
    'SHIPPED',
    'DELIVERED',
    'CANCELLED',
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openOrderStatusSheet(OrderModel order) async {
    String selectedStatus = order.status;
    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final isMutating = context.watch<AdminProvider>().isMutating;
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kelola Order #${order.orderNumber}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Total: ${Formatters.rupiah(order.totalAmount)} • ${order.paymentMethod}',
                  style: const TextStyle(color: AppTheme.mutedText),
                ),
                const SizedBox(height: 12),
                Text(
                  'Alamat: ${order.shippingAddressSnapshot}',
                  style: const TextStyle(fontSize: 13.5),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _statuses.contains(selectedStatus)
                      ? selectedStatus
                      : _statuses.first,
                  decoration: const InputDecoration(
                    labelText: 'Status Pesanan',
                    border: OutlineInputBorder(),
                  ),
                  items: _statuses
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setSheetState(() => selectedStatus = v);
                  },
                ),
                const SizedBox(height: 16),
                GradientButton(
                  label: 'Simpan Status',
                  width: double.infinity,
                  height: 48,
                  isLoading: isMutating,
                  onPressed: isMutating
                      ? null
                      : () async {
                          final admin = context.read<AdminProvider>();
                          final ok = await admin.updateOrderStatus(
                            order.id,
                            selectedStatus,
                          );
                          if (!ctx.mounted) return;
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                ok
                                    ? 'Status pesanan diperbarui'
                                    : (admin.errorMessage ??
                                        'Gagal memperbarui status'),
                              ),
                            ),
                          );
                        },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();

    return Container(
      decoration: const BoxDecoration(gradient: AppTheme.softBgGradient),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 14, 20, 8),
              child: Text(
                'Orders',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.darkText,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _searchCtrl,
                onSubmitted: (v) => admin.loadOrders(search: v),
                decoration: InputDecoration(
                  hintText: 'Cari kode order...',
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: const Icon(Icons.search_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: admin.isLoading
                  ? const LoadingStateView(message: 'Memuat daftar pesanan...')
                  : admin.errorMessage != null && admin.orders.isEmpty
                      ? ErrorStateView(
                          message: admin.errorMessage!,
                          onRetry: () => admin.loadOrders(),
                        )
                      : admin.orders.isEmpty
                          ? EmptyStateView(
                              icon: Icons.receipt_long_outlined,
                              title: 'Belum Ada Pesanan',
                              subtitle:
                                  'Pesanan pelanggan akan muncul di sini secara real-time.',
                              actionLabel: 'Muat Ulang',
                              onAction: () => admin.loadOrders(),
                            )
                          : RefreshIndicator(
                              onRefresh: () => admin.loadOrders(),
                              child: ListView.separated(
                                padding:
                                    const EdgeInsets.fromLTRB(20, 4, 20, 24),
                                itemCount: admin.orders.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (_, idx) {
                                  final order = admin.orders[idx];
                                  return Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration:
                                        AppTheme.borderedCardDecoration(),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                '#${order.orderNumber}',
                                                style: const TextStyle(
                                                  fontSize: 15.5,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                '${Formatters.date(order.createdAt)} • ${order.status}',
                                                style: const TextStyle(
                                                  fontSize: 12.5,
                                                  color: AppTheme.mutedText,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                Formatters.rupiah(
                                                    order.totalAmount),
                                                style: const TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppTheme.pinkText,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        GradientButton(
                                          label: 'Update',
                                          width: 84,
                                          height: 36,
                                          fontSize: 13,
                                          borderRadius: 16,
                                          onPressed: () =>
                                              _openOrderStatusSheet(order),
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
    );
  }
}
