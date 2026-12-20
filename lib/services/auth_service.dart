import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../core/utils/action_guard.dart';
import '../models/user_model.dart';

class AuthResponse {
  final String token;
  final UserModel user;

  const AuthResponse({required this.token, required this.user});
}

class AuthService {
  final ApiClient _client;

  const AuthService(this._client);

  Future<AuthResponse> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final res = await _client.post(
      ApiConstants.register,
      body: {
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'password': password,
      },
      idempotencyKey: ActionGuard.generateIdempotencyKey(),
    );
    final data = (res['data'] as Map<String, dynamic>?) ?? res;
    final token = data['token']?.toString() ?? '';
    final userJson =
        (data['user'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    return AuthResponse(token: token, user: UserModel.fromJson(userJson));
  }

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final res = await _client.post(
      ApiConstants.login,
      body: {
        'email': email.trim().toLowerCase(),
        'password': password,
      },
    );
    final data = (res['data'] as Map<String, dynamic>?) ?? res;
    final token = data['token']?.toString() ?? '';
    final userJson =
        (data['user'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    return AuthResponse(token: token, user: UserModel.fromJson(userJson));
  }

  Future<AuthResponse> loginWithGoogle({required String idToken}) async {
    final res = await _client.post(
      ApiConstants.googleLogin,
      body: {'idToken': idToken},
    );
    final data = (res['data'] as Map<String, dynamic>?) ?? res;
    final token = data['token']?.toString() ?? '';
    final userJson =
        (data['user'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    return AuthResponse(token: token, user: UserModel.fromJson(userJson));
  }

  Future<void> logout() async {
    try {
      await _client.post(ApiConstants.logout);
    } catch (_) {
      // Logout lokal tetap berjalan meskipun server tidak terjangkau
    }
  }

  Future<UserModel> getMe() async {
    final res = await _client.get(ApiConstants.me);
    final data = (res['data'] as Map<String, dynamic>?) ?? res;
    final userJson = (data['user'] as Map<String, dynamic>?) ?? data;
    return UserModel.fromJson(userJson);
  }

  Future<UserModel> updateProfile({
    required String name,
    String? phone,
  }) async {
    final res = await _client.put(
      ApiConstants.profile,
      body: {
        'name': name.trim(),
        if (phone != null) 'phone': phone.trim(),
      },
    );
    final data = (res['data'] as Map<String, dynamic>?) ?? res;
    final userJson = (data['user'] as Map<String, dynamic>?) ?? data;
    return UserModel.fromJson(userJson);
  }

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    await _client.put(
      ApiConstants.changePassword,
      body: {
        'oldPassword': oldPassword,
        'newPassword': newPassword,
      },
    );
  }

  Future<UserModel> uploadAvatar(MultipartUploadFile file) async {
    final res = await _client.multipartPost(
      ApiConstants.profileAvatar,
      files: [file],
      idempotencyKey: ActionGuard.generateIdempotencyKey(),
    );
    final data = (res['data'] as Map<String, dynamic>?) ?? res;
    final userJson = (data['user'] as Map<String, dynamic>?) ?? data;
    return UserModel.fromJson(userJson);
  }

  Future<UserModel> deleteAvatar() async {
    final res = await _client.delete(ApiConstants.profileAvatar);
    final data = (res['data'] as Map<String, dynamic>?) ?? res;
    final userJson = (data['user'] as Map<String, dynamic>?) ?? data;
    return UserModel.fromJson(userJson);
  }

  Future<void> updateFcmToken(String? fcmToken) async {
    try {
      await _client.post(
        ApiConstants.fcmToken,
        body: {'fcmToken': fcmToken},
      );
    } catch (_) {
      // Jangan menghalangi login/logout jika sinkronisasi FCM token gagal
    }
  }
}
