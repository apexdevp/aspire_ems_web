// lib/features/admission/bloc/admission_bloc.dart
//
// Single-file BLoC for the admission journey (M4): payment, summary,
// student lookup. Kept compact since the screens are simple.

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/models/admission_models.dart';
import '../data/repositories/admission_repository.dart';

// ─── Events ────────────────────────────────────────────────────────────
abstract class AdmissionEvent extends Equatable {
  const AdmissionEvent();
  @override List<Object?> get props => [];
}

class AdmissionSummaryRequested extends AdmissionEvent {
  final int applicationId;
  const AdmissionSummaryRequested(this.applicationId);
  @override List<Object?> get props => [applicationId];
}

class AdmissionPaymentSubmitted extends AdmissionEvent {
  final int                  applicationId;
  final CreatePaymentRequest request;
  const AdmissionPaymentSubmitted(this.applicationId, this.request);
  @override List<Object?> get props => [applicationId, request.amount, request.paymentMode];
}

class AdmissionStudentRequested extends AdmissionEvent {
  final int applicationId;
  const AdmissionStudentRequested(this.applicationId);
  @override List<Object?> get props => [applicationId];
}

class AdmissionReset extends AdmissionEvent { const AdmissionReset(); }

// ─── State ─────────────────────────────────────────────────────────────
enum AdmissionStatus { initial, loading, ready, paying, paid, failure }

class AdmissionState extends Equatable {
  final AdmissionStatus status;
  final PaymentSummary? summary;
  final PaymentReceipt? lastReceipt;
  final StudentModel?   student;
  final String?         errorMessage;
  final String?         infoMessage;

  const AdmissionState({
    this.status = AdmissionStatus.initial,
    this.summary,
    this.lastReceipt,
    this.student,
    this.errorMessage,
    this.infoMessage,
  });

  AdmissionState copyWith({
    AdmissionStatus?  status,
    PaymentSummary?   summary,
    PaymentReceipt?   lastReceipt,
    StudentModel?     student,
    String?           errorMessage,
    String?           infoMessage,
    bool              clearMessages = false,
  }) =>
      AdmissionState(
        status:       status ?? this.status,
        summary:      summary ?? this.summary,
        lastReceipt:  lastReceipt ?? this.lastReceipt,
        student:      student ?? this.student,
        errorMessage: clearMessages ? null : (errorMessage ?? this.errorMessage),
        infoMessage:  clearMessages ? null : (infoMessage  ?? this.infoMessage),
      );

  @override
  List<Object?> get props => [status, summary, lastReceipt, student, errorMessage, infoMessage];
}

// ─── BLoC ──────────────────────────────────────────────────────────────
class AdmissionBloc extends Bloc<AdmissionEvent, AdmissionState> {
  final AdmissionRepository _repo;
  AdmissionBloc(this._repo) : super(const AdmissionState()) {
    on<AdmissionSummaryRequested>((e, emit) async {
      emit(state.copyWith(status: AdmissionStatus.loading, clearMessages: true));
      final r = await _repo.getSummary(e.applicationId);
      r.fold(
        (f) => emit(state.copyWith(status: AdmissionStatus.failure, errorMessage: f.message)),
        (s) => emit(state.copyWith(status: AdmissionStatus.ready, summary: s)),
      );
    });

    on<AdmissionPaymentSubmitted>((e, emit) async {
      emit(state.copyWith(status: AdmissionStatus.paying, clearMessages: true));
      final r = await _repo.recordPayment(e.applicationId, e.request);
      r.fold(
        (f) => emit(state.copyWith(status: AdmissionStatus.failure, errorMessage: f.message)),
        (rec) async {
          // refresh summary
          final s = await _repo.getSummary(e.applicationId);
          emit(state.copyWith(
            status:      AdmissionStatus.paid,
            lastReceipt: rec,
            summary:     s.isOk ? s.data : state.summary,
            infoMessage: 'Payment ${rec.receiptNo} of ₹${rec.amountPaid.toStringAsFixed(2)} recorded.',
          ));
        },
      );
    });

    on<AdmissionStudentRequested>((e, emit) async {
      final r = await _repo.getStudent(e.applicationId);
      r.fold(
        (f) => emit(state.copyWith(errorMessage: f.message)),
        (s) => emit(state.copyWith(student: s)),
      );
    });

    on<AdmissionReset>((e, emit) {
      emit(const AdmissionState());
    });
  }

  String receiptHtmlUrl(int receiptId) => _repo.receiptHtmlUrl(receiptId);
  String acknowledgementUrl(int applicationId) =>
      _repo.applicationAcknowledgementUrl(applicationId);
}
