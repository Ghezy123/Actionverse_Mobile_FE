import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../widgets/app_page_header.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/product_thumbnail.dart';
import '../../widgets/state_views.dart';
import '../auth/login_screen.dart';
import '../checkout/checkout_screen.dart';

class CartScreen extends StatelessWidget {
  final VoidCallback onBackToHome;

  const CartScreen({super.key, required this.onBackToHome});

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AuthProvider>().isLoggedIn;
    final cartProvider = context.watch<CartProvider>();
    final cart = cartProvider.cart;

    return Container(
      decoration: const BoxDecoration(gradient: AppTheme.softBgGradient),
      child: SafeArea(
        child: Column(
          children: [
            // Header
            AppPageHeader(
              title: 'Shopping Cart',
              onBack: onBackToHome,
            ),

            Expanded(
              child: !isLoggedIn
                  ? EmptyStateView(
                      icon: Icons.shopping_cart_outlined,
                      title: 'Masuk untuk Berbelanja',
                      subtitle:
                          'Login terlebih dahulu untuk menambahkan produk ke keranjang dan melanjutkan checkout.',
                      actionLabel: 'Login Sekarang',
                      onAction: () async {
                        final ok = await LoginScreen.requireLogin(context);
                        if (ok && context.mounted) {
                          context.read<CartProvider>().loadCart();
                        }
                      },
                    )
                  : cartProvider.isLoading
                  ? const LoadingStateView(message: 'Memuat keranjang...')
                  : cartProvider.errorMessage != null
                      ? ErrorStateView(
                          message: cartProvider.errorMessage!,
                          onRetry: () => cartProvider.loadCart(),
                        )
                      : cart.isEmpty
                          ? EmptyStateView(
                              icon: Icons.shopping_cart_outlined,
                              title: 'Keranjang Masih Kosong',
                              subtitle:
                                  'Tambahkan action figure pilihan Anda dari katalog.',
                              actionLabel: 'Mulai Belanja',
                              onAction: onBackToHome,
                            )
                          : RefreshIndicator(
                              color: AppTheme.pinkAccent,
                              onRefresh: () => cartProvider.loadCart(),
                              child: ListView(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 8, 16, 24),
                                children: [
                                  ...cart.items.map(
                                    (item) => Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 14),
                                      child: Container(
                                        padding: const EdgeInsets.all(14),
                                        decoration:
                                            AppTheme.borderedCardDecoration(),
                                        child: Row(
                                          children: [
                                            ProductThumbnail(
                                              imageUrl: item.imageUrl,
                                              width: 96,
                                              height: 112,
                                            ),
                                            const SizedBox(width: 14),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    item.productName,
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 16.5,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: AppTheme.darkText,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    '${item.variantName} Edition',
                                                    style: TextStyle(
                                                      fontSize: 13.5,
                                                      color: Colors.black
                                                          .withValues(
                                                              alpha: 0.45),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    Formatters.rupiah(
                                                        item.unitPrice),
                                                    style: const TextStyle(
                                                      fontSize: 18,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: AppTheme.pinkText,
                                                    ),
                                                  ),
                                                  if (item.exceedsStock)
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              top: 4),
                                                      child: Text(
                                                        'Stok tersisa ${item.availableStock}',
                                                        style: const TextStyle(
                                                          fontSize: 12,
                                                          color:
                                                              Colors.redAccent,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                      ),
                                                    ),
                                                  const SizedBox(height: 10),
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          _QtyCircleButton(
                                                            label: '-',
                                                            enabled: !cartProvider
                                                                    .isMutating &&
                                                                item.quantity >
                                                                    1,
                                                            onTap: () => cartProvider
                                                                .updateQuantity(
                                                              item: item,
                                                              newQuantity:
                                                                  item.quantity -
                                                                      1,
                                                            ),
                                                          ),
                                                          Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                                    horizontal:
                                                                        14),
                                                            child: Text(
                                                              '${item.quantity}',
                                                              style:
                                                                  const TextStyle(
                                                                fontSize: 16,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                              ),
                                                            ),
                                                          ),
                                                          _QtyCircleButton(
                                                            label: '+',
                                                            enabled: !cartProvider
                                                                    .isMutating &&
                                                                item.quantity <
                                                                    item.availableStock,
                                                            onTap: () => cartProvider
                                                                .updateQuantity(
                                                              item: item,
                                                              newQuantity:
                                                                  item.quantity +
                                                                      1,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      IconButton(
                                                        onPressed: cartProvider
                                                                .isMutating
                                                            ? null
                                                            : () => cartProvider
                                                                .removeItem(
                                                                    item.id),
                                                        icon: const Icon(
                                                          Icons
                                                              .delete_outline_rounded,
                                                          color:
                                                              AppTheme.pinkText,
                                                          size: 26,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),

                                  // Order Summary matching Figma
                                  const Padding(
                                    padding: EdgeInsets.only(left: 4, bottom: 10),
                                    child: Text(
                                      'Order Summary',
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w500,
                                        color: AppTheme.darkText,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(20),
                                      boxShadow: AppTheme.softShadow,
                                    ),
                                    child: Column(
                                      children: [
                                        _SummaryRow(
                                          label: 'Subtotal',
                                          value:
                                              Formatters.rupiah(cart.subtotal),
                                        ),
                                        const Divider(height: 24),
                                        _SummaryRow(
                                          label: 'Shipping',
                                          value: Formatters.rupiah(
                                              cart.shippingCost),
                                        ),
                                        const Divider(height: 24),
                                        _SummaryRow(
                                          label: 'Total',
                                          value: Formatters.rupiah(cart.total),
                                          isBold: true,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 18),

                                  // Right-aligned Checkout Button matching Figma
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: GradientButton(
                                      label: 'Checkout',
                                      width: 165,
                                      height: 54,
                                      fontSize: 20,
                                      onPressed: cart.isEmpty ||
                                              cart.hasStockIssue ||
                                              cartProvider.isMutating
                                          ? null
                                          : () {
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      const CheckoutScreen(),
                                                ),
                                              );
                                            },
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

class _QtyCircleButton extends StatelessWidget {
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  const _QtyCircleButton({
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: enabled
              ? const Color(0xFFE0E0E0)
              : const Color(0xFFF2F2F2),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: enabled ? AppTheme.darkText : AppTheme.mutedText,
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isBold ? 18 : 17,
            fontWeight: isBold ? FontWeight.w600 : FontWeight.w500,
            color: AppTheme.darkText,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isBold ? 18 : 16,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
            color: isBold ? AppTheme.pinkText : AppTheme.darkText,
          ),
        ),
      ],
    );
  }
}
