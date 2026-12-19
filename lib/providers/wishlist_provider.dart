import 'package:flutter/foundation.dart';
import '../core/network/api_client.dart';
import '../core/utils/action_guard.dart';
import '../models/wishlist_model.dart';
import '../services/wishlist_service.dart';

class WishlistProvider extends ChangeNotifier {
  final WishlistService _wishlistService;
  final ActionGuard _guard = ActionGuard();

  List<WishlistItemModel> _items = [];
  bool _isLoading = false;
  bool _inStockOnly = false;
  String? _errorMessage;

  WishlistProvider(ApiClient client)
      : _wishlistService = WishlistService(client);

  List<WishlistItemModel> get items => _items;
  bool get isLoading => _isLoading;
  bool get inStockOnly => _inStockOnly;
  String? get errorMessage => _errorMessage;

  bool isWishlisted(int productId) =>
      _items.any((item) => item.productId == productId);

  Future<void> loadWishlists({bool? inStockOnly}) async {
    if (inStockOnly != null) _inStockOnly = inStockOnly;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _items = await _wishlistService.getWishlists(inStockOnly: _inStockOnly);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> toggleWishlist(int productId) async {
    final result = await _guard.runLocked('wishlist_$productId', () async {
      try {
        await _wishlistService.toggleWishlist(productId);
        await loadWishlists();
        return true;
      } catch (e) {
        _errorMessage = e.toString();
        notifyListeners();
        return false;
      }
    });
    return result ?? false;
  }

  Future<bool> removeWishlist(int productId) async {
    final result = await _guard.runLocked('wishlist_del_$productId', () async {
      try {
        await _wishlistService.removeWishlist(productId);
        _items.removeWhere((item) => item.productId == productId);
        notifyListeners();
        return true;
      } catch (e) {
        _errorMessage = e.toString();
        notifyListeners();
        return false;
      }
    });
    return result ?? false;
  }

  void clear() {
    _items = [];
    _errorMessage = null;
    notifyListeners();
  }
}
