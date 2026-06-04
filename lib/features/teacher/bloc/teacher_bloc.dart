// lib/features/teacher/bloc/teacher_bloc.dart

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/models/teacher_dashboard_model.dart';
import '../data/repositories/teacher_repository.dart';

// ─── Events ───────────────────────────────────────────────────────────
abstract class TeacherEvent extends Equatable {
  const TeacherEvent();
  @override List<Object?> get props => [];
}
class TeacherDashboardRequested extends TeacherEvent { const TeacherDashboardRequested(); }
class TeacherRefreshed extends TeacherEvent { const TeacherRefreshed(); }

// ─── State ────────────────────────────────────────────────────────────
enum TeacherStatus { initial, loading, ready, failure }

class TeacherState extends Equatable {
  final TeacherStatus      status;
  final TeacherDashboard?  dashboard;
  final String?            errorMessage;
  const TeacherState({
    this.status = TeacherStatus.initial,
    this.dashboard,
    this.errorMessage,
  });
  TeacherState copyWith({
    TeacherStatus?     status,
    TeacherDashboard?  dashboard,
    String?            errorMessage,
    bool               clearError = false,
  }) => TeacherState(
        status:       status ?? this.status,
        dashboard:    dashboard ?? this.dashboard,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      );
  @override List<Object?> get props => [status, dashboard, errorMessage];
}

// ─── BLoC ─────────────────────────────────────────────────────────────
class TeacherBloc extends Bloc<TeacherEvent, TeacherState> {
  final TeacherRepository _repo;
  TeacherBloc(this._repo) : super(const TeacherState()) {
    on<TeacherDashboardRequested>(_load);
    on<TeacherRefreshed>(_load);
  }

  Future<void> _load(TeacherEvent _, Emitter<TeacherState> emit) async {
    emit(state.copyWith(status: TeacherStatus.loading, clearError: true));
    final r = await _repo.dashboard();
    r.fold(
      (f) => emit(state.copyWith(status: TeacherStatus.failure, errorMessage: f.message)),
      (d) => emit(state.copyWith(status: TeacherStatus.ready, dashboard: d)),
    );
  }
}
