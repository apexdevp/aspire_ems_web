// lib/core/network/dio_client.dart
//
// Single shared Dio instance for all feature repositories.
//   - Reads base URL from app_config (compile-time or env)
//   - Injects "Authorization: Bearer <jwt>" from FlutterSecureStorage
//   - Retries once on 401 by calling /auth/refresh
//   - Surfaces { success, message, data, errors } envelopes via a logger
//
// Usage:
//   final dio = await DioClient.create(secureStorage: storage);
//   final repo = EnquiryRepository(dio);

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../config/app_config.dart';

class DioClient {
  // Use AppConfig keys so we read the SAME tokens SessionBloc writes.
  // (Previously these were custom keys — caused silent 401s.)
  static String get _kAccessTokenKey  => AppConfig.accessTokenKey;
  static String get _kRefreshTokenKey => AppConfig.refreshTokenKey;

  /// Build a configured Dio instance.
  static Dio create({
    required FlutterSecureStorage secureStorage,
    String? baseUrlOverride,
  }) {
    final base = (baseUrlOverride ?? AppConfig.baseUrl).replaceAll(RegExp(r'/+$'), '');

    final dio = Dio(BaseOptions(
      baseUrl: base,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout:    const Duration(seconds: 30),
      contentType:    'application/json',
      responseType:   ResponseType.json,
      headers: { 'Accept': 'application/json' },
      // Don't throw on 4xx — let repositories inspect the envelope.
      validateStatus: (s) => s != null && s < 500,
    ));

    dio.interceptors.add(_AuthInterceptor(
      dio:           dio,
      secureStorage: secureStorage,
    ));

    return dio;
  }
}

/// Interceptor: injects Bearer token + handles 401 refresh-then-retry.
class _AuthInterceptor extends Interceptor {
  final Dio _dio;
  final FlutterSecureStorage _storage;

  /// In-flight refresh — concurrent 401s await the same Completer so we
  /// hit /auth/refresh exactly once per token-expiry event.
  Completer<bool>? _refreshCompleter;

  _AuthInterceptor({
    required Dio dio,
    required FlutterSecureStorage secureStorage,
  })  : _dio = dio,
        _storage = secureStorage;

  // ── Inject Bearer token on every request ─────────────────────────────
  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Skip auth header for explicitly-anonymous routes
    final anon = options.extra['anon'] == true;
    if (!anon) {
      final token = await _storage.read(key: DioClient._kAccessTokenKey);
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  // ── On 401, try refresh once then replay the original request ────────
  @override
  Future<void> onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) async {
    if (response.statusCode == 401 &&
        response.requestOptions.extra['isRetry'] != true &&
        response.requestOptions.extra['anon'] != true) {
      final refreshed = await _refreshOnce();
      if (refreshed) {
        // Replay the original request, this time with the new token
        final newToken = await _storage.read(key: DioClient._kAccessTokenKey);
        final req = response.requestOptions;
        req.headers['Authorization'] = 'Bearer $newToken';
        req.extra['isRetry'] = true;
        try {
          final retry = await _dio.fetch(req);
          return handler.resolve(retry);
        } catch (_) {
          // fall through to original 401
        }
      } else {
        // Refresh failed — clear stale tokens so caller sees a clean 401
        await _storage.delete(key: DioClient._kAccessTokenKey);
        await _storage.delete(key: DioClient._kRefreshTokenKey);
      }
    }
    handler.next(response);
  }

  // ── De-duped refresh call (Completer-based) ──────────────────────────
  Future<bool> _refreshOnce() async {
    // Already refreshing → wait for the in-flight call to finish.
    final inFlight = _refreshCompleter;
    if (inFlight != null) return inFlight.future;

    final rt = await _storage.read(key: DioClient._kRefreshTokenKey);
    if (rt == null || rt.isEmpty) return false;

    final completer = Completer<bool>();
    _refreshCompleter = completer;
    try {
      final resp = await _dio.post(
        '/auth/refresh',
        data: { 'refreshToken': rt },
        options: Options(extra: { 'anon': true }),
      );
      if (resp.statusCode == 200 && resp.data is Map) {
        final env  = resp.data as Map;
        final data = (env['data'] ?? env) as Map?;
        final newAccess  = data?['accessToken']?.toString();
        final newRefresh = data?['refreshToken']?.toString();
        if (newAccess != null && newAccess.isNotEmpty) {
          await _storage.write(key: DioClient._kAccessTokenKey, value: newAccess);
          if (newRefresh != null && newRefresh.isNotEmpty) {
            await _storage.write(key: DioClient._kRefreshTokenKey, value: newRefresh);
          }
          completer.complete(true);
          return true;
        }
      }
      completer.complete(false);
      return false;
    } catch (_) {
      completer.complete(false);
      return false;
    } finally {
      _refreshCompleter = null;
    }
  }
}
