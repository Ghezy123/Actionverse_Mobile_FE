import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../core/utils/action_guard.dart';
import '../models/admin_models.dart';
import '../models/order_model.dart';
import '../models/product_model.dart';
import '../models/promotion_model.dart';

class AdminService {
  final ApiClient _client;

  const AdminService(this._client);

  Future<AdminDashboardModel> getDashboard() async {
    final res = await _client.get(ApiConstants.adminDashboard);
    final data = (res['data'] as Map<String, dynamic>?) ?? res;
    return AdminDashboardModel.fromJson(data);
  }

  Future<List<ProductModel>> getProducts({
    String stockFilter = 'all',
    String? search,
  }) async {
    final query = <String, String>{'stockFilter': stockFilter};
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }
    final res =
        await _client.get(ApiConstants.adminProducts, queryParams: query);
    final raw = (res['data'] as List?) ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(ProductModel.fromJson)
        .toList();
  }

  Future<ProductModel> createProduct(Map<String, dynamic> payload) async {
    final res = await _client.post(
      ApiConstants.adminProducts,
      body: payload,
      idempotencyKey: ActionGuard.generateIdempotencyKey(),
    );
    final data = (res['data'] as Map<String, dynamic>?) ?? res;
    return ProductModel.fromJson(data);
  }

  Future<ProductModel> updateProduct(
    int id,
    Map<String, dynamic> payload,
  ) async {
    final res = await _client.put(
      ApiConstants.adminProductDetail(id),
      body: payload,
    );
    final data = (res['data'] as Map<String, dynamic>?) ?? res;
    return ProductModel.fromJson(data);
  }

  Future<void> deleteProduct(int id) async {
    await _client.delete(ApiConstants.adminProductDetail(id));
  }

  Future<List<OrderModel>> getOrders({String? search, String? status}) async {
    final query = <String, String>{};
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }
    if (status != null && status.isNotEmpty) {
      query['status'] = status;
    }
    final res = await _client.get(
      ApiConstants.adminOrders,
      queryParams: query.isEmpty ? null : query,
    );
    final raw = (res['data'] as List?) ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(OrderModel.fromJson)
        .toList();
  }

  Future<OrderModel> updateOrderStatus(int id, String status) async {
    final res = await _client.patch(
      ApiConstants.adminOrderStatus(id),
      body: {'status': status},
    );
    final data = (res['data'] as Map<String, dynamic>?) ?? res;
    return OrderModel.fromJson(data);
  }

  Future<List<AdminCustomerModel>> getCustomers({String? search}) async {
    final query = (search != null && search.trim().isNotEmpty)
        ? {'search': search.trim()}
        : null;
    final res =
        await _client.get(ApiConstants.adminCustomers, queryParams: query);
    final raw = (res['data'] as List?) ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(AdminCustomerModel.fromJson)
        .toList();
  }

  // ===== Promotions (F-02) =====
  Future<List<PromotionModel>> getPromotions() async {
    final res = await _client.get(ApiConstants.adminPromotions);
    final raw = (res['data'] as List?) ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(PromotionModel.fromJson)
        .toList();
  }

  Future<PromotionModel> createPromotion({
    required Map<String, String> fields,
    MultipartUploadFile? imageFile,
  }) async {
    final res = await _client.multipartPost(
      ApiConstants.adminPromotions,
      fields: fields,
      files: imageFile != null ? [imageFile] : const [],
      idempotencyKey: ActionGuard.generateIdempotencyKey(),
    );
    final data = (res['data'] as Map<String, dynamic>?) ?? res;
    return PromotionModel.fromJson(data);
  }

  Future<PromotionModel> updatePromotion(
    int id, {
    required Map<String, String> fields,
    MultipartUploadFile? imageFile,
  }) async {
    final res = await _client.multipartPost(
      ApiConstants.adminPromotionDetail(id),
      method: 'PUT',
      fields: fields,
      files: imageFile != null ? [imageFile] : const [],
    );
    final data = (res['data'] as Map<String, dynamic>?) ?? res;
    return PromotionModel.fromJson(data);
  }

  Future<String> pushPromotion(int id) async {
    final res = await _client.post(ApiConstants.adminPromotionPush(id));
    return res['message']?.toString() ?? 'Notifikasi promo berhasil diproses.';
  }

  Future<void> deletePromotion(int id) async {
    await _client.delete(ApiConstants.adminPromotionDetail(id));
  }
}
