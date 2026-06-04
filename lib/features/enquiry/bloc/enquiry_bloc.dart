// lib/features/enquiry/bloc/enquiry_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repositories/enquiry_repository.dart';
import 'enquiry_event.dart';
import 'enquiry_state.dart';

class EnquiryBloc extends Bloc<EnquiryEvent, EnquiryFormState> {
  final EnquiryRepository _repo;

  EnquiryBloc(this._repo) : super(const EnquiryFormState()) {
    on<EnquiryLookupsRequested>(_onLookups);
    on<EnquiryListRequested>(_onList);
    on<EnquiryDetailRequested>(_onDetail);
    on<EnquirySubmitted>(_onSubmit);
    on<EnquiryUpdated>(_onUpdate);
    on<EnquiryDeleted>(_onDelete);
    on<EnquiryFollowupsRequested>(_onListFollowups);
    on<EnquiryFollowupAdded>(_onAddFollowup);
    on<EnquiryReset>(_onReset);
  }

  // ─── Lookups ────────────────────────────────────────────────────────
  Future<void> _onLookups(EnquiryLookupsRequested e, Emitter<EnquiryFormState> emit) async {
    emit(state.copyWith(status: EnquiryStatus.loadingLookups, clearMessages: true));
    final r = e.publicDomain != null
        ? await _repo.publicLookups(e.publicDomain!)
        : await _repo.lookups();

    r.fold(
      (f) => emit(state.copyWith(
              status: EnquiryStatus.failure,
              errorMessage: f.message,
              fieldErrors: _toFieldErrors(f.errors),
            )),
      (lookups) => emit(state.copyWith(
              status: EnquiryStatus.ready,
              lookups: lookups,
            )),
    );
  }

  // ─── List + pagination ──────────────────────────────────────────────
  Future<void> _onList(EnquiryListRequested e, Emitter<EnquiryFormState> emit) async {
    emit(state.copyWith(status: EnquiryStatus.loadingList, clearMessages: true));
    final r = await _repo.list(
      search:         e.search,
      status:         e.status,
      courseId:       e.courseId,
      campusId:       e.campusId,
      academicYearId: e.academicYearId,
      sourceId:       e.sourceId,
      fromDate:       e.fromDate,
      toDate:         e.toDate,
      page:           e.page,
      pageSize:       e.pageSize,
    );
    r.fold(
      (f) => emit(state.copyWith(
              status: EnquiryStatus.failure,
              errorMessage: f.message,
            )),
      (paged) => emit(state.copyWith(
              status: EnquiryStatus.ready,
              items: paged.items,
              page: paged.page,
              pageSize: paged.pageSize,
              total: paged.total,
              totalPages: paged.totalPages,
            )),
    );
  }

  // ─── Detail ─────────────────────────────────────────────────────────
  Future<void> _onDetail(EnquiryDetailRequested e, Emitter<EnquiryFormState> emit) async {
    emit(state.copyWith(status: EnquiryStatus.loadingDetail, clearMessages: true));
    final r = await _repo.get(e.id);
    r.fold(
      (f) => emit(state.copyWith(
              status: EnquiryStatus.failure,
              errorMessage: f.message,
            )),
      (enq) => emit(state.copyWith(
              status: EnquiryStatus.ready,
              selected: enq,
            )),
    );
  }

  // ─── Submit (create) ────────────────────────────────────────────────
  Future<void> _onSubmit(EnquirySubmitted e, Emitter<EnquiryFormState> emit) async {
    emit(state.copyWith(status: EnquiryStatus.submitting, clearMessages: true));
    final r = e.publicDomain != null
        ? await _repo.createPublic(e.publicDomain!, e.request)
        : await _repo.create(e.request);

    r.fold(
      (f) => emit(state.copyWith(
              status: EnquiryStatus.failure,
              errorMessage: f.message,
              fieldErrors: _toFieldErrors(f.errors),
            )),
      (enq) => emit(state.copyWith(
              status: EnquiryStatus.created,
              selected: enq,
              infoMessage: 'Enquiry ${enq.enquiryNo} created.'
                            + (enq.duplicateFlag ? ' (possible duplicate)' : ''),
            )),
    );
  }

