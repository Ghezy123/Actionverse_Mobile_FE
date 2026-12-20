import 'package:flutter/foundation.dart';
import '../core/network/api_client.dart';
import '../core/utils/action_guard.dart';
import '../models/address_model.dart';
import '../models/order_model.dart';
import '../services/address_service.dart';
import '../services/order_service.dart';

class OrderProvider extends ChangeNotifier {
  final AddressService _addressService;
  final OrderService _orderService;
  final ActionGuard _guard = ActionGuard();

  List<AddressModel> _addresses = [];
  List<OrderModel> _orders = [];

  bool _isAddressesLoading = false;
  bool _isOrdersLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  // Idempotency key untuk sesi checkout aktif agar spam click / retry tidak membuat order ganda
  String? _pendingCheckoutKey;

  OrderProvider(ApiClient client)
      : _addressService = AddressService(client),
        _orderService = OrderService(client);

  List<AddressModel> get addresses => _addresses;
  List<OrderModel> get orders => _orders;
  bool get isAddressesLoading => _isAddressesLoading;
  bool get isOrdersLoading => _isOrdersLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  AddressModel? get defaultAddress {
    if (_addresses.isEmpty) return null;
    final defaults = _addresses.where((a) => a.isDefault).toList();
    return defaults.isNotEmpty ? defaults.first : _addresses.first;
  }

  void prepareCheckoutSession() {
    _pendingCheckoutKey ??= ActionGuard.generateIdempotencyKey();
  }

  Future<void> loadAddresses() async {
    _isAddressesLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _addresses = await _addressService.getAddresses();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isAddressesLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveAddress(AddressModel address, {int? editId}) async {
    final result = await _guard.runLocked('save_address', () async {
      _isSubmitting = true;
      _errorMessage = null;
      notifyListeners();
      try {
        if (editId != null) {
          await _addressService.updateAddress(editId, address);
        } else {
          await _addressService.createAddress(address);
        }
        _addresses = await _addressService.getAddresses();
        return true;
      } catch (e) {
        _errorMessage = e.toString();
        return false;
      } finally {
        _isSubmitting = false;
        notifyListeners();
      }
    });
    return result ?? false;
  }

  Future<bool> deleteAddress(int id) async {
    final result = await _guard.runLocked('del_address_$id', () async {
      _isSubmitting = true;
      _errorMessage = null;
      notifyListeners();
      try {
        await _addressService.deleteAddress(id);
        _addresses = await _addressService.getAddresses();
        return true;
      } catch (e) {
        _errorMessage = e.toString();
        return false;
      } finally {
        _isSubmitting = false;
        notifyListeners();
      }
    });
    return result ?? false;
  }

  Future<OrderModel?> placeOrder({
    required int addressId,
    required String paymentMethod,
  }) async {
    return _guard.runLocked<OrderModel?>('checkout_place_order', () async {
      _isSubmitting = true;
      _errorMessage = null;
      notifyListeners();
      try {
        final key =
            _pendingCheckoutKey ?? ActionGuard.generateIdempotencyKey();
        _pendingCheckoutKey = key;
        final order = await _orderService.checkout(
          addressId: addressId,
          paymentMethod: paymentMethod,
          idempotencyKey: key,
        );
        // Reset key setelah checkout berhasil agar transaksi berikutnya dapat key baru
        _pendingCheckoutKey = null;
        return order;
      } catch (e) {
        _errorMessage = e.toString();
        return null;
      } finally {
        _isSubmitting = false;
        notifyListeners();
      }
    });
  }

  Future<void> loadOrders() async {
    _isOrdersLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _orders = await _orderService.getOrders();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isOrdersLoading = false;
      notifyListeners();
    }
  }

  Future<OrderModel> fetchOrderDetail(int id) {
    return _orderService.getOrderDetail(id);
  }

  Future<bool> cancelOrder(int id) async {
    final result = await _guard.runLocked('cancel_order_$id', () async {
      _isSubmitting = true;
      _errorMessage = null;
      notifyListeners();
      try {
        await _orderService.cancelOrder(id);
        await loadOrders();
        return true;
      } catch (e) {
        _errorMessage = e.toString();
        return false;
      } finally {
        _isSubmitting = false;
        notifyListeners();
      }
    });
    return result ?? false;
  }

  void clear() {
    _addresses = [];
    _orders = [];
    _pendingCheckoutKey = null;
    _errorMessage = null;
    notifyListeners();
  }
}
