// lib/repositories/auth_repository.dart
// Aspire ERP — Auth Repository
// All API calls for auth, session, permissions, registration

import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../models/user_model.dart';
import '../config/app_config.dart';
import '../services/api_service.dart';

// ── Failure model ─────────────────────────────────────────────────
class AuthFailure {
  final String message;
  final String? code;
  const AuthFailure({required this.message, this.code});
}

// ── Repository Interface ──────────────────────────────────────────
abstract class AuthRepository {
  Future<Either<AuthFailure, SessionModel>> login(LoginRequest request);
  Future<Either<AuthFailure, SessionModel>> refreshToken(String refreshToken);
  Future<Either<AuthFailure, void>> logout(String accessToken);
  Future<Either<AuthFailure, Map<String, dynamic>>> registerCompany(RegisterRequest request);
  Future<Either<AuthFailure, void>> forgotPassword(ForgotPasswordRequest request);
  Future<Either<AuthFailure, Map<String, PermissionModel>>> loadPermissions(String accessToken);
  Future<Either<AuthFailure, PermissionModel>> checkPermission(String accessToken, String featureCode);
}

// ── Concrete Implementation ───────────────────────────────────────
class AuthRepositoryImpl implements AuthRepository {
  final ApiService _apiService;
  final Logger _logger;

  AuthRepositoryImpl({
    required ApiService apiService,
    Logger? logger,
  })  : _apiService = apiService,
        _logger = logger ?? Logger();

  // ── Login (Admin or Faculty based on loginType) ─────────────────
  @override
  Future<Either<AuthFailure, SessionModel>> login(LoginRequest request) async {
    try {
      final endpoint = request.loginType == 'faculty'
          ? AppConfig.facultyLoginEndpoint
          : AppConfig.loginEndpoint;

      final response = await _apiService.post(
        endpoint,
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        final session = SessionModel.fromJson(
          response.data as Map<String, dynamic>,
        );
        _logger.i('[AuthRepo] Login success: ${session.user.username}');
        return Right(session);
      }

      return Left(AuthFailure(
        message: _extractErrorMessage(response.data),
        code: response.statusCode?.toString(),
      ));
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(AuthFailure(message: 'Unexpected error: $e'));
    }
  }

  // ── Refresh Token ───────────────────────────────────────────────
  @override
  Future<Either<AuthFailure, SessionModel>> refreshToken(
    String refreshToken,
  ) async {
    try {
      final response = await _apiService.post(
        AppConfig.refreshEndpoint,
        data: {'refresh_token': refreshToken},
      );
      if (response.statusCode == 200) {
        return Right(SessionModel.fromJson(
          response.data as Map<String, dynamic>,
        ));
      }
      return Left(AuthFailure(message: 'Token refresh failed'));
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    }
  }

  // ── Logout ────────────────────────────────────────────────────────
  @override
  Future<Either<AuthFailure, void>> logout(String accessToken) async {
    try {
      await _apiService.post(
        AppConfig.logoutEndpoint,
        token: accessToken,
      );
      return const Right(null);
    } catch (_) {
      return const Right(null); // Best effort
    }
  }

  // ── Register Company (sp_RegisterCompany) ──────────────────────
  @override
  Future<Either<AuthFailure, Map<String, dynamic>>> registerCompany(
    RegisterRequest request,
  ) async {
    try {
      final response = await _apiService.post(
        AppConfig.registerEndpoint,
        data: request.toJson(),
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        return Right(response.data as Map<String, dynamic>);
      }
      return Left(AuthFailure(
        message: _extractErrorMessage(response.data),
        code: response.statusCode?.toString(),
      ));
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    }
  }

  // ── Forgot Password ────────────────────────────────────────────
  @override
  Future<Either<AuthFailure, void>> forgotPassword(
    ForgotPasswordRequest request,
  ) async {
    try {
      final response = await _apiService.post(
        AppConfig.forgotPasswordEndpoint,
        data: request.toJson(),
      );
      if (response.statusCode == 200 || response.statusCode == 202) {
        return const Right(null);
      }
      return Left(AuthFailure(message: _extractErrorMessage(response.data)));
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    }
  }

  // ── Load All Permissions (fn_HasPermission for all features) ────
  @override
  Future<Either<AuthFailure, Map<String, PermissionModel>>> loadPermissions(
    String accessToken,
  ) async {
    try {
      final response = await _apiService.get(
        AppConfig.permissionsEndpoint,
        token: accessToken,
      );
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final permissions = <String, PermissionModel>{};
        data.forEach((key, value) {
          permissions[key] = PermissionModel.fromJson(
            value as Map<String, dynamic>,
          );
        });
        _logger.i('[AuthRepo] Loaded ${permissions.length} permissions');
        return Right(permissions);
      }
      return Left(AuthFailure(message: 'Failed to load permissions'));
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    }
  }

  // ── Check Single Permission (fn_HasPermission) ──────────────────
  @override
  Future<Either<AuthFailure, PermissionModel>> checkPermission(
    String accessToken,
    String featureCode,
  ) async {
    try {
      final response = await _apiService.get(
        '${AppConfig.hasPermissionEndpoint}/$featureCode',
        token: accessToken,
      );
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>?;
        if (data == null || data.isEmpty) {
          // fn_HasPermission returned 0 rows — NA/Deny
          return Left(AuthFailure(message: 'No permission grant found', code: 'NA'));
        }
        return Right(PermissionModel.fromJson(data));
      }
      if (response.statusCode == 403) {
        return Left(AuthFailure(message: 'Access denied', code: '403'));
      }
      return Left(AuthFailure(message: 'Permission check failed'));
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────
  String _extractErrorMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data['message'] as String? ??
          data['error'] as String? ??
          'An error occurred';
    }
    return 'An error occurred';
  }

  AuthFailure _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        return const AuthFailure(
          message: 'Connection timed out. Please check your internet.',
          code: 'TIMEOUT',
        );
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final data = e.response?.data;
        if (statusCode == 401) {
          return AuthFailure(
            message: _extractErrorMessage(data).isNotEmpty
                ? _extractErrorMessage(data)
                : 'Invalid credentials. Please try again.',
            code: '401',
          );
        }
        if (statusCode == 403) {
          return const AuthFailure(
            message: 'Access denied.',
            code: '403',
          );
        }
        if (statusCode == 422 || statusCode == 400) {
          return AuthFailure(
            message: _extractErrorMessage(data),
            code: statusCode.toString(),
          );
        }
        return AuthFailure(
          message: _extractErrorMessage(data),
          code: statusCode?.toString(),
        );
      case DioExceptionType.connectionError:
        return const AuthFailure(
          message: 'No internet connection. Please try again.',
          code: 'NO_INTERNET',
        );
      default:
        return AuthFailure(message: e.message ?? 'Network error', code: 'NETWORK');
    }
  }
}
