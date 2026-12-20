import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/promotion_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../widgets/product_card.dart';
import '../../widgets/state_views.dart';
import '../auth/login_screen.dart';
import '../catalog/all_categories_screen.dart';
import '../catalog/product_detail_screen.dart';
import '../catalog/search_result_screen.dart';
import '../profile/notifications_screen.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int> onNavigateTab;

  const HomeScreen({super.key, required this.onNavigateTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _promoPageCtrl = PageController();
  int _currentPromoIndex = 0;

  // 4 Kategori MVP sesuai PRD 2.3 (menggantikan 'Custom' di Figma -> 'Mecha')
  static const List<Map<String, String>> _defaultCategories = [
    {'name': 'Mecha', 'slug': 'mecha'},
    {'name': 'Anime', 'slug': 'anime'},
    {'name': 'Heroes', 'slug': 'heroes'},
    {'name': 'Kaiju', 'slug': 'kaiju'},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CatalogProvider>().loadHomeData();
    });
  }

  @override
  void dispose() {
    _promoPageCtrl.dispose();
    super.dispose();
  }

  void _handlePromoTap(PromotionModel promo) {
    final val = (promo.actionValue ?? '').trim();
    if (promo.actionType == 'PRODUCT') {
      final productId = int.tryParse(val);
      if (productId != null && productId > 0) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ProductDetailScreen(productId: productId),
          ),
        );
        return;
      }
    } else if (promo.actionType == 'CATEGORY' && val.isNotEmpty) {
      _openSearch(categorySlug: val, categoryName: val);
      return;
    }
    _openSearch();
  }

  void _openSearch({String? categorySlug, String? categoryName}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SearchResultScreen(
          initialCategorySlug: categorySlug,
          initialCategoryName: categoryName,
        ),
      ),
    );
  }

  Future<void> _handleToggleWishlist(int productId) async {
    final loggedIn = await LoginScreen.requireLogin(context);
    if (!loggedIn || !mounted) return;
    await context.read<WishlistProvider>().toggleWishlist(productId);
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final wishlist = context.watch<WishlistProvider>();
    final unreadNotifs = context.watch<NotificationProvider>().unreadCount;
    final isLoggedIn = context.watch<AuthProvider>().isLoggedIn;

    final displayCategories = catalog.categories.isNotEmpty
        ? catalog.categories.take(4).toList()
        : null;

    return Container(
      decoration: const BoxDecoration(gradient: AppTheme.softBgGradient),
      child: SafeArea(
        child: Column(
          children: [
            // Sticky Header terpisah dari body
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: AppTheme.stickyHeaderDecoration,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    width: 58,
                    height: 58,
                    fit: BoxFit.contain,
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          IconButton(
                            onPressed: () async {
                              final loggedIn =
                                  await LoginScreen.requireLogin(context);
                              if (!loggedIn || !context.mounted) return;
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const NotificationsScreen(),
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.notifications_outlined,
                              size: 27,
                              color: AppTheme.pinkAccent,
                            ),
                          ),
                          if (isLoggedIn && unreadNotifs > 0)
                            Positioned(
                              right: 8,
                              top: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 5, vertical: 1),
                                decoration: const BoxDecoration(
                                  color: AppTheme.pinkAccent,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  unreadNotifs > 9 ? '9+' : '$unreadNotifs',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      IconButton(
                        onPressed: () => _openSearch(),
                        icon: const Icon(
                          Icons.search_rounded,
                          size: 30,
                          color: AppTheme.pinkAccent,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppTheme.pinkAccent,
                onRefresh: () => catalog.loadHomeData(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                // Promo Banner dinamis (F-02) dengan fallback banner existing
                if (catalog.promotions.isEmpty)
                  GestureDetector(
                    onTap: () => _openSearch(),
                    child: Container(
                      height: 150,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppTheme.bannerBg,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            right: 16,
                            top: 16,
                            child: Icon(
                              Icons.auto_awesome_rounded,
                              size: 64,
                              color: Colors.white.withValues(alpha: 0.5),
                            ),
                          ),
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              height: 44,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: AppTheme.pinkAccent,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              alignment: Alignment.center,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 14),
                              child: const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'New Arrivals! Up to 50% Off',
                                  maxLines: 1,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Column(
                    children: [
                      SizedBox(
                        height: 150,
                        child: PageView.builder(
                          controller: _promoPageCtrl,
                          itemCount: catalog.promotions.length,
                          onPageChanged: (idx) =>
                              setState(() => _currentPromoIndex = idx),
                          itemBuilder: (_, idx) {
                            final promo = catalog.promotions[idx];
                            final hasImage = promo.imageUrl != null &&
                                promo.imageUrl!.trim().isNotEmpty;
                            return GestureDetector(
                              onTap: () => _handlePromoTap(promo),
                              child: Container(
                                height: 150,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: AppTheme.bannerBg,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.08),
                                      blurRadius: 6,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      if (hasImage)
                                        Image.network(
                                          promo.imageUrl!,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) => const SizedBox
                                              .shrink(),
                                        ),
                                      if (!hasImage)
                                        Positioned(
                                          right: 16,
                                          top: 16,
                                          child: Icon(
                                            Icons.auto_awesome_rounded,
                                            size: 64,
                                            color: Colors.white
                                                .withValues(alpha: 0.5),
                                          ),
                                        ),
                                      Align(
                                        alignment: Alignment.bottomCenter,
                                        child: Container(
                                          height: 44,
                                          width: double.infinity,
                                          decoration: BoxDecoration(
                                            color: AppTheme.pinkAccent
                                                .withValues(alpha: 0.94),
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          alignment: Alignment.center,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                          ),
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              promo.title,
                                              maxLines: 1,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 18,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      if (catalog.promotions.length > 1) ...[
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            catalog.promotions.length,
                            (idx) {
                              final safeIdx = _currentPromoIndex <
                                      catalog.promotions.length
                                  ? _currentPromoIndex
                                  : 0;
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 3),
                                width: safeIdx == idx ? 18 : 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: safeIdx == idx
                                      ? AppTheme.pinkAccent
                                      : AppTheme.pinkBorder
                                          .withValues(alpha: 0.45),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                const SizedBox(height: 24),

                // Categories Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Categories',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.darkText,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const AllCategoriesScreen(),
                          ),
                        );
                      },
                      child: const Text(
                        'See All',
                        style: TextStyle(
                          color: AppTheme.pinkLink,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // 4 Category Circles matching Figma
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(4, (idx) {
                    final name = displayCategories != null &&
                            idx < displayCategories.length
                        ? displayCategories[idx].name
                        : _defaultCategories[idx]['name']!;
                    final slug = displayCategories != null &&
                            idx < displayCategories.length
                        ? displayCategories[idx].slug
                        : _defaultCategories[idx]['slug']!;
                    final imgUrl = displayCategories != null &&
                            idx < displayCategories.length
                        ? displayCategories[idx].imageUrl
                        : null;

                    return GestureDetector(
                      onTap: () =>
                          _openSearch(categorySlug: slug, categoryName: name),
                      child: Column(
                        children: [
                          Container(
                            width: 68,
                            height: 68,
                            decoration: BoxDecoration(
                              color: AppTheme.categoryCircleBg,
                              shape: BoxShape.circle,
                              border: idx == 0
                                  ? Border.all(
                                      color: AppTheme.pinkAccent,
                                      width: 2.5,
                                    )
                                  : null,
                            ),
                            child: ClipOval(
                              child: imgUrl != null && imgUrl.isNotEmpty
                                  ? Image.network(
                                      imgUrl,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => Icon(
                                        _categoryIcon(name),
                                        color: AppTheme.pinkAccent,
                                        size: 28,
                                      ),
                                    )
                                  : Icon(
                                      _categoryIcon(name),
                                      color: AppTheme.pinkAccent,
                                      size: 28,
                                    ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            name,
                            style: TextStyle(
                              fontSize: 14.5,
                              color: Colors.black.withValues(alpha: 0.6),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 26),

                // Featured Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Featured',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.darkText,
                      ),
                    ),
                    TextButton(
                      onPressed: () => _openSearch(),
                      child: const Text(
                        'Explore',
                        style: TextStyle(
                          color: AppTheme.pinkLink,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Featured Products (Zero Dummy Data: Loading / Error / Empty / API Data)
                if (catalog.isHomeLoading)
                  const SizedBox(
                    height: 220,
                    child: LoadingStateView(message: 'Memuat katalog produk...'),
                  )
                else if (catalog.homeError != null)
                  ErrorStateView(
                    message: catalog.homeError!,
                    onRetry: () => catalog.loadHomeData(),
                  )
                else if (catalog.featuredProducts.isEmpty)
                  EmptyStateView(
                    icon: Icons.inventory_2_outlined,
                    title: 'Belum Ada Produk',
                    subtitle:
                        'Produk unggulan akan tampil di sini setelah Back-End terhubung.',
                    actionLabel: 'Muat Ulang',
                    onAction: () => catalog.loadHomeData(),
                  )
                else
                  SizedBox(
                    height: 245,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: catalog.featuredProducts.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 14),
                      itemBuilder: (context, index) {
                        final product = catalog.featuredProducts[index];
                        return SizedBox(
                          width: 162,
                          child: ProductCard(
                            product: product,
                            isWishlisted: isLoggedIn &&
                                wishlist.isWishlisted(product.id),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      ProductDetailScreen(productId: product.id),
                                ),
                              );
                            },
                            onToggleWishlist: () =>
                                _handleToggleWishlist(product.id),
                          ),
                        );
                      },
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
    );
  }

  IconData _categoryIcon(String name) {
    switch (name.toLowerCase()) {
      case 'mecha':
        return Icons.precision_manufacturing_outlined;
      case 'anime':
        return Icons.auto_awesome_outlined;
      case 'heroes':
        return Icons.shield_outlined;
      case 'kaiju':
        return Icons.pest_control_outlined;
      default:
        return Icons.category_outlined;
    }
  }
}
