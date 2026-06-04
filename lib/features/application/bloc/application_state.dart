// lib/features/application/bloc/application_state.dart

import 'package:equatable/equatable.dart';
import '../data/models/application_model.dart';

enum ApplicationStatus {
  initial,
  loadingLookups,
  loadingList,
  loadingDetail,
  submitting,
  ready,
  created,    // a brand-new application was just created — UI shows success
  updated,
  deleted,
  failure,
}

class ApplicationFormState extends Equatable {
  final ApplicationStatus status;

  final ApplicationLookups?         lookups;

  final List<ApplicationListItem>   items;
  final int  page, pageSize, total, totalPages;

  final ApplicationModel?           selected;
  final List<ApplicationDocumentModel> documents;

  final String?                     errorMessage;
  final Map<String, List<String>>?  fieldErrors;
  final String?                     infoMessage;

  const ApplicationFormState({
    this.status     = ApplicationStatus.initial,
    this.lookups,
    this.items      = const [],
    this.page       = 1,
    this.pageSize   = 20,
    this.total      = 0,
    this.totalPages = 0,
    this.selected,
    this.documents  = const [],
    this.errorMessage,
    this.fieldErrors,
    this.infoMessage,
  });

  bool get isLoading =>
      status == ApplicationStatus.loadingLookups ||
      status == ApplicationStatus.loadingList    ||
      status == ApplicationStatus.loadingDetail  ||
      status == ApplicationStatus.submitting;

  bool get hasLookups => lookups != null;

  ApplicationFormState copyWith({
    ApplicationStatus?              status,
    ApplicationLookups?             lookups,
    List<ApplicationListItem>?      items,
    int?                            page,
    int?                            pageSize,
    int?                            total,
    int?                            totalPages,
    ApplicationModel?               selected,
    List<ApplicationDocumentModel>? documents,
    String?                         errorMessage,
    Map<String, List<String>>?      fieldErrors,
    String?                         infoMessage,
    bool                            clearMessages = false,
    bool                            clearSelected = false,
  }) {
    return ApplicationFormState(
      status:       status ?? this.status,
      lookups:      lookups ?? this.lookups,
      items:        items ?? this.items,
      page:         page ?? this.page,
      pageSize:     pageSize ?? this.pageSize,
      total:        total ?? this.total,
      totalPages:   totalPages ?? this.totalPages,
      selected:     clearSelected ? null : (selected ?? this.selected),
      documents:    documents ?? this.documents,
      errorMessage: clearMessages ? null : (errorMessage ?? this.errorMessage),
      fieldErrors:  clearMessages ? null : (fieldErrors  ?? this.fieldErrors),
      infoMessage:  clearMessages ? null : (infoMessage  ?? this.infoMessage),
    );
  }

  @override
  List<Object?> get props => [
        status, lookups, items, page, pageSize, total, totalPages,
        selected, documents, errorMessage, fieldErrors, infoMessage,
      ];
}
