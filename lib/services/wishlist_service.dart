import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/wishlist_model.dart';

class WishlistService {
  final ApiClient _client;

  const WishlistService(this._client);

  Future<List<WishlistItemModel>> getWishlists({bool inStockOnly = false}) async {
    final res = await _client.get(
      ApiConstants.wishlists,
      queryParams: inStockOnly ? {'inStock': 'true'} : null,
    );
    final raw = (res['data'] as List?) ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(WishlistItemModel.fromJson)
        .toList();
  }

  Future<void> toggleWishlist(int productId) async {
    await _client.post(
      ApiConstants.wishlists,
      body: {'productId': productId},
    );
  }

  Future<void> removeWishlist(int productId) async {
    await _client.delete(ApiConstants.wishlistDelete(productId));
  }
}
