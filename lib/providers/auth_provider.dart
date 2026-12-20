import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/network/api_client.dart';
import '../core/utils/action_guard.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firebase_messaging_service.dart';

class AuthProvider extends ChangeNotifier {
  static const String _tokenKey = 'actionverse_jwt_token';
  static const String _isGoogleKey = 'actionverse_is_google_login';

  final ApiClient _apiClient;
  final AuthService _authService;
  final ActionGuard _guard = ActionGuard();

  UserModel? _user;
  bool _isGoogleSignIn = false;
  bool _isRestoring = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  AuthProvider(this._apiClient) : _authService = AuthService(_apiClient) {
    _apiClient.onUnauthorized = handleUnauthorized;
  }

  UserModel? get user => _user;
  bool get isGoogleSignIn => _isGoogleSignIn;
  bool get isLoggedIn => _user != null && _apiClient.token != null;
  bool get isAdmin => (_user?.role ?? '').toUpperCase() == 'ADMIN';
  bool get isRestoring => _isRestoring;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> restoreSession() async {
    _isRestoring = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedToken = prefs.getString(_tokenKey);
      if (savedToken != null && savedToken.isNotEmpty) {
        _apiClient.setToken(savedToken);
        _isGoogleSignIn = prefs.getBool(_isGoogleKey) ?? false;
        _user = await _authService.getMe();
        _syncFcmToken();
      }
    } catch (_) {
      await _clearSession();
    } finally {
      _isRestoring = false;
      notifyListeners();
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    final result = await _guard.runLocked('auth_login', () async {
      _isSubmitting = true;
      _errorMessage = null;
      notifyListeners();
      try {
        final res = await _authService.login(email: email, password: password);
        await _persistSession(res.token, res.user, isGoogle: false);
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

  Future<bool> loginWithGoogle({required String idToken}) async {
    final result = await _guard.runLocked('auth_google', () async {
      _isSubmitting = true;
      _errorMessage = null;
      notifyListeners();
      try {
        final res = await _authService.loginWithGoogle(idToken: idToken);
        await _persistSession(res.token, res.user, isGoogle: true);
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

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final result = await _guard.runLocked('auth_register', () async {
      _isSubmitting = true;
      _errorMessage = null;
      notifyListeners();
      try {
        final res = await _authService.register(
          name: name,
          email: email,
          password: password,
        );
        await _persistSession(res.token, res.user, isGoogle: false);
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

  Future<bool> updateProfile({
    required String name,
    String? phone,
  }) async {
    final result = await _guard.runLocked('auth_update_profile', () async {
      _isSubmitting = true;
      _errorMessage = null;
      notifyListeners();
      try {
        _user = await _authService.updateProfile(name: name, phone: phone);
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

  Future<bool> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    final result = await _guard.runLocked('auth_change_password', () async {
      _isSubmitting = true;
      _errorMessage = null;
      notifyListeners();
      try {
        await _authService.changePassword(
          oldPassword: oldPassword,
          newPassword: newPassword,
        );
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

  Future<bool> uploadAvatar(MultipartUploadFile file) async {
    final result = await _guard.runLocked('auth_upload_avatar', () async {
      _isSubmitting = true;
      _errorMessage = null;
      notifyListeners();
      try {
        _user = await _authService.uploadAvatar(file);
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

  Future<bool> deleteAvatar() async {
    final result = await _guard.runLocked('auth_delete_avatar', () async {
      _isSubmitting = true;
      _errorMessage = null;
      notifyListeners();
      try {
        _user = await _authService.deleteAvatar();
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

  Future<void> _syncFcmToken() async {
    final token = FirebaseMessagingService.fcmToken;
    if (token != null && token.isNotEmpty && _apiClient.token != null) {
      await _authService.updateFcmToken(token);
    }
  }

  Future<void> logout() async {
    await _guard.runLocked('auth_logout', () async {
      await _authService.updateFcmToken(null);
      await _authService.logout();
      await _clearSession();
      notifyListeners();
    });
  }

  Future<void> handleUnauthorized() async {
    await _clearSession();
    notifyListeners();
  }

  Future<void> _persistSession(
    String token,
    UserModel user, {
    bool isGoogle = false,
  }) async {
    _apiClient.setToken(token);
    _user = user;
    _isGoogleSignIn = isGoogle;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setBool(_isGoogleKey, isGoogle);
    _syncFcmToken();
  }

  Future<void> _clearSession() async {
    _apiClient.setToken(null);
    _user = null;
    _isGoogleSignIn = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_isGoogleKey);
  }
}
