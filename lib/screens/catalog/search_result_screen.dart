import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../widgets/app_page_header.dart';
import '../../widgets/product_card.dart';
import '../../widgets/state_views.dart';
import '../auth/login_screen.dart';
import 'product_detail_screen.dart';

class SearchResultScreen extends StatefulWidget {
  final String? initialCategorySlug;
  final String? initialCategoryName;

  const SearchResultScreen({
    super.key,
    this.initialCategorySlug,
    this.initialCategoryName,
  });

  @override
  State<SearchResultScreen> createState() => _SearchResultScreenState();
}

class _SearchResultScreenState extends State<SearchResultScreen> {
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CatalogProvider>().searchProducts(
            search: '',
            categorySlug: widget.initialCategorySlug,
            resetCategory: widget.initialCategorySlug == null,
          );
    });
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 180) {
      context.read<CatalogProvider>().loadMoreProducts();
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      context.read<CatalogProvider>().searchProducts(search: value);
    });
  }

  Future<void> _openFilterSheet() async {
    final catalog = context.read<CatalogProvider>();
    String? tempCategory = catalog.selectedCategorySlug;
    bool tempInStock = catalog.inStockOnly;

    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 26),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Filter Produk',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Kategori',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Semua'),
                      selected: tempCategory == null,
                      onSelected: (_) =>
                          setSheetState(() => tempCategory = null),
                    ),
                    ...catalog.categories.map(
                      (c) => ChoiceChip(
                        label: Text(c.name),
                        selected: tempCategory == c.slug,
                        onSelected: (_) =>
                            setSheetState(() => tempCategory = c.slug),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Hanya stok tersedia (In Stock)'),
                  activeThumbColor: AppTheme.pinkAccent,
                  value: tempInStock,
                  onChanged: (v) => setSheetState(() => tempInStock = v),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.pinkAccent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      catalog.searchProducts(
                        categorySlug: tempCategory,
                        resetCategory: tempCategory == null,
                        inStockOnly: tempInStock,
                      );
                    },
                    child: const Text('Terapkan Filter'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _openSortSheet() async {
    final catalog = context.read<CatalogProvider>();
    final options = [
      {'value': 'newest', 'label': 'Terbaru'},
      {'value': 'price_asc', 'label': 'Harga Terendah'},
      {'value': 'price_desc', 'label': 'Harga Tertinggi'},
    ];

    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Urutkan Produk',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            ...options.map(
              (opt) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(opt['label']!),
                trailing: catalog.sortBy == opt['value']
                    ? const Icon(Icons.check_circle, color: AppTheme.pinkAccent)
                    : null,
                onTap: () {
                  Navigator.pop(ctx);
                  catalog.searchProducts(sortBy: opt['value']);
                },
              ),
            ),
          ],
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
    final isLoggedIn = context.watch<AuthProvider>().isLoggedIn;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.softBgGradient),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              AppPageHeader(
                title: widget.initialCategoryName ?? 'Search Result',
              ),

              // Search Bar matching Figma
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: _onSearchChanged,
                    onSubmitted: (v) => catalog.searchProducts(search: v),
                    decoration: InputDecoration(
                      hintText: 'Cari action figure...',
                      hintStyle: TextStyle(
                        color: Colors.black.withValues(alpha: 0.35),
                        fontSize: 15.5,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AppTheme.mutedText,
                      ),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close, size: 18),
                              onPressed: () {
                                _searchCtrl.clear();
                                catalog.searchProducts(search: '');
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 11),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Filter (#E6808D) & Sort (white) buttons matching Figma
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: ElevatedButton.icon(
                          onPressed: _openFilterSheet,
                          icon: const Icon(Icons.tune_rounded, size: 18),
                          label: const Text('Filter'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.pinkAccent,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: ElevatedButton.icon(
                          onPressed: _openSortSheet,
                          icon: const Icon(Icons.sort_rounded, size: 18),
                          label: const Text('Sort'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppTheme.pinkAccent,
                            elevation: 1,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Product Grid
              Expanded(
                child: catalog.isCatalogLoading
                    ? const LoadingStateView(message: 'Mencari produk...')
                    : catalog.catalogError != null
                        ? ErrorStateView(
                            message: catalog.catalogError!,
                            onRetry: () => catalog.searchProducts(),
                          )
                        : catalog.catalogProducts.isEmpty
                            ? EmptyStateView(
                                icon: Icons.search_off_rounded,
                                title: 'Produk Tidak Ditemukan',
                                subtitle:
                                    'Coba kata kunci lain atau reset filter pencarian Anda.',
                                actionLabel: 'Reset Filter',
                                onAction: () {
                                  _searchCtrl.clear();
                                  catalog.searchProducts(
                                    search: '',
                                    resetCategory: true,
                                    inStockOnly: false,
                                    sortBy: 'newest',
                                  );
                                },
                              )
                            : GridView.builder(
                                controller: _scrollCtrl,
                                padding:
                                    const EdgeInsets.fromLTRB(20, 4, 20, 24),
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 14,
                                  mainAxisSpacing: 14,
                                  childAspectRatio: 0.62,
                                ),
                                itemCount: catalog.catalogProducts.length +
                                    (catalog.isLoadingMore ? 1 : 0),
                                itemBuilder: (context, index) {
                                  if (index >= catalog.catalogProducts.length) {
                                    return const Center(
                                      child: CircularProgressIndicator(
                                        color: AppTheme.pinkAccent,
                                      ),
                                    );
                                  }
                                  final product =
                                      catalog.catalogProducts[index];
                                  return ProductCard(
                                    product: product,
                                    isWishlisted: isLoggedIn &&
                                        wishlist.isWishlisted(product.id),
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => ProductDetailScreen(
                                            productId: product.id,
                                          ),
                                        ),
                                      );
                                    },
                                    onToggleWishlist: () =>
                                        _handleToggleWishlist(product.id),
                                  );
                                },
                              ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
