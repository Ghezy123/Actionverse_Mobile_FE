import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import 'api_exception.dart';

/// HTTP REST client terpusat untuk seluruh modul ActionVerse Mobile.
///
/// Menangani:
/// - Injection header `Authorization: Bearer <token>`
/// - Optional `Idempotency-Key` untuk mencegah duplikasi transaksi
/// - Timeout & error jaringan yang aman
/// - Auto-handler `401 Unauthorized` (sesi kedaluwarsa)
class ApiClient {
  final http.Client _httpClient;
  String? _token;
  VoidCallback? onUnauthorized;

  ApiClient({http.Client? httpClient})
      : _httpClient = httpClient ?? http.Client();

  void setToken(String? token) {
    _token = (token != null && token.isNotEmpty) ? token : null;
  }

  String? get token => _token;

  Map<String, String> _buildHeaders({String? idempotencyKey}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    if (idempotencyKey != null && idempotencyKey.isNotEmpty) {
      headers['Idempotency-Key'] = idempotencyKey;
    }
    return headers;
  }

  Uri _buildUri(String path, [Map<String, String>? queryParams]) {
    final base = ApiConstants.baseUrl.endsWith('/')
        ? ApiConstants.baseUrl.substring(0, ApiConstants.baseUrl.length - 1)
        : ApiConstants.baseUrl;
    final cleanPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$base$cleanPath');
    if (queryParams == null || queryParams.isEmpty) return uri;
    return uri.replace(queryParameters: queryParams);
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? queryParams,
  }) async {
    return _sendRequest(
      () => _httpClient.get(
        _buildUri(path, queryParams),
        headers: _buildHeaders(),
      ),
    );
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    String? idempotencyKey,
  }) async {
    return _sendRequest(
      () => _httpClient.post(
        _buildUri(path),
        headers: _buildHeaders(idempotencyKey: idempotencyKey),
        body: body != null ? jsonEncode(body) : null,
      ),
    );
  }

  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
    String? idempotencyKey,
  }) async {
    return _sendRequest(
      () => _httpClient.put(
        _buildUri(path),
        headers: _buildHeaders(idempotencyKey: idempotencyKey),
        body: body != null ? jsonEncode(body) : null,
      ),
    );
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
    String? idempotencyKey,
  }) async {
    return _sendRequest(
      () => _httpClient.patch(
        _buildUri(path),
        headers: _buildHeaders(idempotencyKey: idempotencyKey),
        body: body != null ? jsonEncode(body) : null,
      ),
    );
  }

  Future<Map<String, dynamic>> delete(
    String path, {
    String? idempotencyKey,
  }) async {
    return _sendRequest(
      () => _httpClient.delete(
        _buildUri(path),
        headers: _buildHeaders(idempotencyKey: idempotencyKey),
      ),
    );
  }

  Future<Map<String, dynamic>> _sendRequest(
    Future<http.Response> Function() requestFn,
  ) async {
    try {
      final response = await requestFn().timeout(ApiConstants.requestTimeout);
      Map<String, dynamic> decoded = <String, dynamic>{};

      if (response.body.isNotEmpty) {
        try {
          final parsed = jsonDecode(response.body);
          if (parsed is Map<String, dynamic>) {
            decoded = parsed;
          }
        } catch (_) {
          // Abaikan jika server mengembalikan non-JSON
        }
      }

      if (response.statusCode == 401) {
        onUnauthorized?.call();
        throw ApiException(
          decoded['message']?.toString() ??
              'Sesi berakhir. Silakan login kembali.',
          statusCode: 401,
          isUnauthorized: true,
        );
      }

      final isHttpOk = response.statusCode >= 200 && response.statusCode < 300;
      final isApiSuccess = decoded['success'] != false;

      if (!isHttpOk || !isApiSuccess) {
        throw ApiException(
          decoded['message']?.toString() ??
              'Terjadi kesalahan server (${response.statusCode})',
          statusCode: response.statusCode,
        );
      }

      return decoded;
    } on TimeoutException {
      throw const ApiException(
        'Koneksi ke server timeout. Periksa jaringan Anda dan coba lagi.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Tidak dapat terhubung ke server. Pastikan koneksi internet aktif.',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Gagal memproses permintaan: $e');
    }
  }
}
