import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../core/utils/action_guard.dart';
import '../models/custom_request_model.dart';

class CustomRequestService {
  final ApiClient _client;

  const CustomRequestService(this._client);

  Future<List<CustomRequestModel>> getMyRequests({String? status}) async {
    final query = <String, String>{};
    if (status != null && status.isNotEmpty && status != 'ALL') {
      query['status'] = status;
    }
    final res = await _client.get(
      ApiConstants.customRequests,
      queryParams: query.isEmpty ? null : query,
    );
    final raw = (res['data'] as List?) ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(CustomRequestModel.fromJson)
        .toList();
  }

  Future<CustomRequestModel> getDetail(int id) async {
    final res = await _client.get(ApiConstants.customRequestDetail(id));
    final data = (res['data'] as Map<String, dynamic>?) ?? res;
    return CustomRequestModel.fromJson(data);
  }

  Future<CustomRequestModel> createRequest({
    required String title,
    required String categoryName,
    required String scaleSize,
    required String finishType,
    int? budgetEstimate,
    required String description,
    List<MultipartUploadFile> images = const [],
  }) async {
    final fields = <String, String>{
      'title': title.trim(),
      'categoryName': categoryName.trim(),
      'scaleSize': scaleSize.trim(),
      'finishType': finishType,
      'description': description.trim(),
      if (budgetEstimate != null) 'budgetEstimate': budgetEstimate.toString(),
    };

    final res = await _client.multipartPost(
      ApiConstants.customRequests,
      fields: fields,
      files: images,
      idempotencyKey: ActionGuard.generateIdempotencyKey(),
    );
    final data = (res['data'] as Map<String, dynamic>?) ?? res;
    return CustomRequestModel.fromJson(data);
  }

  Future<CustomRequestModel> respondRequest(int id, String action) async {
    final res = await _client.patch(
      ApiConstants.customRequestRespond(id),
      body: {'action': action},
    );
    final data = (res['data'] as Map<String, dynamic>?) ?? res;
    return CustomRequestModel.fromJson(data);
  }

  Future<List<CustomRequestModel>> getAdminRequests({
    String? status,
    String? search,
  }) async {
    final query = <String, String>{};
    if (status != null && status.isNotEmpty && status != 'ALL') {
      query['status'] = status;
    }
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }
    final res = await _client.get(
      ApiConstants.adminCustomRequests,
      queryParams: query.isEmpty ? null : query,
    );
    final raw = (res['data'] as List?) ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(CustomRequestModel.fromJson)
        .toList();
  }

  Future<CustomRequestModel> adminUpdateRequest(
    int id, {
    required String status,
    int? quotedPrice,
    String? adminNote,
  }) async {
    final body = <String, dynamic>{
      'status': status,
      if (quotedPrice != null) 'quotedPrice': quotedPrice,
      if (adminNote != null) 'adminNote': adminNote.trim(),
    };
    final res = await _client.patch(
      ApiConstants.adminCustomRequestDetail(id),
      body: body,
    );
    final data = (res['data'] as Map<String, dynamic>?) ?? res;
    return CustomRequestModel.fromJson(data);
  }
}
