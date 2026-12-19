import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../widgets/app_page_header.dart';
import '../../widgets/product_thumbnail.dart';
import '../../widgets/state_views.dart';
import '../auth/login_screen.dart';
import '../catalog/product_detail_screen.dart';

class WishlistScreen extends StatelessWidget {
  final VoidCallback onBackToHome;

  const WishlistScreen({super.key, required this.onBackToHome});

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AuthProvider>().isLoggedIn;
    final wishlist = context.watch<WishlistProvider>();

    return Container(
      decoration: const BoxDecoration(gradient: AppTheme.softBgGradient),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            AppPageHeader(
              title: 'Wishlist',
              onBack: onBackToHome,
            ),

            // Filter Pills matching Figma ("All Items" & "In Stock")
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  _FilterPill(
                    label: 'All Items',
                    isActive: !wishlist.inStockOnly,
                    onTap: () => wishlist.loadWishlists(inStockOnly: false),
                  ),
                  const SizedBox(width: 10),
                  _FilterPill(
                    label: 'In Stock',
                    isActive: wishlist.inStockOnly,
                    onTap: () => wishlist.loadWishlists(inStockOnly: true),
                  ),
                ],
              ),
            ),

            Expanded(
              child: !isLoggedIn
                  ? EmptyStateView(
                      icon: Icons.favorite_border_rounded,
                      title: 'Masuk untuk Melihat Wishlist',
                      subtitle:
                          'Login terlebih dahulu untuk menyimpan dan mengelola action figure favorit Anda.',
                      actionLabel: 'Login Sekarang',
                      onAction: () async {
                        final ok = await LoginScreen.requireLogin(context);
                        if (ok && context.mounted) {
                          context.read<WishlistProvider>().loadWishlists();
                        }
                      },
                    )
                  : wishlist.isLoading
                  ? const LoadingStateView(message: 'Memuat wishlist...')
                  : wishlist.errorMessage != null
                      ? ErrorStateView(
                          message: wishlist.errorMessage!,
                          onRetry: () => wishlist.loadWishlists(),
                        )
                      : wishlist.items.isEmpty
                          ? EmptyStateView(
                              icon: Icons.favorite_border_rounded,
                              title: 'Wishlist Masih Kosong',
                              subtitle:
                                  'Simpan action figure favorit Anda agar mudah ditemukan nanti.',
                              actionLabel: 'Jelajahi Katalog',
                              onAction: onBackToHome,
                            )
                          : RefreshIndicator(
                              color: AppTheme.pinkAccent,
                              onRefresh: () => wishlist.loadWishlists(),
                              child: ListView.separated(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 10, 16, 24),
                                itemCount: wishlist.items.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 14),
                                itemBuilder: (context, index) {
                                  final item = wishlist.items[index];
                                  final product = item.product;
                                  final imgUrl = product.primaryImageUrl;

                                  return GestureDetector(
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => ProductDetailScreen(
                                            productId: product.id,
                                          ),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(14),
                                      decoration:
                                          AppTheme.borderedCardDecoration(),
                                      child: Row(
                                        children: [
                                          ProductThumbnail(
                                            imageUrl: imgUrl,
                                            width: 76,
                                            height: 98,
                                          ),
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        product.name,
                                                        maxLines: 2,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: const TextStyle(
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color:
                                                              AppTheme.darkText,
                                                        ),
                                                      ),
                                                    ),
                                                    const Icon(
                                                      Icons.favorite,
                                                      color:
                                                          AppTheme.gradientEnd,
                                                      size: 20,
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 8),
                                                Row(
                                                  children: List.generate(5,
                                                      (i) {
                                                    final filled =
                                                        product.rating >=
                                                            (i + 0.5);
                                                    return Icon(
                                                      filled
                                                          ? Icons.star
                                                          : Icons.star_border,
                                                      size: 16,
                                                      color:
                                                          AppTheme.pinkAccent,
                                                    );
                                                  }),
                                                ),
                                                const SizedBox(height: 10),
                                                Align(
                                                  alignment:
                                                      Alignment.centerRight,
                                                  child: OutlinedButton(
                                                    onPressed: () => wishlist
                                                        .removeWishlist(
                                                            product.id),
                                                    style: OutlinedButton
                                                        .styleFrom(
                                                      minimumSize:
                                                          const Size(88, 34),
                                                      side: const BorderSide(
                                                        color:
                                                            AppTheme.pinkBorder,
                                                      ),
                                                      shape:
                                                          RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(18),
                                                      ),
                                                    ),
                                                    child: const Text(
                                                      'Remove',
                                                      style: TextStyle(
                                                        fontSize: 13,
                                                        color:
                                                            AppTheme.pinkText,
                                                      ),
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
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          gradient: isActive ? AppTheme.primaryGradient : null,
          color: isActive ? null : const Color(0xFF616161),
          borderRadius: BorderRadius.circular(18),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
