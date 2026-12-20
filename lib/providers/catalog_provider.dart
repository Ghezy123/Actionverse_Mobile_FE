import 'package:flutter/foundation.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../models/promotion_model.dart';
import '../services/catalog_service.dart';

class CatalogProvider extends ChangeNotifier {
  final CatalogService _catalogService;

  CatalogProvider(ApiClient client) : _catalogService = CatalogService(client);

  List<CategoryModel> _categories = [];
  List<ProductModel> _featuredProducts = [];
  List<ProductModel> _catalogProducts = [];
  List<PromotionModel> _promotions = [];
  PaginationMeta _meta =
      const PaginationMeta(page: 1, limit: 12, totalItems: 0, totalPages: 1);

  bool _isHomeLoading = false;
  bool _isCatalogLoading = false;
  bool _isLoadingMore = false;
  String? _homeError;
  String? _catalogError;

  // Filter & Sort states
  String _searchQuery = '';
  String? _selectedCategorySlug;
  bool _inStockOnly = false;
  String _sortBy = 'newest'; // newest, price_asc, price_desc

  List<CategoryModel> get categories => _categories;
  List<ProductModel> get featuredProducts => _featuredProducts;
  List<ProductModel> get catalogProducts => _catalogProducts;
  List<PromotionModel> get promotions => _promotions;
  PaginationMeta get meta => _meta;

  bool get isHomeLoading => _isHomeLoading;
  bool get isCatalogLoading => _isCatalogLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get homeError => _homeError;
  String? get catalogError => _catalogError;

  String get searchQuery => _searchQuery;
  String? get selectedCategorySlug => _selectedCategorySlug;
  bool get inStockOnly => _inStockOnly;
  String get sortBy => _sortBy;
  bool get hasMore => _meta.page < _meta.totalPages;

  Future<void> loadHomeData() async {
    _isHomeLoading = true;
    _homeError = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _catalogService.getCategories(),
        _catalogService.getProducts(featured: true, limit: 10),
        _catalogService.getPromotions(),
      ]);
      _categories = results[0] as List<CategoryModel>;
      _featuredProducts = (results[1] as ProductListResult).items;
      _promotions = results[2] as List<PromotionModel>;
    } catch (e) {
      _homeError = e.toString();
    } finally {
      _isHomeLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchProducts({
    String? search,
    String? categorySlug,
    bool? inStockOnly,
    String? sortBy,
    bool resetCategory = false,
  }) async {
    if (search != null) _searchQuery = search;
    if (resetCategory) {
      _selectedCategorySlug = null;
    } else if (categorySlug != null) {
      _selectedCategorySlug = categorySlug;
    }
    if (inStockOnly != null) _inStockOnly = inStockOnly;
    if (sortBy != null) _sortBy = sortBy;

    _isCatalogLoading = true;
    _catalogError = null;
    notifyListeners();

    try {
      final res = await _catalogService.getProducts(
        search: _searchQuery,
        category: _selectedCategorySlug,
        inStock: _inStockOnly,
        sort: _sortBy,
        page: 1,
        limit: 12,
      );
      _catalogProducts = res.items;
      _meta = res.meta;
    } catch (e) {
      _catalogError = e.toString();
    } finally {
      _isCatalogLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreProducts() async {
    if (_isLoadingMore || !hasMore) return;
    _isLoadingMore = true;
    notifyListeners();
    try {
      final res = await _catalogService.getProducts(
        search: _searchQuery,
        category: _selectedCategorySlug,
        inStock: _inStockOnly,
        sort: _sortBy,
        page: _meta.page + 1,
        limit: _meta.limit,
      );
      _catalogProducts = [..._catalogProducts, ...res.items];
      _meta = res.meta;
    } catch (_) {
      // Abaikan error pagination tambahan agar list sebelumnya tetap tampil
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<ProductModel> fetchProductDetail(int id) {
    return _catalogService.getProductDetail(id);
  }
}
