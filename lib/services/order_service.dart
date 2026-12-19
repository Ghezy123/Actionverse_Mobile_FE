import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../core/utils/action_guard.dart';
import '../models/order_model.dart';

class OrderService {
  final ApiClient _client;

  const OrderService(this._client);

  Future<OrderModel> checkout({
    required int addressId,
    required String paymentMethod,
    required String idempotencyKey,
  }) async {
    final res = await _client.post(
      ApiConstants.checkout,
      body: {
        'addressId': addressId,
        'paymentMethod': paymentMethod,
      },
      idempotencyKey: idempotencyKey,
    );
    final data = (res['data'] as Map<String, dynamic>?) ?? res;
    return OrderModel.fromJson(data);
  }

  Future<List<OrderModel>> getOrders() async {
    final res = await _client.get(ApiConstants.orders);
    final raw = (res['data'] as List?) ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(OrderModel.fromJson)
        .toList();
  }

  Future<OrderModel> getOrderDetail(int id) async {
    final res = await _client.get(ApiConstants.orderDetail(id));
    final data = (res['data'] as Map<String, dynamic>?) ?? res;
    return OrderModel.fromJson(data);
  }

  Future<OrderModel> cancelOrder(int id) async {
    final res = await _client.patch(
      ApiConstants.cancelOrder(id),
      idempotencyKey: ActionGuard.generateIdempotencyKey(),
    );
    final data = (res['data'] as Map<String, dynamic>?) ?? res;
    return OrderModel.fromJson(data);
  }
}
