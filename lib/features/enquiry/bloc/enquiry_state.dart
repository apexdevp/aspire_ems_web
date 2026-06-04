// lib/features/enquiry/bloc/enquiry_state.dart

import 'package:equatable/equatable.dart';
import '../data/models/enquiry_model.dart';

enum EnquiryStatus {
  initial,
  loadingLookups,
  loadingList,
  loadingDetail,
  submitting,
  ready,        // generic "everything done, no in-flight op"
  created,      // a brand-new enquiry was just created (UI shows success card)
  updated,
  deleted,
  failure,
}

class EnquiryFormState extends Equatable {
  /// Top-level status — drives spinners, buttons, etc.
  final EnquiryStatus status;

  /// Drop-down options
  final EnquiryLookups? lookups;

  /// Paged list of enquiries
  final List<EnquiryModel> items;
  final int  page;
  final int  pageSize;
  final int  total;
  final int  totalPages;

  /// Single enquiry in detail view (or just-created enquiry)
  final EnquiryModel? selected;

  /// List of followups for the selected enquiry
  final List<FollowupModel> followups;

  /// Last error message (for snackbar / inline display)
  final String? errorMessage;

  /// Server-side field errors keyed by camelCase field name
  final Map<String, List<String>>? fieldErrors;

  /// Last successful info message (e.g. "Enquiry ENQ-2026-0001 created.")
  final String? infoMessage;

  const EnquiryFormState({
    this.status     = EnquiryStatus.initial,
    this.lookups,
    this.items      = const [],
    this.page       = 1,
    this.pageSize   = 20,
    this.total      = 0,
    this.totalPages = 0,
    this.selected,
    this.followups  = const [],
    this.errorMessage,
    this.fieldErrors,
    this.infoMessage,
  });

  /// Quick getters
  bool get isLoading =>
      status == EnquiryStatus.loadingLookups ||
      status == EnquiryStatus.loadingList    ||
      status == EnquiryStatus.loadingDetail  ||
      status == EnquiryStatus.submitting;

  bool get hasLookups => lookups != null;

  EnquiryFormState copyWith({
    EnquiryStatus?              status,
    EnquiryLookups?             lookups,
    List<EnquiryModel>?         items,
    int?                        page,
    int?                        pageSize,
    int?                        total,
    int?                        totalPages,
    EnquiryModel?               selected,
    List<FollowupModel>?        followups,
    String?                     errorMessage,
    Map<String, List<String>>?  fieldErrors,
    String?                     infoMessage,
    bool                        clearMessages = false,
    bool                        clearSelected = false,
  }) {
    return EnquiryFormState(
      status:       status ?? this.status,
      lookups:      lookups ?? this.lookups,
      items:        items ?? this.items,
      page:         page ?? this.page,
      pageSize:     pageSize ?? this.pageSize,
      total:        total ?? this.total,
      totalPages:   totalPages ?? this.totalPages,
      selected:     clearSelected ? null : (selected ?? this.selected),
      followups:    followups ?? this.followups,
      errorMessage: clearMessages ? null : (errorMessage ?? this.errorMessage),
      fieldErrors:  clearMessages ? null : (fieldErrors  ?? this.fieldErrors),
      infoMessage:  clearMessages ? null : (infoMessage  ?? this.infoMessage),
    );
  }

  @override
  List<Object?> get props => [
        status, lookups, items, page, pageSize, total, totalPages,
        selected, followups, errorMessage, fieldErrors, infoMessage,
      ];
}
