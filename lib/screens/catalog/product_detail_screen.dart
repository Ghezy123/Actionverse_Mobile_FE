import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/product_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/product_thumbnail.dart';
import '../../widgets/state_views.dart';
import '../auth/login_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final int productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  ProductModel? _product;
  ProductVariantModel? _selectedVariant;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final product =
          await context.read<CatalogProvider>().fetchProductDetail(widget.productId);
      if (!mounted) return;
      setState(() {
        _product = product;
        _selectedVariant =
            product.variants.isNotEmpty ? product.variants.first : null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleWishlist() async {
    final loggedIn = await LoginScreen.requireLogin(context);
    if (!loggedIn || !mounted || _product == null) return;
    final ok = await context.read<WishlistProvider>().toggleWishlist(_product!.id);
    if (!mounted) return;
    if (ok) {
      final isSaved =
          context.read<WishlistProvider>().isWishlisted(_product!.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isSaved ? 'Ditambahkan ke Wishlist' : 'Dihapus dari Wishlist',
          ),
        ),
      );
    }
  }

  Future<void> _addToCart() async {
    final product = _product;
    final variant = _selectedVariant;
    if (product == null || variant == null) return;

    if (!variant.isInStock) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Stok varian ini sedang habis')),
      );
      return;
    }

    // Guest Mode -> Auth Trigger saat Add to Cart (PRD 5.2)
    final loggedIn = await LoginScreen.requireLogin(context);
    if (!loggedIn || !mounted) return;

    final cart = context.read<CartProvider>();
    final ok = await cart.addToCart(
      productId: product.id,
      variantId: variant.id,
      quantity: 1,
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? '${product.name} (${variant.name}) masuk ke Keranjang!'
              : (cart.errorMessage ?? 'Gagal menambahkan ke keranjang'),
        ),
        backgroundColor: ok ? AppTheme.pinkAccent : Colors.redAccent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AuthProvider>().isLoggedIn;
    final wishlist = context.watch<WishlistProvider>();
    final isMutatingCart = context.watch<CartProvider>().isMutating;

    final product = _product;
    final isWishlisted =
        isLoggedIn && product != null && wishlist.isWishlisted(product.id);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.softBgGradient),
        child: SafeArea(
          child: Column(
            children: [
              // Top bar: Back + Wishlist Heart (PRD 2.1 #4)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 12, 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: AppTheme.pinkAccent,
                      ),
                    ),
                    if (product != null)
                      IconButton(
                        onPressed: _toggleWishlist,
                        icon: Icon(
                          isWishlisted
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: AppTheme.pinkText,
                          size: 28,
                        ),
                      ),
                  ],
                ),
              ),

              Expanded(
                child: _isLoading
                    ? const LoadingStateView(message: 'Memuat detail produk...')
                    : _error != null
                        ? ErrorStateView(
                            message: _error!,
                            onRetry: _loadDetail,
                          )
                        : product == null
                            ? const EmptyStateView(
                                icon: Icons.inventory_2_outlined,
                                title: 'Produk Tidak Ditemukan',
                                subtitle:
                                    'Produk mungkin sudah dihapus atau tidak aktif.',
                              )
                            : _buildContent(product, isMutatingCart),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(ProductModel product, bool isMutatingCart) {
    final activePrice = _selectedVariant?.price ?? product.basePrice;
    final activeStock = _selectedVariant?.stock ?? product.totalStock;
    final canAddToCart =
        _selectedVariant != null && activeStock > 0 && !isMutatingCart;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Galeri 2 card atau carousel gambar matching Figma
          SizedBox(
            height: 195,
            child: product.images.isEmpty
                ? Row(
                    children: [
                      Expanded(child: _placeholderImageBox()),
                      const SizedBox(width: 16),
                      Expanded(child: _placeholderImageBox()),
                    ],
                  )
                : ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: product.images.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 16),
                    itemBuilder: (_, idx) {
                      return ProductThumbnail(
                        imageUrl: product.images[idx].imageUrl,
                        width: 155,
                        height: 195,
                        iconSize: 48,
                        borderRadius: BorderRadius.circular(20),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 22),

          Text(
            product.name,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w500,
              color: AppTheme.darkText,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                Formatters.rupiah(activePrice),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.pinkText,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: activeStock > 0
                      ? Colors.green.withValues(alpha: 0.12)
                      : Colors.red.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  activeStock > 0 ? 'Stok: $activeStock' : 'Stok Habis',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: activeStock > 0
                        ? Colors.green.shade700
                        : Colors.red.shade700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Star rating row
          Row(
            children: [
              ...List.generate(5, (i) {
                final filled = product.rating >= (i + 0.5);
                return Icon(
                  filled ? Icons.star : Icons.star_border,
                  size: 20,
                  color: AppTheme.pinkAccent,
                );
              }),
              const SizedBox(width: 8),
              Text(
                product.reviewCount != null
                    ? '(${product.reviewCount} Review)'
                    : '(${product.rating.toStringAsFixed(1)})',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black.withValues(alpha: 0.45),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Text(
            product.description.isNotEmpty
                ? product.description
                : 'Deskripsi produk belum tersedia.',
            style: const TextStyle(
              fontSize: 15,
              color: AppTheme.darkText,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 24),

          // Variant selector matching Figma ("Standard" / "Deluxe" centered cards)
          if (product.variants.isNotEmpty) ...[
            Center(
              child: Column(
                children: product.variants.map((variant) {
                  final selected = _selectedVariant?.id == variant.id;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedVariant = variant),
                      child: Container(
                        width: 240,
                        height: 56,
                        decoration: AppTheme.borderedCardDecoration(
                          isSelected: selected,
                          radius: 20,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          variant.name,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w500,
                            color: variant.isInStock
                                ? AppTheme.darkText
                                : AppTheme.mutedText,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Add to Cart Gradient Button
          GradientButton(
            label: activeStock > 0 ? 'Add to Cart' : 'Stok Habis',
            width: double.infinity,
            height: 56,
            fontSize: 20,
            isLoading: isMutatingCart,
            onPressed: canAddToCart ? _addToCart : null,
          ),
        ],
      ),
    );
  }

  Widget _placeholderImageBox() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.placeholderBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Center(
        child: Icon(Icons.toys_outlined, size: 48, color: AppTheme.pinkAccent),
      ),
    );
  }
}
