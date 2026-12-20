import 'package:flutter/foundation.dart';
import '../core/network/api_client.dart';
import '../core/utils/action_guard.dart';
import '../models/admin_models.dart';
import '../models/order_model.dart';
import '../models/product_model.dart';
import '../models/promotion_model.dart';
import '../services/admin_service.dart';

class AdminProvider extends ChangeNotifier {
  final AdminService _adminService;
  final ActionGuard _guard = ActionGuard();

  AdminDashboardModel _dashboard = const AdminDashboardModel();
  List<ProductModel> _products = [];
  List<OrderModel> _orders = [];
  List<AdminCustomerModel> _customers = [];
  List<PromotionModel> _promotions = [];

  bool _isLoading = false;
  bool _isMutating = false;
  String? _errorMessage;

  String _stockFilter = 'all'; // all, highest, lowest, out_of_stock
  String _productSearch = '';
  String _orderSearch = '';
  String _customerSearch = '';

  AdminProvider(ApiClient client) : _adminService = AdminService(client);

  AdminDashboardModel get dashboard => _dashboard;
  List<ProductModel> get products => _products;
  List<OrderModel> get orders => _orders;
  List<AdminCustomerModel> get customers => _customers;
  List<PromotionModel> get promotions => _promotions;

  bool get isLoading => _isLoading;
  bool get isMutating => _isMutating;
  String? get errorMessage => _errorMessage;
  String get stockFilter => _stockFilter;

  Future<void> loadDashboard() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _dashboard = await _adminService.getDashboard();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadProducts({String? stockFilter, String? search}) async {
    if (stockFilter != null) _stockFilter = stockFilter;
    if (search != null) _productSearch = search;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _products = await _adminService.getProducts(
        stockFilter: _stockFilter,
        search: _productSearch,
      );
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveProduct(
    Map<String, dynamic> payload, {
    int? editId,
  }) async {
    final result = await _guard.runLocked('admin_save_product', () async {
      _isMutating = true;
      _errorMessage = null;
      notifyListeners();
      try {
        if (editId != null) {
          await _adminService.updateProduct(editId, payload);
        } else {
          await _adminService.createProduct(payload);
        }
        await loadProducts();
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

  Future<bool> deleteProduct(int id) async {
    final result = await _guard.runLocked('admin_del_product_$id', () async {
      _isMutating = true;
      _errorMessage = null;
      notifyListeners();
      try {
        await _adminService.deleteProduct(id);
        _products.removeWhere((p) => p.id == id);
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

  Future<void> loadOrders({String? search}) async {
    if (search != null) _orderSearch = search;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _orders = await _adminService.getOrders(search: _orderSearch);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateOrderStatus(int id, String status) async {
    final result = await _guard.runLocked('admin_order_status_$id', () async {
      _isMutating = true;
      _errorMessage = null;
      notifyListeners();
      try {
        await _adminService.updateOrderStatus(id, status);
        await loadOrders();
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

  Future<void> loadCustomers({String? search}) async {
    if (search != null) _customerSearch = search;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _customers = await _adminService.getCustomers(search: _customerSearch);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ===== Promotions (F-02) =====
  Future<void> loadPromotions() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _promotions = await _adminService.getPromotions();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> savePromotion({
    int? editId,
    required Map<String, String> fields,
    MultipartUploadFile? imageFile,
  }) async {
    final result = await _guard.runLocked('admin_save_promo', () async {
      _isMutating = true;
      _errorMessage = null;
      notifyListeners();
      try {
        if (editId != null) {
          await _adminService.updatePromotion(
            editId,
            fields: fields,
            imageFile: imageFile,
          );
        } else {
          await _adminService.createPromotion(
            fields: fields,
            imageFile: imageFile,
          );
        }
        await loadPromotions();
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

  Future<String?> pushPromotion(int id) async {
    return _guard.runLocked<String?>('admin_push_promo_$id', () async {
      _isMutating = true;
      _errorMessage = null;
      notifyListeners();
      try {
        final msg = await _adminService.pushPromotion(id);
        await loadPromotions();
        return msg;
      } catch (e) {
        _errorMessage = e.toString();
        return null;
      } finally {
        _isMutating = false;
        notifyListeners();
      }
    });
  }

  Future<bool> deletePromotion(int id) async {
    final result = await _guard.runLocked('admin_del_promo_$id', () async {
      _isMutating = true;
      _errorMessage = null;
      notifyListeners();
      try {
        await _adminService.deletePromotion(id);
        _promotions.removeWhere((p) => p.id == id);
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
    _dashboard = const AdminDashboardModel();
    _products = [];
    _orders = [];
    _customers = [];
    _promotions = [];
    _errorMessage = null;
    notifyListeners();
  }
}
