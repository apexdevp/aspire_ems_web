// lib/features/enquiry/data/repositories/enquiry_repository.dart
//
// Repository for the enquiry feature. Wraps Dio calls and converts
// the .NET API's { success, message, data, errors } envelope into a
// Failure / EnquiryModel result.

import 'package:dio/dio.dart';
import '../models/enquiry_model.dart';

// ─── Failure type (lightweight, no dartz dependency required) ──────────
class EnquiryFailure {
  final String  message;
  final int?    statusCode;
  final dynamic errors;
  const EnquiryFailure(this.message, {this.statusCode, this.errors});

  @override
  String toString() => 'EnquiryFailure($statusCode, $message)';
}

// ─── Either-style result ──────────────────────────────────────────────
class Result<T> {
  final T?               data;
  final EnquiryFailure?  failure;
  const Result._(this.data, this.failure);

  factory Result.ok(T data)              => Result._(data, null);
  factory Result.fail(EnquiryFailure f)  => Result._(null, f);

  bool get isOk   => failure == null;
  bool get isFail => failure != null;

  R fold<R>(R Function(EnquiryFailure) onFail, R Function(T) onOk) =>
      isOk ? onOk(data as T) : onFail(failure!);
}

class EnquiryRepository {
  final Dio _dio;
  EnquiryRepository(this._dio);

  // ─── List enquiries (paged + filters) ───────────────────────────────
  Future<Result<PagedEnquiries>> list({
    String?   search,
    String?   status,
    int?      courseId,
    int?      campusId,
    int?      academicYearId,
    int?      sourceId,
    DateTime? fromDate,
    DateTime? toDate,
    int       page     = 1,
    int       pageSize = 20,
    String    sortBy   = 'created_at',
    String    sortDir  = 'desc',
  }) async {
    try {
      final resp = await _dio.get('/enquiries', queryParameters: {
        if (search   != null && search.isNotEmpty)   'search':   search,
        if (status   != null && status.isNotEmpty)   'status':   status,
        if (courseId != null)                        'courseId': courseId,
        if (campusId != null)                        'campusId': campusId,
        if (academicYearId != null)                  'academicYearId': academicYearId,
        if (sourceId != null)                        'sourceId': sourceId,
        if (fromDate != null) 'fromDate': fromDate.toIso8601String(),
        if (toDate   != null) 'toDate':   toDate.toIso8601String(),
        'page': page, 'pageSize': pageSize,
        'sortBy': sortBy, 'sortDir': sortDir,
      });
      return _unwrap<PagedEnquiries>(resp, (data) =>
          PagedEnquiries.fromJson(Map<String, dynamic>.from(data as Map)));
    } on DioException catch (e) {
      return Result.fail(_failureFromDio(e));
    } catch (e) {
      return Result.fail(EnquiryFailure(e.toString()));
    }
  }

  // ─── Get one ────────────────────────────────────────────────────────
  Future<Result<EnquiryModel>> get(int id) async {
    try {
      final resp = await _dio.get('/enquiries/$id');
      return _unwrap<EnquiryModel>(resp, (data) =>
          EnquiryModel.fromJson(Map<String, dynamic>.from(data as Map)));
    } on DioException catch (e) {
      return Result.fail(_failureFromDio(e));
    }
  }

  // ─── Create (authenticated) ─────────────────────────────────────────
  Future<Result<EnquiryModel>> create(CreateEnquiryRequest req) async {
    try {
      final resp = await _dio.post('/enquiries', data: req.toJson());
      return _unwrap<EnquiryModel>(resp, (data) =>
          EnquiryModel.fromJson(Map<String, dynamic>.from(data as Map)));
    } on DioException catch (e) {
      return Result.fail(_failureFromDio(e));
    }
  }

  // ─── Create (public — for the admission journey landing) ────────────
  Future<Result<EnquiryModel>> createPublic(String domain, CreateEnquiryRequest req) async {
    try {
      final resp = await _dio.post('/enquiries/public',
        queryParameters: {'domain': domain},
        data: req.toJson(),
        options: Options(headers: {'Authorization': null}),  // strip auth
      );
      return _unwrap<EnquiryModel>(resp, (data) =>
          EnquiryModel.fromJson(Map<String, dynamic>.from(data as Map)));
    } on DioException catch (e) {
      return Result.fail(_failureFromDio(e));
    }
  }

