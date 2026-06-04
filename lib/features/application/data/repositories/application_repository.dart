// lib/features/application/data/repositories/application_repository.dart
//
// Repository for the application feature. Wraps Dio calls and converts
// the .NET API's { success, message, data, errors } envelope into a
// Failure / ApplicationModel result.

import 'package:dio/dio.dart';
import '../models/application_model.dart';

// ─── Failure type (lightweight) ───────────────────────────────────────
class ApplicationFailure {
  final String  message;
  final int?    statusCode;
  final dynamic errors;
  const ApplicationFailure(this.message, {this.statusCode, this.errors});

  @override
  String toString() => 'ApplicationFailure($statusCode, $message)';
}

// ─── Result wrapper ───────────────────────────────────────────────────
class Result<T> {
  final T?                   data;
  final ApplicationFailure?  failure;
  const Result._(this.data, this.failure);

  factory Result.ok(T data)                  => Result._(data, null);
  factory Result.fail(ApplicationFailure f)  => Result._(null, f);

  bool get isOk   => failure == null;
  bool get isFail => failure != null;

  R fold<R>(R Function(ApplicationFailure) onFail, R Function(T) onOk) =>
      isOk ? onOk(data as T) : onFail(failure!);
}

class ApplicationRepository {
  final Dio _dio;
  ApplicationRepository(this._dio);

  // ─── List (paged + filters) ─────────────────────────────────────────
  Future<Result<PagedApplications>> list({
    String?   search,
    String?   status,
    int?      courseId,
    int?      campusId,
    int?      academicYearId,
    int?      roundId,
    DateTime? fromDate,
    DateTime? toDate,
    int       page     = 1,
    int       pageSize = 20,
    String    sortBy   = 'created_at',
    String    sortDir  = 'desc',
  }) async {
    try {
      final resp = await _dio.get('/applications', queryParameters: {
        if (search   != null && search.isNotEmpty)   'search':   search,
        if (status   != null && status.isNotEmpty)   'status':   status,
        if (courseId != null)                        'courseId': courseId,
        if (campusId != null)                        'campusId': campusId,
        if (academicYearId != null)                  'academicYearId': academicYearId,
        if (roundId  != null)                        'roundId':  roundId,
        if (fromDate != null) 'fromDate': fromDate.toIso8601String(),
        if (toDate   != null) 'toDate':   toDate.toIso8601String(),
        'page':     page,
        'pageSize': pageSize,
        'sortBy':   sortBy,
        'sortDir':  sortDir,
      });
      return _unwrap<PagedApplications>(resp, (d) =>
          PagedApplications.fromJson(Map<String, dynamic>.from(d as Map)));
    } on DioException catch (e) {
      return Result.fail(_dioFailure(e));
    } catch (e) {
      return Result.fail(ApplicationFailure('Unexpected error: $e'));
    }
  }

  // ─── Get by id ──────────────────────────────────────────────────────
  Future<Result<ApplicationModel>> get(int id) async {
    try {
      final resp = await _dio.get('/applications/$id');
      return _unwrap<ApplicationModel>(resp, (d) =>
          ApplicationModel.fromJson(Map<String, dynamic>.from(d as Map)));
    } on DioException catch (e) {
      return Result.fail(_dioFailure(e));
    } catch (e) {
      return Result.fail(ApplicationFailure('Unexpected error: $e'));
    }
  }

  Future<Result<ApplicationModel>> getByNo(String applicationNo) async {
    try {
      final resp = await _dio.get('/applications/by-no/${Uri.encodeComponent(applicationNo)}');
      return _unwrap<ApplicationModel>(resp, (d) =>
          ApplicationModel.fromJson(Map<String, dynamic>.from(d as Map)));
    } on DioException catch (e) {
      return Result.fail(_dioFailure(e));
    } catch (e) {
      return Result.fail(ApplicationFailure('Unexpected error: $e'));
    }
  }

  // ─── Create ─────────────────────────────────────────────────────────
  Future<Result<ApplicationModel>> create(CreateApplicationRequest req) async {
    try {
      final resp = await _dio.post('/applications', data: req.toJson());
      return _unwrap<ApplicationModel>(resp, (d) =>
          ApplicationModel.fromJson(Map<String, dynamic>.from(d as Map)));
    } on DioException catch (e) {
      return Result.fail(_dioFailure(e));
    } catch (e) {
      return Result.fail(ApplicationFailure('Unexpected error: $e'));
    }
  }

