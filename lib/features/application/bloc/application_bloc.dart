// lib/features/application/bloc/application_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/repositories/application_repository.dart';
import 'application_event.dart';
import 'application_state.dart';

class ApplicationBloc extends Bloc<ApplicationEvent, ApplicationFormState> {
  final ApplicationRepository _repo;

  ApplicationBloc(this._repo) : super(const ApplicationFormState()) {
    on<ApplicationLookupsRequested>(_onLookupsRequested);
    on<ApplicationListRequested>(_onListRequested);
    on<ApplicationDetailRequested>(_onDetailRequested);
    on<ApplicationSubmitted>(_onSubmitted);
    on<ApplicationUpdated>(_onUpdated);
    on<ApplicationDeleted>(_onDeleted);
    on<ApplicationStatusChanged>(_onStatusChanged);
    on<ApplicationDocumentsRequested>(_onDocumentsRequested);
    on<ApplicationReset>(_onReset);
  }

  // ─── Lookups ─────────────────────────────────────────────────────────
  Future<void> _onLookupsRequested(
    ApplicationLookupsRequested e,
    Emitter<ApplicationFormState> emit,
  ) async {
    emit(state.copyWith(status: ApplicationStatus.loadingLookups, clearMessages: true));
    final r = await _repo.lookups(academicYearId: e.academicYearId);
    r.fold(
      (f) => emit(state.copyWith(
        status: ApplicationStatus.failure,
        errorMessage: f.message,
      )),
      (data) => emit(state.copyWith(
        status: ApplicationStatus.ready,
        lookups: data,
      )),
    );
  }

  // ─── List ────────────────────────────────────────────────────────────
  Future<void> _onListRequested(
    ApplicationListRequested e,
    Emitter<ApplicationFormState> emit,
  ) async {
    emit(state.copyWith(status: ApplicationStatus.loadingList, clearMessages: true));
    final r = await _repo.list(
      search:         e.search,
      status:         e.status,
      courseId:       e.courseId,
      campusId:       e.campusId,
      academicYearId: e.academicYearId,
      page:           e.page,
      pageSize:       e.pageSize,
    );
    r.fold(
      (f) => emit(state.copyWith(
        status: ApplicationStatus.failure,
        errorMessage: f.message,
      )),
      (paged) => emit(state.copyWith(
        status:     ApplicationStatus.ready,
        items:      paged.items,
        page:       paged.page,
        pageSize:   paged.pageSize,
        total:      paged.total,
        totalPages: paged.totalPages,
      )),
    );
  }

  // ─── Detail ──────────────────────────────────────────────────────────
  Future<void> _onDetailRequested(
    ApplicationDetailRequested e,
    Emitter<ApplicationFormState> emit,
  ) async {
    emit(state.copyWith(status: ApplicationStatus.loadingDetail, clearMessages: true));
    final r = await _repo.get(e.applicationId);
    r.fold(
      (f) => emit(state.copyWith(
        status: ApplicationStatus.failure,
        errorMessage: f.message,
      )),
      (app) => emit(state.copyWith(
        status:   ApplicationStatus.ready,
        selected: app,
      )),
    );
  }

  // ─── Submit (create) ─────────────────────────────────────────────────
  Future<void> _onSubmitted(
    ApplicationSubmitted e,
    Emitter<ApplicationFormState> emit,
  ) async {
    emit(state.copyWith(status: ApplicationStatus.submitting, clearMessages: true));
    final r = await _repo.create(e.request);
    r.fold(
      (f) => emit(state.copyWith(
        status: ApplicationStatus.failure,
        errorMessage: f.message,
        fieldErrors:  _normaliseFieldErrors(f.errors),
      )),
      (app) => emit(state.copyWith(
        status:      ApplicationStatus.created,
        selected:    app,
        infoMessage: 'Application ${app.applicationNo} ${app.applicationStatus == "DRAFT" ? "saved as draft" : "submitted"}.',
      )),
    );
  }

  // ─── Update ──────────────────────────────────────────────────────────
  Future<void> _onUpdated(
    ApplicationUpdated e,
    Emitter<ApplicationFormState> emit,
  ) async {
    emit(state.copyWith(status: ApplicationStatus.submitting, clearMessages: true));
    final r = await _repo.update(e.id, e.request);
    r.fold(
      (f) => emit(state.copyWith(
        status: ApplicationStatus.failure,
        errorMessage: f.message,
        fieldErrors:  _normaliseFieldErrors(f.errors),
      )),
      (app) => emit(state.copyWith(
        status:      ApplicationStatus.updated,
        selected:    app,
        infoMessage: 'Application ${app.applicationNo} updated.',
      )),
    );
  }

  // ─── Delete ──────────────────────────────────────────────────────────
  Future<void> _onDeleted(
    ApplicationDeleted e,
    Emitter<ApplicationFormState> emit,
  ) async {
    emit(state.copyWith(status: ApplicationStatus.submitting, clearMessages: true));
    final r = await _repo.delete(e.applicationId);
    r.fold(
      (f) => emit(state.copyWith(
        status: ApplicationStatus.failure,
        errorMessage: f.message,
      )),
      (_) => emit(state.copyWith(
        status: ApplicationStatus.deleted,
        clearSelected: true,
        infoMessage: 'Application deleted.',
      )),
    );
  }

  // ─── Status change ───────────────────────────────────────────────────
  Future<void> _onStatusChanged(
    ApplicationStatusChanged e,
    Emitter<ApplicationFormState> emit,
  ) async {
    emit(state.copyWith(status: ApplicationStatus.submitting, clearMessages: true));
    final r = await _repo.changeStatus(e.applicationId, e.newStatus, remarks: e.remarks);
    r.fold(
      (f) => emit(state.copyWith(
        status: ApplicationStatus.failure,
        errorMessage: f.message,
      )),
      (app) => emit(state.copyWith(
        status:      ApplicationStatus.updated,
        selected:    app,
        infoMessage: 'Status changed to ${app.applicationStatus}.',
      )),
    );
  }

  // ─── Documents list ─────────────────────────────────────────────────
  Future<void> _onDocumentsRequested(
    ApplicationDocumentsRequested e,
    Emitter<ApplicationFormState> emit,
  ) async {
    final r = await _repo.listDocuments(e.applicationId);
    r.fold(
      (f) => emit(state.copyWith(errorMessage: f.message)),
      (docs) => emit(state.copyWith(documents: docs)),
    );
  }

  // ─── Reset ───────────────────────────────────────────────────────────
  void _onReset(ApplicationReset _, Emitter<ApplicationFormState> emit) {
    emit(state.copyWith(
      status: ApplicationStatus.ready,
      clearMessages: true,
      clearSelected: true,
    ));
  }

  // ─── helpers ─────────────────────────────────────────────────────────
  Map<String, List<String>>? _normaliseFieldErrors(dynamic raw) {
    if (raw is! Map) return null;
    final out = <String, List<String>>{};
    raw.forEach((k, v) {
      final key = k.toString();
      if (v is List) {
        out[key] = v.map((x) => x.toString()).toList();
      } else {
        out[key] = [v.toString()];
      }
    });
    return out;
  }
}
