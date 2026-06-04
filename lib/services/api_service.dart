// lib/services/api_service.dart
// Aspire ERP — API Service using Dio
// Handles all HTTP communication with the .NET REST API

import 'package:dio/dio.dart';
import '../config/app_config.dart';

class ApiService {
  late final Dio _dio;

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConfig.baseUrl,
      connectTimeout: const Duration(milliseconds: AppConfig.connectTimeoutMs),
      receiveTimeout: const Duration(milliseconds: AppConfig.receiveTimeoutMs),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-App-Version': AppConfig.appVersion,
      },
    ));

    // ── Interceptors ───────────────────────────────────────────────
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        // Log requests in debug
        print('[API] ${options.method} ${options.path}');
        handler.next(options);
      },
      onResponse: (response, handler) {
        print('[API] ${response.statusCode} ${response.requestOptions.path}');
        handler.next(response);
      },
      onError: (e, handler) {
        print('[API] ERROR ${e.response?.statusCode} ${e.requestOptions.path}: ${e.message}');
        handler.next(e);
      },
    ));
  }

  Options _buildOptions(String? token) => Options(
        headers: token != null ? {'Authorization': 'Bearer $token'} : null,
      );

  Future<Response<dynamic>> get(
    String path, {
    String? token,
    Map<String, dynamic>? queryParams,
  }) =>
      _dio.get(path,
          options: _buildOptions(token), queryParameters: queryParams);

  Future<Response<dynamic>> post(
    String path, {
    String? token,
    dynamic data,
  }) =>
      _dio.post(path, data: data, options: _buildOptions(token));

  Future<Response<dynamic>> put(
    String path, {
    String? token,
    dynamic data,
  }) =>
      _dio.put(path, data: data, options: _buildOptions(token));

  Future<Response<dynamic>> delete(
    String path, {
    String? token,
  }) =>
      _dio.delete(path, options: _buildOptions(token));
}
