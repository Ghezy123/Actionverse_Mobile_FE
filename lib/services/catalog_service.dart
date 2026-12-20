import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../models/promotion_model.dart';

class ProductListResult {
  final List<ProductModel> items;
  final PaginationMeta meta;

  const ProductListResult({required this.items, required this.meta});
}

class CatalogService {
  final ApiClient _client;

  const CatalogService(this._client);

  Future<List<CategoryModel>> getCategories() async {
    final res = await _client.get(ApiConstants.categories);
    final raw = (res['data'] as List?) ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(CategoryModel.fromJson)
        .toList();
  }

  Future<ProductListResult> getProducts({
    String? search,
    String? category,
    bool? inStock,
    bool? featured,
    String? sort,
    int page = 1,
    int limit = 12,
  }) async {
    final query = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }
    if (category != null && category.trim().isNotEmpty) {
      query['category'] = category.trim();
    }
    if (inStock == true) {
      query['inStock'] = 'true';
    }
    if (featured == true) {
      query['featured'] = 'true';
    }
    if (sort != null && sort.isNotEmpty) {
      query['sort'] = sort;
    }

    final res = await _client.get(ApiConstants.products, queryParams: query);
    final raw = (res['data'] as List?) ?? const [];
    final items = raw
        .whereType<Map<String, dynamic>>()
        .map(ProductModel.fromJson)
        .toList();

    final metaJson = res['meta'] as Map<String, dynamic>?;
    final meta = metaJson != null
        ? PaginationMeta.fromJson(metaJson)
        : PaginationMeta(
            page: page,
            limit: limit,
            totalItems: items.length,
            totalPages: 1,
          );

    return ProductListResult(items: items, meta: meta);
  }

  Future<List<PromotionModel>> getPromotions() async {
    try {
      final res = await _client.get(ApiConstants.promotions);
      final raw = (res['data'] as List?) ?? const [];
      return raw
          .whereType<Map<String, dynamic>>()
          .map(PromotionModel.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<ProductModel> getProductDetail(int id) async {
    final res = await _client.get(ApiConstants.productDetail(id));
    final data = (res['data'] as Map<String, dynamic>?) ?? res;
    return ProductModel.fromJson(data);
  }
}
