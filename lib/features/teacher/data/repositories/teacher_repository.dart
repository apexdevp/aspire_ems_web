// lib/features/teacher/data/repositories/teacher_repository.dart

import 'package:dio/dio.dart';
import '../models/teacher_dashboard_model.dart';

class TeacherFailure {
  final String message;
  final int? statusCode;
  const TeacherFailure(this.message, {this.statusCode});
}

class Result<T> {
  final T? data;
  final TeacherFailure? failure;
  const Result._(this.data, this.failure);
  factory Result.ok(T data)             => Result._(data, null);
  factory Result.fail(TeacherFailure f) => Result._(null, f);
  bool get isOk => failure == null;
  R fold<R>(R Function(TeacherFailure) onFail, R Function(T) onOk) =>
      isOk ? onOk(data as T) : onFail(failure!);
}

class TeacherRepository {
  final Dio _dio;
  TeacherRepository(this._dio);

  Future<Result<TeacherDashboard>> dashboard() async {
    try {
      final resp = await _dio.get('/teachers/me/dashboard');
      if (resp.statusCode == 200 && resp.data is Map) {
        final env = Map<String, dynamic>.from(resp.data as Map);
        if (env['success'] == true) {
          return Result.ok(TeacherDashboard.fromJson(
              Map<String, dynamic>.from(env['data'] as Map)));
        }
        return Result.fail(TeacherFailure(
            env['message']?.toString() ?? 'Request failed.',
            statusCode: resp.statusCode));
      }
      return Result.fail(TeacherFailure('HTTP ${resp.statusCode}',
          statusCode: resp.statusCode));
    } on DioException catch (e) {
      return Result.fail(TeacherFailure(
          e.message ?? 'Network error', statusCode: e.response?.statusCode));
    } catch (e) {
      return Result.fail(TeacherFailure('Unexpected: $e'));
    }
  }
}
