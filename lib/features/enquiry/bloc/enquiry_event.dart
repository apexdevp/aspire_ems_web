// lib/features/enquiry/bloc/enquiry_event.dart

import 'package:equatable/equatable.dart';
import '../data/models/enquiry_model.dart';

abstract class EnquiryEvent extends Equatable {
  const EnquiryEvent();
  @override
  List<Object?> get props => [];
}

/// Load form drop-downs (courses, campuses, years, sources, stages)
class EnquiryLookupsRequested extends EnquiryEvent {
  /// When non-null, calls the PUBLIC lookups endpoint with this tenant domain.
  final String? publicDomain;
  const EnquiryLookupsRequested({this.publicDomain});
  @override List<Object?> get props => [publicDomain];
}

/// Paged list + filters
class EnquiryListRequested extends EnquiryEvent {
  final String?   search;
  final String?   status;
  final int?      courseId;
  final int?      campusId;
  final int?      academicYearId;
  final int?      sourceId;
  final DateTime? fromDate;
  final DateTime? toDate;
  final int       page;
  final int       pageSize;

  const EnquiryListRequested({
    this.search, this.status,
    this.courseId, this.campusId, this.academicYearId, this.sourceId,
    this.fromDate, this.toDate,
    this.page = 1, this.pageSize = 20,
  });
  @override
  List<Object?> get props =>
      [search, status, courseId, campusId, academicYearId, sourceId, fromDate, toDate, page, pageSize];
}

class EnquiryDetailRequested extends EnquiryEvent {
  final int id;
  const EnquiryDetailRequested(this.id);
  @override List<Object?> get props => [id];
}

class EnquirySubmitted extends EnquiryEvent {
  final CreateEnquiryRequest request;
  /// If non-null, will POST /enquiries/public?domain=...
  final String? publicDomain;
  const EnquirySubmitted(this.request, {this.publicDomain});
  @override List<Object?> get props => [request, publicDomain];
}

class EnquiryUpdated extends EnquiryEvent {
  final int                    id;
  final Map<String, dynamic>   patch;
  const EnquiryUpdated(this.id, this.patch);
  @override List<Object?> get props => [id, patch];
}

class EnquiryDeleted extends EnquiryEvent {
  final int id;
  const EnquiryDeleted(this.id);
  @override List<Object?> get props => [id];
}

class EnquiryFollowupsRequested extends EnquiryEvent {
  final int enquiryId;
  const EnquiryFollowupsRequested(this.enquiryId);
  @override List<Object?> get props => [enquiryId];
}

class EnquiryFollowupAdded extends EnquiryEvent {
  final int                    enquiryId;
  final Map<String, dynamic>   payload;
  const EnquiryFollowupAdded(this.enquiryId, this.payload);
  @override List<Object?> get props => [enquiryId, payload];
}

/// Resets transient flags (status, lastCreated, error) back to a clean state.
class EnquiryReset extends EnquiryEvent {
  const EnquiryReset();
}
