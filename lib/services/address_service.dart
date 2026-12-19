import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../core/utils/action_guard.dart';
import '../models/address_model.dart';

class AddressService {
  final ApiClient _client;

  const AddressService(this._client);

  Future<List<AddressModel>> getAddresses() async {
    final res = await _client.get(ApiConstants.addresses);
    final raw = (res['data'] as List?) ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(AddressModel.fromJson)
        .toList();
  }

  Future<AddressModel> createAddress(AddressModel address) async {
    final res = await _client.post(
      ApiConstants.addresses,
      body: address.toPayload(),
      idempotencyKey: ActionGuard.generateIdempotencyKey(),
    );
    final data = (res['data'] as Map<String, dynamic>?) ?? res;
    return AddressModel.fromJson(data);
  }

  Future<AddressModel> updateAddress(int id, AddressModel address) async {
    final res = await _client.put(
      ApiConstants.addressDetail(id),
      body: address.toPayload(),
    );
    final data = (res['data'] as Map<String, dynamic>?) ?? res;
    return AddressModel.fromJson(data);
  }

  Future<void> deleteAddress(int id) async {
    await _client.delete(ApiConstants.addressDetail(id));
  }
}
