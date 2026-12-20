import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/address_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/order_provider.dart';
import '../../widgets/app_page_header.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/product_thumbnail.dart';
import '../profile/address_screen.dart';
import 'payment_confirmation_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const List<Map<String, dynamic>> _paymentMethods = [
    {
      'code': 'COD',
      'label': 'Bayar di Tempat (COD)',
      'icon': Icons.local_shipping_outlined,
      'enabled': true,
    },
    {
      'code': 'QRIS',
      'label': 'QRIS',
      'icon': Icons.qr_code_2_rounded,
      'enabled': false,
    },
    {
      'code': 'BANK_TRANSFER',
      'label': 'Transfer Bank (BCA / Mandiri / BNI)',
      'icon': Icons.account_balance_rounded,
      'enabled': false,
    },
    {
      'code': 'E_WALLET',
      'label': 'E-Wallet (GoPay / DANA)',
      'icon': Icons.account_balance_wallet_rounded,
      'enabled': false,
    },
  ];

  AddressModel? _selectedAddress;
  String _selectedPaymentCode = 'COD';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final orderProvider = context.read<OrderProvider>();
      orderProvider.prepareCheckoutSession();
      await orderProvider.loadAddresses();
      if (!mounted) return;
      setState(() {
        _selectedAddress = orderProvider.defaultAddress;
      });
    });
  }

  Future<void> _pickAddress() async {
    final orderProvider = context.read<OrderProvider>();
    if (orderProvider.addresses.isEmpty) {
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const AddressScreen()),
      );
      if (!mounted) return;
      setState(() => _selectedAddress = orderProvider.defaultAddress);
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Pilih Alamat Pengiriman',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                TextButton(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AddressScreen()),
                    );
                    if (mounted) {
                      setState(() {
                        _selectedAddress = orderProvider.defaultAddress;
                      });
                    }
                  },
                  child: const Text('Kelola Alamat'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...orderProvider.addresses.map(
              (addr) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.location_on_outlined,
                  color: AppTheme.pinkAccent,
                ),
                title: Text('${addr.label} • ${addr.recipientName}'),
                subtitle: Text(addr.formattedSummary),
                trailing: _selectedAddress?.id == addr.id
                    ? const Icon(Icons.check_circle, color: AppTheme.pinkAccent)
                    : null,
                onTap: () {
                  setState(() => _selectedAddress = addr);
                  Navigator.pop(ctx);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickPaymentMethod() async {
    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pilih Metode Pembayaran',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            ..._paymentMethods.map((pm) {
              final isEnabled = pm['enabled'] == true;
              final isSelected = _selectedPaymentCode == pm['code'];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                enabled: isEnabled,
                leading: Icon(
                  pm['icon'] as IconData,
                  color: isEnabled
                      ? AppTheme.pinkAccent
                      : Colors.black.withValues(alpha: 0.3),
                ),
                title: Text(
                  pm['label'] as String,
                  style: TextStyle(
                    color: isEnabled
                        ? AppTheme.darkText
                        : Colors.black.withValues(alpha: 0.4),
                  ),
                ),
                subtitle: isEnabled
                    ? null
                    : Text(
                        'Tidak tersedia saat ini',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.black.withValues(alpha: 0.4),
                        ),
                      ),
                trailing: isEnabled
                    ? (isSelected
                        ? const Icon(Icons.check_circle,
                            color: AppTheme.pinkAccent)
                        : null)
                    : Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Nonaktif',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.black.withValues(alpha: 0.45),
                          ),
                        ),
                      ),
                onTap: isEnabled
                    ? () {
                        setState(
                            () => _selectedPaymentCode = pm['code'] as String);
                        Navigator.pop(ctx);
                      }
                    : null,
              );
            }),
          ],
        ),
      ),
    );
  }

  Future<void> _placeOrder() async {
    final address = _selectedAddress;
    if (address == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih atau tambahkan alamat pengiriman terlebih dahulu.'),
        ),
      );
      return;
    }

    final cartProvider = context.read<CartProvider>();
    if (cartProvider.cart.isEmpty || cartProvider.cart.hasStockIssue) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Keranjang kosong atau ada item melebihi stok.'),
        ),
      );
      return;
    }

    final orderProvider = context.read<OrderProvider>();
    final order = await orderProvider.placeOrder(
      addressId: address.id,
      paymentMethod: _selectedPaymentCode,
    );

    if (!mounted) return;
    if (order != null) {
      context.read<NotificationProvider>().addNotification(
            orderId: order.id,
            title: 'Pesanan #${order.orderNumber} berhasil dibuat!',
            message:
                'Menunggu konfirmasi Admin · Metode: ${order.paymentMethod}.',
          );
      await cartProvider.loadCart();
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => PaymentConfirmationScreen(order: order),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(orderProvider.errorMessage ?? 'Gagal membuat pesanan'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>().cart;
    final orderProvider = context.watch<OrderProvider>();
    final firstItem = cart.items.isNotEmpty ? cart.items.first : null;

    final selectedPm = _paymentMethods.firstWhere(
      (p) => p['code'] == _selectedPaymentCode,
      orElse: () => _paymentMethods.first,
    );

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.softBgGradient),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              const AppPageHeader(title: 'Checkout'),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Item Card matching Figma
                      if (firstItem != null)
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: AppTheme.borderedCardDecoration(),
                          child: Row(
                            children: [
                              ProductThumbnail(
                                imageUrl: firstItem.imageUrl,
                                width: 78,
                                height: 92,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      cart.items.length > 1
                                          ? '${firstItem.productName} (+${cart.items.length - 1} lainnya)'
                                          : firstItem.productName,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 16.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${firstItem.variantName} Edition • Qty ${cart.totalQuantity}',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        color: Colors.black
                                            .withValues(alpha: 0.45),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: _SmallChangeButton(
                                        onTap: () => Navigator.of(context).pop(),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 16),

                      // Shipping Address Card matching Figma
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: AppTheme.borderedCardDecoration(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Shipping Address',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 10),
                            if (orderProvider.isAddressesLoading)
                              const LinearProgressIndicator(
                                color: AppTheme.pinkAccent,
                              )
                            else if (_selectedAddress == null)
                              Text(
                                'Belum ada alamat pengiriman tersimpan.',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.black.withValues(alpha: 0.5),
                                ),
                              )
                            else ...[
                              Text(
                                '${_selectedAddress!.label} • ${_selectedAddress!.recipientName} (${_selectedAddress!.phone})',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _selectedAddress!.formattedSummary,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: Colors.black.withValues(alpha: 0.6),
                                ),
                              ),
                            ],
                            const SizedBox(height: 10),
                            Align(
                              alignment: Alignment.centerRight,
                              child: _SmallChangeButton(onTap: _pickAddress),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Payment Method Card matching Figma
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: AppTheme.borderedCardDecoration(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Payment Method',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Icon(
                                  selectedPm['icon'] as IconData,
                                  size: 28,
                                  color: AppTheme.pinkAccent,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    selectedPm['label'] as String,
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      color:
                                          Colors.black.withValues(alpha: 0.65),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                _SmallChangeButton(onTap: _pickPaymentMethod),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),

                      // Order Summary + Place Order Bar matching Figma
                      const Padding(
                        padding: EdgeInsets.only(left: 4, bottom: 8),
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
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: AppTheme.softShadow,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Total',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    Formatters.rupiah(cart.total),
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.pinkText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            GradientButton(
                              label: 'Place Order',
                              width: 155,
                              height: 52,
                              fontSize: 18,
                              isLoading: orderProvider.isSubmitting,
                              onPressed: orderProvider.isSubmitting
                                  ? null
                                  : _placeOrder,
                            ),
                          ],
                        ),
                      ),
                    ],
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

class _SmallChangeButton extends StatelessWidget {
  final VoidCallback onTap;

  const _SmallChangeButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GradientButton(
      label: 'Change',
      width: 86,
      height: 32,
      fontSize: 13,
      borderRadius: 16,
      onPressed: onTap,
    );
  }
}