  // ─── Update ─────────────────────────────────────────────────────────
  Future<Result<EnquiryModel>> update(int id, Map<String, dynamic> patch) async {
    try {
      final resp = await _dio.put('/enquiries/$id', data: patch);
      return _unwrap<EnquiryModel>(resp, (data) =>
          EnquiryModel.fromJson(Map<String, dynamic>.from(data as Map)));
    } on DioException catch (e) {
      return Result.fail(_failureFromDio(e));
    }
  }

  // ─── Delete ─────────────────────────────────────────────────────────
  Future<Result<bool>> delete(int id) async {
    try {
      final resp = await _dio.delete('/enquiries/$id');
      return _unwrap<bool>(resp, (_) => true);
    } on DioException catch (e) {
      return Result.fail(_failureFromDio(e));
    }
  }

  // ─── Followups ──────────────────────────────────────────────────────
  Future<Result<List<FollowupModel>>> listFollowups(int enquiryId) async {
    try {
      final resp = await _dio.get('/enquiries/$enquiryId/followups');
      return _unwrap<List<FollowupModel>>(resp, (data) => (data as List)
          .map((e) => FollowupModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList());
    } on DioException catch (e) {
      return Result.fail(_failureFromDio(e));
    }
  }

  Future<Result<FollowupModel>> addFollowup(int enquiryId, Map<String, dynamic> req) async {
    try {
      final resp = await _dio.post('/enquiries/$enquiryId/followups', data: req);
      return _unwrap<FollowupModel>(resp, (data) =>
          FollowupModel.fromJson(Map<String, dynamic>.from(data as Map)));
    } on DioException catch (e) {
      return Result.fail(_failureFromDio(e));
    }
  }

  // ─── Lookups ────────────────────────────────────────────────────────
  Future<Result<EnquiryLookups>> lookups() async {
    try {
      final resp = await _dio.get('/enquiries/lookups');
      return _unwrap<EnquiryLookups>(resp, (data) =>
          EnquiryLookups.fromJson(Map<String, dynamic>.from(data as Map)));
    } on DioException catch (e) {
      return Result.fail(_failureFromDio(e));
    }
  }

  Future<Result<EnquiryLookups>> publicLookups(String domain) async {
    try {
      final resp = await _dio.get('/enquiries/public-lookups',
        queryParameters: {'domain': domain},
        options: Options(headers: {'Authorization': null}),
      );
      return _unwrap<EnquiryLookups>(resp, (data) =>
          EnquiryLookups.fromJson(Map<String, dynamic>.from(data as Map)));
    } on DioException catch (e) {
      return Result.fail(_failureFromDio(e));
    }
  }

  // ─── Helpers ────────────────────────────────────────────────────────
  Result<T> _unwrap<T>(Response resp, T Function(dynamic) toModel) {
    final body = resp.data;
    if (body is Map) {
      final success = body['success'] as bool? ?? (resp.statusCode! < 400);
      if (!success) {
        return Result.fail(EnquiryFailure(
          body['message']?.toString() ?? 'Request failed.',
          statusCode: resp.statusCode,
          errors: body['errors'],
        ));
      }
      final data = body['data'];
      if (data == null) {
        return Result.fail(EnquiryFailure(
          'Server returned no data.',
          statusCode: resp.statusCode,
        ));
      }
      return Result.ok(toModel(data));
    }
    return Result.fail(EnquiryFailure(
      'Unexpected response shape.',
      statusCode: resp.statusCode,
    ));
  }

  EnquiryFailure _failureFromDio(DioException e) {
    final r    = e.response;
    final body = r?.data;
    String msg = e.message ?? 'Network error.';
    dynamic errors;
    if (body is Map) {
      msg    = body['message']?.toString() ?? msg;
      errors = body['errors'];
    }
    return EnquiryFailure(msg, statusCode: r?.statusCode, errors: errors);
  }
}
