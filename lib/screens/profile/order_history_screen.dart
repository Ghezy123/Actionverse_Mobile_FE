import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/app_snackbar.dart';
import '../../core/utils/formatters.dart';
import '../../models/order_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../widgets/app_page_header.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/product_thumbnail.dart';
import '../../widgets/state_views.dart';
import '../auth/login_screen.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.read<AuthProvider>().isLoggedIn) {
        context.read<OrderProvider>().loadOrders();
      }
    });
  }

  Future<void> _showOrderDetail(OrderModel order) async {
    OrderModel resolvedOrder = order;
    if (resolvedOrder.items.isEmpty) {
      try {
        resolvedOrder =
            await context.read<OrderProvider>().fetchOrderDetail(order.id);
      } catch (_) {
        // Tetap tampilkan data ringkasan jika fetch detail gagal
      }
    }
    if (!mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 26),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Order #${resolvedOrder.orderNumber}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  _StatusBadge(status: resolvedOrder.status),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                Formatters.dateTime(resolvedOrder.createdAt),
                style: const TextStyle(fontSize: 13, color: AppTheme.mutedText),
              ),
              const Divider(height: 24),
              const Text(
                'Daftar Produk',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              ...resolvedOrder.items.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${item.productName} (${item.variantName}) ×${item.quantity}',
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                      Text(
                        Formatters.rupiah(item.subtotal),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 24),
              const Text(
                'Alamat Pengiriman',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                resolvedOrder.shippingAddressSnapshot,
                style: const TextStyle(fontSize: 13.5, color: AppTheme.mutedText),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Metode Pembayaran'),
                  Text(
                    resolvedOrder.paymentMethod,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Pembayaran',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    Formatters.rupiah(resolvedOrder.totalAmount),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.pinkText,
                    ),
                  ),
                ],
              ),
              if (resolvedOrder.canCancel) ...[
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.redAccent,
                      side: const BorderSide(color: Colors.redAccent),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () async {
                      final ok = await context
                          .read<OrderProvider>()
                          .cancelOrder(resolvedOrder.id);
                      if (!ctx.mounted) return;
                      Navigator.pop(ctx);
                      if (ok) {
                        AppSnackBar.success(
                          context,
                          'Pesanan berhasil dibatalkan',
                        );
                      } else {
                        AppSnackBar.error(
                          context,
                          'Gagal membatalkan pesanan',
                        );
                      }
                    },
                    child: const Text('Batalkan Pesanan'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AuthProvider>().isLoggedIn;
    final orderProvider = context.watch<OrderProvider>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.softBgGradient),
        child: SafeArea(
          child: Column(
            children: [
              const AppPageHeader(title: 'Order History'),
              Expanded(
                child: !isLoggedIn
                    ? EmptyStateView(
                        icon: Icons.receipt_long_outlined,
                        title: 'Masuk untuk Melihat Pesanan',
                        subtitle:
                            'Login terlebih dahulu untuk memantau status dan riwayat pesanan Anda.',
                        actionLabel: 'Login Sekarang',
                        onAction: () async {
                          final ok = await LoginScreen.requireLogin(context);
                          if (ok && context.mounted) {
                            context.read<OrderProvider>().loadOrders();
                          }
                        },
                      )
                    : orderProvider.isOrdersLoading
                    ? const LoadingStateView(message: 'Memuat riwayat pesanan...')
                    : orderProvider.errorMessage != null &&
                            orderProvider.orders.isEmpty
                        ? ErrorStateView(
                            message: orderProvider.errorMessage!,
                            onRetry: () => orderProvider.loadOrders(),
                          )
                        : orderProvider.orders.isEmpty
                            ? EmptyStateView(
                                icon: Icons.receipt_long_outlined,
                                title: 'Belum Ada Pesanan',
                                subtitle:
                                    'Riwayat transaksi Anda akan muncul di sini setelah melakukan checkout.',
                                actionLabel: 'Muat Ulang',
                                onAction: () => orderProvider.loadOrders(),
                              )
                            : RefreshIndicator(
                                color: AppTheme.pinkAccent,
                                onRefresh: () => orderProvider.loadOrders(),
                                child: ListView.separated(
                                  padding:
                                      const EdgeInsets.fromLTRB(16, 8, 16, 24),
                                  itemCount: orderProvider.orders.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 14),
                                  itemBuilder: (context, index) {
                                    final order = orderProvider.orders[index];
                                    final firstItem = order.items.isNotEmpty
                                        ? order.items.first
                                        : null;

                                    return Container(
                                      padding: const EdgeInsets.all(14),
                                      decoration:
                                          AppTheme.borderedCardDecoration(),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          _StatusBadge(status: order.status),
                                          const SizedBox(height: 10),
                                          Row(
                                            children: [
                                              ProductThumbnail(
                                                imageUrl: firstItem?.imageUrl,
                                                width: 78,
                                                height: 92,
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      firstItem != null
                                                          ? (order.items.length >
                                                                  1
                                                              ? '${firstItem.productName} (+${order.items.length - 1} lainnya)'
                                                              : firstItem
                                                                  .productName)
                                                          : 'Order #${order.orderNumber}',
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 3),
                                                    if (firstItem != null)
                                                      Text(
                                                        '${firstItem.variantName} Edition',
                                                        style: TextStyle(
                                                          fontSize: 13,
                                                          color: Colors.black
                                                              .withValues(
                                                                  alpha: 0.45),
                                                        ),
                                                      ),
                                                    Text(
                                                      Formatters.date(
                                                          order.createdAt),
                                                      style: TextStyle(
                                                        fontSize: 13,
                                                        color: Colors.black
                                                            .withValues(
                                                                alpha: 0.45),
                                                      ),
                                                    ),
                                                    const SizedBox(height: 6),
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Text(
                                                          Formatters.rupiah(
                                                            order.totalAmount,
                                                          ),
                                                          style:
                                                              const TextStyle(
                                                            fontSize: 16,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            color: AppTheme
                                                                .pinkText,
                                                          ),
                                                        ),
                                                        GradientButton(
                                                          label: 'View Details',
                                                          width: 96,
                                                          height: 34,
                                                          fontSize: 12.5,
                                                          borderRadius: 16,
                                                          onPressed: () =>
                                                              _showOrderDetail(
                                                                  order),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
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
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    switch (status.toUpperCase()) {
      case 'DELIVERED':
        bg = const Color(0xFFE6F4EA);
        fg = const Color(0xFF2E7D32);
        break;
      case 'SHIPPED':
        bg = const Color(0xFFE3F2FD);
        fg = const Color(0xFF1565C0);
        break;
      case 'PROCESSING':
        bg = const Color(0xFFF3E5F5);
        fg = const Color(0xFF7B1FA2);
        break;
      case 'CANCELLED':
        bg = const Color(0xFFFFEBEE);
        fg = const Color(0xFFC62828);
        break;
      default: // PENDING
        bg = const Color(0xFFFFF3E0);
        fg = const Color(0xFFE65100);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: fg,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
