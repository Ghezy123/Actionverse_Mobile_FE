import 'package:flutter/foundation.dart';
import '../core/network/api_client.dart';
import '../core/utils/action_guard.dart';
import '../models/cart_model.dart';
import '../services/cart_service.dart';

class CartProvider extends ChangeNotifier {
  final CartService _cartService;
  final ActionGuard _guard = ActionGuard();

  CartSummaryModel _cart = const CartSummaryModel();
  bool _isLoading = false;
  bool _isMutating = false;
  String? _errorMessage;

  CartProvider(ApiClient client) : _cartService = CartService(client);

  CartSummaryModel get cart => _cart;
  List<CartItemModel> get items => _cart.items;
  bool get isLoading => _isLoading;
  bool get isMutating => _isMutating;
  String? get errorMessage => _errorMessage;

  Future<void> loadCart() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _cart = await _cartService.getCart();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addToCart({
    required int productId,
    required int variantId,
    int quantity = 1,
  }) async {
    final result = await _guard.runLocked(
      'add_cart_${productId}_$variantId',
      () async {
        _isMutating = true;
        _errorMessage = null;
        notifyListeners();
        try {
          await _cartService.addToCart(
            productId: productId,
            variantId: variantId,
            quantity: quantity,
          );
          _cart = await _cartService.getCart();
          return true;
        } catch (e) {
          _errorMessage = e.toString();
          return false;
        } finally {
          _isMutating = false;
          notifyListeners();
        }
      },
    );
    return result ?? false;
  }

  Future<bool> updateQuantity({
    required CartItemModel item,
    required int newQuantity,
  }) async {
    if (newQuantity < 1 || newQuantity > item.availableStock) {
      return false;
    }
    final result = await _guard.runLocked('cart_qty_${item.id}', () async {
      _isMutating = true;
      _errorMessage = null;
      notifyListeners();
      try {
        await _cartService.updateQuantity(
          itemId: item.id,
          quantity: newQuantity,
        );
        _cart = await _cartService.getCart();
        return true;
      } catch (e) {
        _errorMessage = e.toString();
        return false;
      } finally {
        _isMutating = false;
        notifyListeners();
      }
    });
    return result ?? false;
  }

  Future<bool> removeItem(int itemId) async {
    final result = await _guard.runLocked('cart_del_$itemId', () async {
      _isMutating = true;
      _errorMessage = null;
      notifyListeners();
      try {
        await _cartService.removeItem(itemId);
        _cart = await _cartService.getCart();
        return true;
      } catch (e) {
        _errorMessage = e.toString();
        return false;
      } finally {
        _isMutating = false;
        notifyListeners();
      }
    });
    return result ?? false;
  }

  void clear() {
    _cart = const CartSummaryModel();
    _errorMessage = null;
    notifyListeners();
  }
}
