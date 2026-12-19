import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../core/utils/action_guard.dart';
import '../models/cart_model.dart';

class CartService {
  final ApiClient _client;

  const CartService(this._client);

  Future<CartSummaryModel> getCart() async {
    final res = await _client.get(ApiConstants.cart);
    final data = (res['data'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    return CartSummaryModel.fromJson(data);
  }

  Future<void> addToCart({
    required int productId,
    required int variantId,
    int quantity = 1,
  }) async {
    await _client.post(
      ApiConstants.cart,
      body: {
        'productId': productId,
        'variantId': variantId,
        'quantity': quantity,
      },
      idempotencyKey: ActionGuard.generateIdempotencyKey(),
    );
  }

  Future<void> updateQuantity({
    required int itemId,
    required int quantity,
  }) async {
    await _client.patch(
      ApiConstants.cartItem(itemId),
      body: {'quantity': quantity},
    );
  }

  Future<void> removeItem(int itemId) async {
    await _client.delete(ApiConstants.cartItem(itemId));
  }
}