  // ─── Update ─────────────────────────────────────────────────────────
  Future<void> _onUpdate(EnquiryUpdated e, Emitter<EnquiryFormState> emit) async {
    emit(state.copyWith(status: EnquiryStatus.submitting, clearMessages: true));
    final r = await _repo.update(e.id, e.patch);
    r.fold(
      (f) => emit(state.copyWith(
              status: EnquiryStatus.failure,
              errorMessage: f.message,
              fieldErrors: _toFieldErrors(f.errors),
            )),
      (enq) {
        // Patch into the list too, if present
        final updatedItems = state.items
            .map((x) => x.id == enq.id ? enq : x)
            .toList(growable: false);
        emit(state.copyWith(
          status: EnquiryStatus.updated,
          selected: enq,
          items: updatedItems,
          infoMessage: 'Enquiry ${enq.enquiryNo} updated.',
        ));
      },
    );
  }

  // ─── Delete ─────────────────────────────────────────────────────────
  Future<void> _onDelete(EnquiryDeleted e, Emitter<EnquiryFormState> emit) async {
    emit(state.copyWith(status: EnquiryStatus.submitting, clearMessages: true));
    final r = await _repo.delete(e.id);
    r.fold(
      (f) => emit(state.copyWith(
              status: EnquiryStatus.failure,
              errorMessage: f.message,
            )),
      (_) {
        final remaining = state.items.where((x) => x.id != e.id).toList();
        emit(state.copyWith(
          status: EnquiryStatus.deleted,
          items: remaining,
          total: state.total > 0 ? state.total - 1 : 0,
          infoMessage: 'Enquiry deleted.',
          clearSelected: true,
        ));
      },
    );
  }

  // ─── Followups ──────────────────────────────────────────────────────
  Future<void> _onListFollowups(EnquiryFollowupsRequested e, Emitter<EnquiryFormState> emit) async {
    emit(state.copyWith(status: EnquiryStatus.loadingList, clearMessages: true));
    final r = await _repo.listFollowups(e.enquiryId);
    r.fold(
      (f) => emit(state.copyWith(
              status: EnquiryStatus.failure,
              errorMessage: f.message,
            )),
      (list) => emit(state.copyWith(
              status: EnquiryStatus.ready,
              followups: list,
            )),
    );
  }

  Future<void> _onAddFollowup(EnquiryFollowupAdded e, Emitter<EnquiryFormState> emit) async {
    emit(state.copyWith(status: EnquiryStatus.submitting, clearMessages: true));
    final r = await _repo.addFollowup(e.enquiryId, e.payload);
    r.fold(
      (f) => emit(state.copyWith(
              status: EnquiryStatus.failure,
              errorMessage: f.message,
              fieldErrors: _toFieldErrors(f.errors),
            )),
      (followup) => emit(state.copyWith(
              status: EnquiryStatus.ready,
              followups: [followup, ...state.followups],
              infoMessage: 'Follow-up recorded.',
            )),
    );
  }

  void _onReset(EnquiryReset _, Emitter<EnquiryFormState> emit) {
    emit(state.copyWith(
      status: EnquiryStatus.ready,
      clearMessages: true,
    ));
  }

  // ─── Helpers ────────────────────────────────────────────────────────
  /// Convert the .NET API's "errors" object (Dictionary<string,string[]>)
  /// into a Map<String, List<String>> for inline display.
  Map<String, List<String>>? _toFieldErrors(dynamic raw) {
    if (raw is! Map) return null;
    final out = <String, List<String>>{};
    raw.forEach((k, v) {
      // .NET sends camelCase keys (CompanyName, AdminEmail...). Normalise to
      // camelCase first letter lower for matching to our DTO fields.
      final key = (k as String).isNotEmpty
          ? k[0].toLowerCase() + k.substring(1)
          : k as String;
      if (v is List) {
        out[key] = v.map((x) => x.toString()).toList();
      } else {
        out[key] = [v.toString()];
      }
    });
    return out;
  }
}
