// lib/features/admission/data/repositories/admission_repository.dart
//
// Wraps Dio calls for the M4 admission endpoints. Returns Result<T>
// to keep the pattern consistent with enquiry/application repositories.

import 'package:dio/dio.dart';
import '../models/admission_models.dart';

class AdmissionFailure {
  final String  message;
  final int?    statusCode;
  final dynamic errors;
  const AdmissionFailure(this.message, {this.statusCode, this.errors});
  @override String toString() => 'AdmissionFailure($statusCode, $message)';
}

class Result<T> {
  final T?                data;
  final AdmissionFailure? failure;
  const Result._(this.data, this.failure);
  factory Result.ok(T data)                => Result._(data, null);
  factory Result.fail(AdmissionFailure f)  => Result._(null, f);

  bool get isOk   => failure == null;
  bool get isFail => failure != null;

  R fold<R>(R Function(AdmissionFailure) onFail, R Function(T) onOk) =>
      isOk ? onOk(data as T) : onFail(failure!);
}

class AdmissionRepository {
  final Dio _dio;
  AdmissionRepository(this._dio);

  /// Record a payment. Server returns the created PaymentReceipt.
  Future<Result<PaymentReceipt>> recordPayment(
      int applicationId, CreatePaymentRequest req) async {
    try {
      final resp = await _dio.post(
        '/admissions/$applicationId/payments',
        data: req.toJson(),
      );
      return _unwrap<PaymentReceipt>(resp, (d) =>
          PaymentReceipt.fromJson(Map<String, dynamic>.from(d as Map)));
    } on DioException catch (e) { return Result.fail(_dioFailure(e)); }
    catch (e) { return Result.fail(AdmissionFailure('Unexpected error: $e')); }
  }

  /// Aggregate summary — totals + receipts.
  Future<Result<PaymentSummary>> getSummary(int applicationId) async {
    try {
      final resp = await _dio.get('/admissions/$applicationId/payments');
      return _unwrap<PaymentSummary>(resp, (d) =>
          PaymentSummary.fromJson(Map<String, dynamic>.from(d as Map)));
    } on DioException catch (e) { return Result.fail(_dioFailure(e)); }
    catch (e) { return Result.fail(AdmissionFailure('Unexpected error: $e')); }
  }

  /// Student record (only exists once application is APPROVED).
  Future<Result<StudentModel>> getStudent(int applicationId) async {
    try {
      final resp = await _dio.get('/admissions/$applicationId/student');
      return _unwrap<StudentModel>(resp, (d) =>
          StudentModel.fromJson(Map<String, dynamic>.from(d as Map)));
    } on DioException catch (e) { return Result.fail(_dioFailure(e)); }
    catch (e) { return Result.fail(AdmissionFailure('Unexpected error: $e')); }
  }

  /// Build the print-ready receipt HTML URL.
  String receiptHtmlUrl(int receiptId) =>
      '${_dio.options.baseUrl.replaceAll(RegExp(r"/+$"), "")}'
      '/admissions/receipts/$receiptId.html';

  String applicationAcknowledgementUrl(int applicationId) =>
      '${_dio.options.baseUrl.replaceAll(RegExp(r"/+$"), "")}'
      '/applications/$applicationId/acknowledgement.html';

  // ─── helpers ────────────────────────────────────────────────────────
  Result<T> _unwrap<T>(Response resp, T Function(dynamic) parse) {
    if (resp.statusCode != null && resp.statusCode! >= 200 && resp.statusCode! < 300) {
      final env = resp.data is Map ? Map<String, dynamic>.from(resp.data as Map) : null;
      if (env != null && env['success'] == true) {
        try { return Result.ok(parse(env['data'])); }
        catch (e) { return Result.fail(AdmissionFailure('Parse error: $e')); }
      }
      return Result.fail(AdmissionFailure(
        env?['message']?.toString() ?? 'Request failed.',
        statusCode: resp.statusCode, errors: env?['errors'],
      ));
    }
    final env = resp.data is Map ? Map<String, dynamic>.from(resp.data as Map) : null;
    return Result.fail(AdmissionFailure(
      env?['message']?.toString() ?? 'HTTP ${resp.statusCode}',
      statusCode: resp.statusCode, errors: env?['errors'],
    ));
  }

  AdmissionFailure _dioFailure(DioException e) {
    final resp = e.response;
    if (resp != null && resp.data is Map) {
      final env = Map<String, dynamic>.from(resp.data as Map);
      return AdmissionFailure(
        env['message']?.toString() ?? e.message ?? 'Network error',
        statusCode: resp.statusCode, errors: env['errors'],
      );
    }
    return AdmissionFailure(e.message ?? 'Network error', statusCode: resp?.statusCode);
  }
}