  // ─── Update ─────────────────────────────────────────────────────────
  Future<Result<ApplicationModel>> update(int id, CreateApplicationRequest req) async {
    try {
      final resp = await _dio.put('/applications/$id', data: req.toJson());
      return _unwrap<ApplicationModel>(resp, (d) =>
          ApplicationModel.fromJson(Map<String, dynamic>.from(d as Map)));
    } on DioException catch (e) {
      return Result.fail(_dioFailure(e));
    } catch (e) {
      return Result.fail(ApplicationFailure('Unexpected error: $e'));
    }
  }

  // ─── Delete ─────────────────────────────────────────────────────────
  Future<Result<bool>> delete(int id) async {
    try {
      final resp = await _dio.delete('/applications/$id');
      final env  = resp.data is Map ? resp.data as Map : null;
      final ok   = (env?['success'] as bool?) ?? (resp.statusCode == 200);
      if (ok) return Result.ok(true);
      return Result.fail(ApplicationFailure(env?['message']?.toString() ?? 'Delete failed.'));
    } on DioException catch (e) {
      return Result.fail(_dioFailure(e));
    } catch (e) {
      return Result.fail(ApplicationFailure('Unexpected error: $e'));
    }
  }

  // ─── Change status ──────────────────────────────────────────────────
  Future<Result<ApplicationModel>> changeStatus(int id, String status, {String? remarks}) async {
    try {
      final resp = await _dio.patch('/applications/$id/status', data: {
        'status':  status,
        if (remarks != null) 'remarks': remarks,
      });
      return _unwrap<ApplicationModel>(resp, (d) =>
          ApplicationModel.fromJson(Map<String, dynamic>.from(d as Map)));
    } on DioException catch (e) {
      return Result.fail(_dioFailure(e));
    } catch (e) {
      return Result.fail(ApplicationFailure('Unexpected error: $e'));
    }
  }

  // ─── Lookups ────────────────────────────────────────────────────────
  Future<Result<ApplicationLookups>> lookups({int? academicYearId}) async {
    try {
      final resp = await _dio.get('/applications/lookups', queryParameters: {
        if (academicYearId != null) 'academicYearId': academicYearId,
      });
      return _unwrap<ApplicationLookups>(resp, (d) =>
          ApplicationLookups.fromJson(Map<String, dynamic>.from(d as Map)));
    } on DioException catch (e) {
      return Result.fail(_dioFailure(e));
    } catch (e) {
      return Result.fail(ApplicationFailure('Unexpected error: $e'));
    }
  }

  // ─── Documents ──────────────────────────────────────────────────────
  Future<Result<List<ApplicationDocumentModel>>> listDocuments(int applicationId) async {
    try {
      final resp = await _dio.get('/applications/$applicationId/documents');
      return _unwrap<List<ApplicationDocumentModel>>(resp, (d) =>
          (d as List)
            .map((e) => ApplicationDocumentModel.fromJson(Map<String,dynamic>.from(e as Map)))
            .toList());
    } on DioException catch (e) {
      return Result.fail(_dioFailure(e));
    } catch (e) {
      return Result.fail(ApplicationFailure('Unexpected error: $e'));
    }
  }

  // ────────────────────────────────────────────────────────────────────
  //  Envelope unwrap + Dio error mapping
  // ────────────────────────────────────────────────────────────────────
  Result<T> _unwrap<T>(Response resp, T Function(dynamic data) parse) {
    if (resp.statusCode != null && resp.statusCode! >= 200 && resp.statusCode! < 300) {
      final env = resp.data is Map ? Map<String, dynamic>.from(resp.data as Map) : null;
      if (env != null && env['success'] == true) {
        try {
          return Result.ok(parse(env['data']));
        } catch (e) {
          return Result.fail(ApplicationFailure('Could not parse response: $e'));
        }
      }
      return Result.fail(ApplicationFailure(
        env?['message']?.toString() ?? 'Request failed.',
        statusCode: resp.statusCode,
        errors:     env?['errors'],
      ));
    }
    // Non-2xx — server returned an envelope, propagate it
    final env = resp.data is Map ? Map<String, dynamic>.from(resp.data as Map) : null;
    return Result.fail(ApplicationFailure(
      env?['message']?.toString() ?? 'HTTP ${resp.statusCode}',
      statusCode: resp.statusCode,
      errors:     env?['errors'],
    ));
  }

  ApplicationFailure _dioFailure(DioException e) {
    final resp = e.response;
    if (resp != null && resp.data is Map) {
      final env = Map<String, dynamic>.from(resp.data as Map);
      return ApplicationFailure(
        env['message']?.toString() ?? e.message ?? 'Network error',
        statusCode: resp.statusCode,
        errors:     env['errors'],
      );
    }
    return ApplicationFailure(e.message ?? 'Network error', statusCode: resp?.statusCode);
  }
}
